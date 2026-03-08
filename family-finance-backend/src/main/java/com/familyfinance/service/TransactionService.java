package com.familyfinance.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.familyfinance.common.exception.BusinessException;
import com.familyfinance.common.result.PageResult;
import com.familyfinance.dto.AuditDTO;
import com.familyfinance.dto.TransactionDTO;
import com.familyfinance.entity.Account;
import com.familyfinance.entity.Category;
import com.familyfinance.entity.TransactionRecord;
import com.familyfinance.entity.TransactionTag;
import com.familyfinance.mapper.AccountMapper;
import com.familyfinance.mapper.CategoryMapper;
import com.familyfinance.mapper.TransactionRecordMapper;
import com.familyfinance.mapper.TransactionTagMapper;
import com.familyfinance.security.SecurityUtil;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class TransactionService {

    private final TransactionRecordMapper transactionMapper;
    private final TransactionTagMapper transactionTagMapper;
    private final AccountService accountService;
    private final CategoryMapper categoryMapper;
    private final AccountMapper accountMapper;

    public PageResult<TransactionRecord> page(int page, int size, Long userId, Integer type,
                                               Long categoryId, Long accountId, Integer auditStatus,
                                               LocalDate startDate, LocalDate endDate, String keyword) {
        LambdaQueryWrapper<TransactionRecord> wrapper = new LambdaQueryWrapper<>();
        if (userId != null) wrapper.eq(TransactionRecord::getUserId, userId);
        if (type != null) wrapper.eq(TransactionRecord::getType, type);
        if (categoryId != null) wrapper.eq(TransactionRecord::getCategoryId, categoryId);
        if (accountId != null) wrapper.eq(TransactionRecord::getAccountId, accountId);
        if (auditStatus != null) wrapper.eq(TransactionRecord::getAuditStatus, auditStatus);
        if (startDate != null) wrapper.ge(TransactionRecord::getTransactionDate, startDate);
        if (endDate != null) wrapper.le(TransactionRecord::getTransactionDate, endDate);
        if (StringUtils.hasText(keyword)) wrapper.like(TransactionRecord::getDescription, keyword);
        wrapper.orderByDesc(TransactionRecord::getTransactionDate).orderByDesc(TransactionRecord::getCreateTime);

        Page<TransactionRecord> result = transactionMapper.selectPage(new Page<>(page, size), wrapper);
        fillNames(result.getRecords());
        return new PageResult<>(result.getRecords(), result.getTotal(), page, size);
    }

    public PageResult<TransactionRecord> pageCurrentUser(int page, int size, Integer type,
                                                          Long categoryId, Long accountId,
                                                          LocalDate startDate, LocalDate endDate, String keyword) {
        return this.page(page, size, SecurityUtil.getCurrentUserId(), type,
                categoryId, accountId, null, startDate, endDate, keyword);
    }

    public TransactionRecord getById(Long id) {
        TransactionRecord record = transactionMapper.selectById(id);
        if (record == null) throw new BusinessException("交易记录不存在");
        return record;
    }

    public List<Long> getTagIds(Long transactionId) {
        List<TransactionTag> tags = transactionTagMapper.selectList(
                new LambdaQueryWrapper<TransactionTag>()
                        .eq(TransactionTag::getTransactionId, transactionId));
        return tags.stream().map(TransactionTag::getTagId).collect(Collectors.toList());
    }

    @Transactional
    public TransactionRecord create(TransactionDTO dto) {
        TransactionRecord record = new TransactionRecord();
        record.setUserId(SecurityUtil.getCurrentUserId());
        record.setAccountId(dto.getAccountId());
        record.setTransferAccountId(dto.getTransferAccountId());
        record.setCategoryId(dto.getCategoryId());
        record.setType(dto.getType());
        record.setAmount(dto.getAmount());
        record.setDescription(dto.getDescription());
        record.setTransactionDate(dto.getTransactionDate());
        record.setAuditStatus(0);
        transactionMapper.insert(record);

        // 保存标签关联
        saveTagIds(record.getId(), dto.getTagIds());

        // 立即更新账户余额
        updateBalanceForTransaction(record, false);

        // 返回前补齐展示字段，避免前端新增后出现分类/账户名为空
        fillNames(Collections.singletonList(record));

        return record;
    }

    @Transactional
    public void update(Long id, TransactionDTO dto) {
        TransactionRecord record = transactionMapper.selectById(id);
        if (record == null) throw new BusinessException("交易记录不存在");

        // 先回滚旧记录对余额的影响，再应用新记录
        updateBalanceForTransaction(record, true);

        record.setAccountId(dto.getAccountId());
        record.setTransferAccountId(dto.getTransferAccountId());
        record.setCategoryId(dto.getCategoryId());
        record.setType(dto.getType());
        record.setAmount(dto.getAmount());
        record.setDescription(dto.getDescription());
        record.setTransactionDate(dto.getTransactionDate());
        // 修改后重置审核状态
        record.setAuditStatus(0);
        record.setAuditedBy(null);
        record.setAuditRemark(null);
        record.setAuditTime(null);
        transactionMapper.updateById(record);

        updateBalanceForTransaction(record, false);

        // 更新标签
        transactionTagMapper.delete(
                new LambdaQueryWrapper<TransactionTag>().eq(TransactionTag::getTransactionId, id));
        saveTagIds(id, dto.getTagIds());
    }

    @Transactional
    public void delete(Long id) {
        TransactionRecord record = transactionMapper.selectById(id);
        if (record != null) {
            // 回滚余额变动
            updateBalanceForTransaction(record, true);
        }
        transactionTagMapper.delete(
                new LambdaQueryWrapper<TransactionTag>().eq(TransactionTag::getTransactionId, id));
        transactionMapper.deleteById(id);
    }

    @Transactional
    public void audit(Long id, AuditDTO dto) {
        TransactionRecord record = transactionMapper.selectById(id);
        if (record == null) throw new BusinessException("交易记录不存在");
        record.setAuditStatus(dto.getAuditStatus());
        record.setAuditedBy(SecurityUtil.getCurrentUserId());
        record.setAuditRemark(dto.getAuditRemark());
        record.setAuditTime(LocalDateTime.now());
        transactionMapper.updateById(record);

        // 余额已在创建时更新，审核通过不再重复更新
    }

    /**
     * 统计指定时间段的支出总额
     */
    public Long sumExpense(Long userId, LocalDate startDate, LocalDate endDate, Long categoryId) {
        LambdaQueryWrapper<TransactionRecord> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(TransactionRecord::getUserId, userId)
               .eq(TransactionRecord::getType, 1)
               .eq(TransactionRecord::getAuditStatus, 1)
               .ge(TransactionRecord::getTransactionDate, startDate)
               .le(TransactionRecord::getTransactionDate, endDate);
        if (categoryId != null) wrapper.eq(TransactionRecord::getCategoryId, categoryId);
        wrapper.select(TransactionRecord::getAmount);
        List<TransactionRecord> records = transactionMapper.selectList(wrapper);
        return records.stream().mapToLong(TransactionRecord::getAmount).sum();
    }

    /**
     * 统计指定时间段的收入总额
     */
    public Long sumIncome(Long userId, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<TransactionRecord> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(TransactionRecord::getUserId, userId)
               .eq(TransactionRecord::getType, 2)
               .eq(TransactionRecord::getAuditStatus, 1)
               .ge(TransactionRecord::getTransactionDate, startDate)
               .le(TransactionRecord::getTransactionDate, endDate);
        wrapper.select(TransactionRecord::getAmount);
        List<TransactionRecord> records = transactionMapper.selectList(wrapper);
        return records.stream().mapToLong(TransactionRecord::getAmount).sum();
    }

    /**
     * 按分类统计支出
     */
    public List<Map<String, Object>> expenseByCategory(Long userId, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<TransactionRecord> wrapper = new LambdaQueryWrapper<>();
        if (userId != null) {
            wrapper.eq(TransactionRecord::getUserId, userId);
        }
        wrapper.eq(TransactionRecord::getType, 1)
               .eq(TransactionRecord::getAuditStatus, 1)
               .ge(TransactionRecord::getTransactionDate, startDate)
               .le(TransactionRecord::getTransactionDate, endDate);
        List<TransactionRecord> records = transactionMapper.selectList(wrapper);

        Map<Long, Long> categoryAmounts = records.stream()
                .collect(Collectors.groupingBy(TransactionRecord::getCategoryId,
                        Collectors.summingLong(TransactionRecord::getAmount)));

        List<Map<String, Object>> result = new ArrayList<>();
        categoryAmounts.forEach((catId, amount) -> {
            Map<String, Object> item = new HashMap<>();
            item.put("categoryId", catId);
            item.put("amount", amount);
            result.add(item);
        });
        return result;
    }

    /**
     * 收支趋势（按天）
     */
    public List<Map<String, Object>> trend(Long userId, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<TransactionRecord> wrapper = new LambdaQueryWrapper<>();
        if (userId != null) {
            wrapper.eq(TransactionRecord::getUserId, userId);
        }
        wrapper.eq(TransactionRecord::getAuditStatus, 1)
               .ge(TransactionRecord::getTransactionDate, startDate)
               .le(TransactionRecord::getTransactionDate, endDate)
               .orderByAsc(TransactionRecord::getTransactionDate);
        List<TransactionRecord> records = transactionMapper.selectList(wrapper);

        Map<LocalDate, Map<String, Long>> dailyMap = new LinkedHashMap<>();
        LocalDate current = startDate;
        while (!current.isAfter(endDate)) {
            Map<String, Long> init = new HashMap<>();
            init.put("income", 0L);
            init.put("expense", 0L);
            dailyMap.put(current, init);
            current = current.plusDays(1);
        }

        for (TransactionRecord r : records) {
            Map<String, Long> dayData = dailyMap.get(r.getTransactionDate());
            if (dayData != null) {
                if (r.getType() == 1) {
                    dayData.merge("expense", r.getAmount(), Long::sum);
                } else if (r.getType() == 2) {
                    dayData.merge("income", r.getAmount(), Long::sum);
                }
            }
        }

        List<Map<String, Object>> result = new ArrayList<>();
        dailyMap.forEach((date, data) -> {
            Map<String, Object> item = new HashMap<>();
            item.put("date", date.toString());
            item.put("income", data.get("income"));
            item.put("expense", data.get("expense"));
            result.add(item);
        });
        return result;
    }

    private void saveTagIds(Long transactionId, List<Long> tagIds) {
        if (tagIds != null && !tagIds.isEmpty()) {
            for (Long tagId : tagIds) {
                TransactionTag tt = new TransactionTag();
                tt.setTransactionId(transactionId);
                tt.setTagId(tagId);
                transactionTagMapper.insert(tt);
            }
        }
    }

    /**
     * 为交易记录列表批量填充 categoryName 和 accountName
     */
    private void fillNames(List<TransactionRecord> records) {
        if (records == null || records.isEmpty()) return;

        // 收集所有需要查询的 ID
        Set<Long> categoryIds = new HashSet<>();
        Set<Long> accountIds = new HashSet<>();
        for (TransactionRecord r : records) {
            if (r.getCategoryId() != null) categoryIds.add(r.getCategoryId());
            if (r.getAccountId() != null) accountIds.add(r.getAccountId());
        }

        // 批量查询分类名
        Map<Long, String> categoryNameMap = new HashMap<>();
        if (!categoryIds.isEmpty()) {
            List<Category> categories = categoryMapper.selectBatchIds(categoryIds);
            for (Category c : categories) {
                categoryNameMap.put(c.getId(), c.getName());
            }
        }

        // 批量查询账户名
        Map<Long, String> accountNameMap = new HashMap<>();
        if (!accountIds.isEmpty()) {
            List<Account> accounts = accountMapper.selectBatchIds(accountIds);
            for (Account a : accounts) {
                accountNameMap.put(a.getId(), a.getName());
            }
        }

        // 填充
        for (TransactionRecord r : records) {
            r.setCategoryName(categoryNameMap.getOrDefault(r.getCategoryId(), "未分类"));
            r.setAccountName(accountNameMap.getOrDefault(r.getAccountId(), "未知账户"));
        }
    }

    /**
     * 更新账户余额（支出减、收入加、转账两端变动）
     * @param reverse true 表示回滚（删除交易时使用）
     */
    private void updateBalanceForTransaction(TransactionRecord record, boolean reverse) {
        int sign = reverse ? -1 : 1;
        if (record.getType() == 1) {
            // 支出：扣减余额
            accountService.updateBalance(record.getAccountId(), sign * (-record.getAmount()));
        } else if (record.getType() == 2) {
            // 收入：增加余额
            accountService.updateBalance(record.getAccountId(), sign * record.getAmount());
        } else if (record.getType() == 3 && record.getTransferAccountId() != null) {
            // 转账：转出减、转入加
            accountService.updateBalance(record.getAccountId(), sign * (-record.getAmount()));
            accountService.updateBalance(record.getTransferAccountId(), sign * record.getAmount());
        }
    }
}
