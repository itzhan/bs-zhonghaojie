package com.familyfinance.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.familyfinance.common.exception.BusinessException;
import com.familyfinance.dto.BudgetDTO;
import com.familyfinance.entity.Budget;
import com.familyfinance.mapper.BudgetMapper;
import com.familyfinance.security.SecurityUtil;
import com.familyfinance.vo.BudgetVO;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
public class BudgetService {

    private final BudgetMapper budgetMapper;
    private final TransactionService transactionService;

    public List<BudgetVO> listByCurrentUser(Integer year, Integer month) {
        Long userId = SecurityUtil.getCurrentUserId();
        return listByUser(userId, year, month);
    }

    /** 管理员查看所有预算 */
    public List<BudgetVO> listAll(Integer year, Integer month) {
        LambdaQueryWrapper<Budget> wrapper = new LambdaQueryWrapper<>();
        if (year != null) wrapper.eq(Budget::getYear, year);
        if (month != null) wrapper.eq(Budget::getMonth, month);
        wrapper.orderByDesc(Budget::getCreateTime);
        List<Budget> budgets = budgetMapper.selectList(wrapper);

        List<BudgetVO> result = new ArrayList<>();
        for (Budget budget : budgets) {
            BudgetVO vo = toVO(budget, budget.getUserId());
            result.add(vo);
        }
        return result;
    }

    public List<BudgetVO> listByUser(Long userId, Integer year, Integer month) {
        LambdaQueryWrapper<Budget> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Budget::getUserId, userId);
        if (year != null) wrapper.eq(Budget::getYear, year);
        if (month != null) wrapper.eq(Budget::getMonth, month);
        wrapper.orderByDesc(Budget::getCreateTime);
        List<Budget> budgets = budgetMapper.selectList(wrapper);

        List<BudgetVO> result = new ArrayList<>();
        for (Budget budget : budgets) {
            BudgetVO vo = toVO(budget, userId);
            result.add(vo);
        }
        return result;
    }

    public Budget getById(Long id) {
        Budget budget = budgetMapper.selectById(id);
        if (budget == null) throw new BusinessException("预算不存在");
        return budget;
    }

    public Budget create(BudgetDTO dto) {
        Budget budget = new Budget();
        budget.setUserId(SecurityUtil.getCurrentUserId());
        budget.setCategoryId(dto.getCategoryId());
        budget.setAmount(dto.getAmount());
        budget.setPeriod(dto.getPeriod());
        budget.setYear(dto.getYear());
        budget.setMonth(dto.getMonth());
        budget.setAlertThreshold(dto.getAlertThreshold() != null ? dto.getAlertThreshold() : 80);
        budgetMapper.insert(budget);
        return budget;
    }

    public void update(Long id, BudgetDTO dto) {
        Budget budget = budgetMapper.selectById(id);
        if (budget == null) throw new BusinessException("预算不存在");
        if (dto.getCategoryId() != null) budget.setCategoryId(dto.getCategoryId());
        if (dto.getAmount() != null) budget.setAmount(dto.getAmount());
        if (dto.getPeriod() != null) budget.setPeriod(dto.getPeriod());
        if (dto.getYear() != null) budget.setYear(dto.getYear());
        if (dto.getMonth() != null) budget.setMonth(dto.getMonth());
        if (dto.getAlertThreshold() != null) budget.setAlertThreshold(dto.getAlertThreshold());
        budgetMapper.updateById(budget);
    }

    public void delete(Long id) {
        budgetMapper.deleteById(id);
    }

    private BudgetVO toVO(Budget budget, Long userId) {
        BudgetVO vo = new BudgetVO();
        vo.setId(budget.getId());
        vo.setUserId(budget.getUserId());
        vo.setCategoryId(budget.getCategoryId());
        vo.setAmount(budget.getAmount());
        vo.setPeriod(budget.getPeriod());
        vo.setYear(budget.getYear());
        vo.setMonth(budget.getMonth());
        vo.setAlertThreshold(budget.getAlertThreshold());
        vo.setCreateTime(budget.getCreateTime());

        // 计算已使用金额
        LocalDate startDate, endDate;
        if (budget.getPeriod() == 1 && budget.getMonth() != null) {
            startDate = LocalDate.of(budget.getYear(), budget.getMonth(), 1);
            endDate = startDate.plusMonths(1).minusDays(1);
        } else {
            startDate = LocalDate.of(budget.getYear(), 1, 1);
            endDate = LocalDate.of(budget.getYear(), 12, 31);
        }
        Long usedAmount = transactionService.sumExpense(userId, startDate, endDate, budget.getCategoryId());
        vo.setUsedAmount(usedAmount);
        vo.setUsagePercent(budget.getAmount() > 0 ? (int)(usedAmount * 100 / budget.getAmount()) : 0);
        vo.setOverBudget(usedAmount > budget.getAmount());
        return vo;
    }
}
