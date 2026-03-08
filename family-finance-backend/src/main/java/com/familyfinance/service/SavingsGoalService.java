package com.familyfinance.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.familyfinance.common.exception.BusinessException;
import com.familyfinance.dto.SavingsGoalDTO;
import com.familyfinance.entity.SavingsGoal;
import com.familyfinance.mapper.SavingsGoalMapper;
import com.familyfinance.security.SecurityUtil;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class SavingsGoalService {

    private final SavingsGoalMapper savingsGoalMapper;

    public List<SavingsGoal> listByCurrentUser() {
        return savingsGoalMapper.selectList(
                new LambdaQueryWrapper<SavingsGoal>()
                        .eq(SavingsGoal::getUserId, SecurityUtil.getCurrentUserId())
                        .orderByDesc(SavingsGoal::getCreateTime));
    }

    /** 管理员查看所有储蓄目标 */
    public List<SavingsGoal> listAll() {
        return savingsGoalMapper.selectList(
                new LambdaQueryWrapper<SavingsGoal>()
                        .orderByDesc(SavingsGoal::getCreateTime));
    }

    public SavingsGoal getById(Long id) {
        SavingsGoal goal = savingsGoalMapper.selectById(id);
        if (goal == null) throw new BusinessException("储蓄目标不存在");
        return goal;
    }

    public SavingsGoal create(SavingsGoalDTO dto) {
        SavingsGoal goal = new SavingsGoal();
        goal.setUserId(SecurityUtil.getCurrentUserId());
        goal.setName(dto.getName());
        goal.setTargetAmount(dto.getTargetAmount());
        goal.setCurrentAmount(dto.getCurrentAmount() != null ? dto.getCurrentAmount() : 0L);
        goal.setDeadline(dto.getDeadline());
        goal.setStatus(0);
        goal.setRemark(dto.getRemark());
        savingsGoalMapper.insert(goal);
        return goal;
    }

    public void update(Long id, SavingsGoalDTO dto) {
        SavingsGoal goal = savingsGoalMapper.selectById(id);
        if (goal == null) throw new BusinessException("储蓄目标不存在");
        if (dto.getName() != null) goal.setName(dto.getName());
        if (dto.getTargetAmount() != null) goal.setTargetAmount(dto.getTargetAmount());
        if (dto.getCurrentAmount() != null) goal.setCurrentAmount(dto.getCurrentAmount());
        if (dto.getDeadline() != null) goal.setDeadline(dto.getDeadline());
        if (dto.getStatus() != null) goal.setStatus(dto.getStatus());
        if (dto.getRemark() != null) goal.setRemark(dto.getRemark());
        // 自动检查是否达成目标
        if (goal.getCurrentAmount() >= goal.getTargetAmount() && goal.getStatus() == 0) {
            goal.setStatus(1);
        }
        savingsGoalMapper.updateById(goal);
    }

    public void deposit(Long id, Long amount) {
        SavingsGoal goal = savingsGoalMapper.selectById(id);
        if (goal == null) throw new BusinessException("储蓄目标不存在");
        goal.setCurrentAmount(goal.getCurrentAmount() + amount);
        if (goal.getCurrentAmount() >= goal.getTargetAmount()) {
            goal.setStatus(1);
        }
        savingsGoalMapper.updateById(goal);
    }

    public void delete(Long id) {
        savingsGoalMapper.deleteById(id);
    }
}
