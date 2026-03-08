package com.familyfinance.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.familyfinance.entity.Account;
import com.familyfinance.entity.Category;
import com.familyfinance.entity.TransactionRecord;
import com.familyfinance.mapper.*;
import com.familyfinance.security.SecurityUtil;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class StatisticsService {

    private final TransactionService transactionService;
    private final AccountService accountService;
    private final BudgetService budgetService;
    private final CategoryMapper categoryMapper;
    private final UserMapper userMapper;
    private final FamilyMapper familyMapper;
    private final TransactionRecordMapper transactionMapper;
    private final AccountMapper accountMapper;
    private final SavingsGoalMapper savingsGoalMapper;

    /**
     * 首页概览统计
     */
    public Map<String, Object> overview() {
        Long userId = SecurityUtil.getCurrentUserId();
        LocalDate now = LocalDate.now();
        LocalDate monthStart = now.withDayOfMonth(1);
        LocalDate monthEnd = now;

        Map<String, Object> result = new HashMap<>();
        result.put("monthIncome", transactionService.sumIncome(userId, monthStart, monthEnd));
        result.put("monthExpense", transactionService.sumExpense(userId, monthStart, monthEnd, null));

        // 总资产
        long totalAssets = accountService.listByCurrentUser().stream()
                .mapToLong(Account::getBalance).sum();
        result.put("totalAssets", totalAssets);

        // 预算执行
        result.put("budgets", budgetService.listByCurrentUser(now.getYear(), now.getMonthValue()));
        return result;
    }

    /**
     * 按分类统计支出（含分类名称）
     */
    public List<Map<String, Object>> expenseByCategory(LocalDate startDate, LocalDate endDate) {
        Long userId = SecurityUtil.isAdmin() ? null : SecurityUtil.getCurrentUserId();
        List<Map<String, Object>> raw = transactionService.expenseByCategory(userId, startDate, endDate);

        // 查询所有分类名称
        Map<Long, String> categoryNameMap = categoryMapper.selectList(new LambdaQueryWrapper<>())
                .stream().collect(Collectors.toMap(Category::getId, Category::getName, (a, b) -> a));

        // 为每条记录补上 categoryName
        for (Map<String, Object> item : raw) {
            Long catId = (Long) item.get("categoryId");
            item.put("categoryName", categoryNameMap.getOrDefault(catId, "未分类"));
        }
        return raw;
    }

    /**
     * 收支趋势
     */
    public List<Map<String, Object>> trend(LocalDate startDate, LocalDate endDate) {
        Long userId = SecurityUtil.isAdmin() ? null : SecurityUtil.getCurrentUserId();
        return transactionService.trend(userId, startDate, endDate);
    }

    /**
     * 管理端全局统计
     */
    public Map<String, Object> adminOverview() {
        Map<String, Object> result = new HashMap<>();

        // 用户总数
        long totalUsers = userMapper.selectCount(new LambdaQueryWrapper<>());
        result.put("totalUsers", totalUsers);

        // 家庭总数
        long totalFamilies = familyMapper.selectCount(new LambdaQueryWrapper<>());
        result.put("totalFamilies", totalFamilies);

        // 交易记录总数
        long totalTransactions = transactionMapper.selectCount(new LambdaQueryWrapper<>());
        result.put("totalTransactions", totalTransactions);

        // 待审核交易数
        long pendingAudit = transactionMapper.selectCount(
                new LambdaQueryWrapper<TransactionRecord>()
                        .eq(TransactionRecord::getAuditStatus, 0));
        result.put("pendingAudit", pendingAudit);

        // 全部收入/支出总计 (所有用户)
        LocalDate allStart = LocalDate.of(2025, 1, 1);
        LocalDate allEnd = LocalDate.now();

        List<TransactionRecord> allIncome = transactionMapper.selectList(
                new LambdaQueryWrapper<TransactionRecord>()
                        .eq(TransactionRecord::getType, 2)
                        .eq(TransactionRecord::getAuditStatus, 1)
                        .ge(TransactionRecord::getTransactionDate, allStart)
                        .le(TransactionRecord::getTransactionDate, allEnd));
        long totalIncome = allIncome.stream().mapToLong(TransactionRecord::getAmount).sum();
        result.put("totalIncome", totalIncome);

        List<TransactionRecord> allExpense = transactionMapper.selectList(
                new LambdaQueryWrapper<TransactionRecord>()
                        .eq(TransactionRecord::getType, 1)
                        .eq(TransactionRecord::getAuditStatus, 1)
                        .ge(TransactionRecord::getTransactionDate, allStart)
                        .le(TransactionRecord::getTransactionDate, allEnd));
        long totalExpense = allExpense.stream().mapToLong(TransactionRecord::getAmount).sum();
        result.put("totalExpense", totalExpense);

        // 账户总数及总资产 (所有用户)
        List<Account> allAccounts = accountMapper.selectList(new LambdaQueryWrapper<>());
        long totalAccounts = allAccounts.size();
        long totalAssets = allAccounts.stream().mapToLong(Account::getBalance).sum();
        result.put("totalAccounts", totalAccounts);
        result.put("totalAssets", totalAssets);

        // 储蓄目标数
        long totalSavingsGoals = savingsGoalMapper.selectCount(new LambdaQueryWrapper<>());
        result.put("totalSavingsGoals", totalSavingsGoals);

        return result;
    }
}
