package com.familyfinance.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.familyfinance.common.exception.BusinessException;
import com.familyfinance.common.result.PageResult;
import com.familyfinance.dto.ScheduleDTO;
import com.familyfinance.entity.Schedule;
import com.familyfinance.mapper.ScheduleMapper;
import com.familyfinance.security.SecurityUtil;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
public class ScheduleService {

    private final ScheduleMapper scheduleMapper;

    public PageResult<Schedule> page(int page, int size, Integer status) {
        Long userId = SecurityUtil.getCurrentUserId();
        LambdaQueryWrapper<Schedule> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Schedule::getUserId, userId);
        if (status != null) wrapper.eq(Schedule::getStatus, status);
        wrapper.orderByAsc(Schedule::getRemindDate);
        Page<Schedule> result = scheduleMapper.selectPage(new Page<>(page, size), wrapper);
        return new PageResult<>(result.getRecords(), result.getTotal(), page, size);
    }

    /** 管理员查看所有日程 */
    public PageResult<Schedule> pageAll(int page, int size, Integer status) {
        LambdaQueryWrapper<Schedule> wrapper = new LambdaQueryWrapper<>();
        if (status != null) wrapper.eq(Schedule::getStatus, status);
        wrapper.orderByAsc(Schedule::getRemindDate);
        Page<Schedule> result = scheduleMapper.selectPage(new Page<>(page, size), wrapper);
        return new PageResult<>(result.getRecords(), result.getTotal(), page, size);
    }

    public List<Schedule> getUpcoming() {
        Long userId = SecurityUtil.getCurrentUserId();
        LocalDate today = LocalDate.now();
        return scheduleMapper.selectList(
                new LambdaQueryWrapper<Schedule>()
                        .eq(Schedule::getUserId, userId)
                        .eq(Schedule::getStatus, 0)
                        .le(Schedule::getRemindDate, today.plusDays(7))
                        .orderByAsc(Schedule::getRemindDate));
    }

    public Schedule getById(Long id) {
        Schedule schedule = scheduleMapper.selectById(id);
        if (schedule == null) throw new BusinessException("日程不存在");
        return schedule;
    }

    public Schedule create(ScheduleDTO dto) {
        Schedule schedule = new Schedule();
        schedule.setUserId(SecurityUtil.getCurrentUserId());
        schedule.setTitle(dto.getTitle());
        schedule.setContent(dto.getContent());
        schedule.setRemindDate(dto.getRemindDate());
        schedule.setRemindTime(dto.getRemindTime());
        schedule.setRepeatType(dto.getRepeatType() != null ? dto.getRepeatType() : 0);
        schedule.setStatus(0);
        scheduleMapper.insert(schedule);
        return schedule;
    }

    public void update(Long id, ScheduleDTO dto) {
        Schedule schedule = scheduleMapper.selectById(id);
        if (schedule == null) throw new BusinessException("日程不存在");
        if (dto.getTitle() != null) schedule.setTitle(dto.getTitle());
        if (dto.getContent() != null) schedule.setContent(dto.getContent());
        if (dto.getRemindDate() != null) schedule.setRemindDate(dto.getRemindDate());
        if (dto.getRemindTime() != null) schedule.setRemindTime(dto.getRemindTime());
        if (dto.getRepeatType() != null) schedule.setRepeatType(dto.getRepeatType());
        if (dto.getStatus() != null) schedule.setStatus(dto.getStatus());
        scheduleMapper.updateById(schedule);
    }

    public void complete(Long id) {
        Schedule schedule = scheduleMapper.selectById(id);
        if (schedule == null) throw new BusinessException("日程不存在");
        schedule.setStatus(1);
        scheduleMapper.updateById(schedule);
    }

    public void delete(Long id) {
        scheduleMapper.deleteById(id);
    }
}
