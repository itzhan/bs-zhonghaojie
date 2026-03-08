package com.familyfinance.controller;

import com.familyfinance.common.result.PageResult;
import com.familyfinance.common.result.Result;
import com.familyfinance.dto.ScheduleDTO;
import com.familyfinance.entity.Schedule;
import com.familyfinance.service.ScheduleService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import org.springframework.security.access.prepost.PreAuthorize;

import javax.validation.Valid;
import java.util.List;

@Api(tags = "日程提醒管理")
@RestController
@RequestMapping("/schedules")
@RequiredArgsConstructor
public class ScheduleController {

    private final ScheduleService scheduleService;

    @ApiOperation("分页查询日程")
    @GetMapping
    public Result<PageResult<Schedule>> page(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) Integer status) {
        return Result.success(scheduleService.page(page, size, status));
    }

    @ApiOperation("管理员查看所有日程")
    @GetMapping("/all")
    @PreAuthorize("hasAuthority('ROLE_ADMIN')")
    public Result<PageResult<Schedule>> pageAll(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) Integer status) {
        return Result.success(scheduleService.pageAll(page, size, status));
    }

    @ApiOperation("获取即将到来的日程")
    @GetMapping("/upcoming")
    public Result<List<Schedule>> upcoming() {
        return Result.success(scheduleService.getUpcoming());
    }

    @ApiOperation("获取日程详情")
    @GetMapping("/{id}")
    public Result<Schedule> getById(@PathVariable Long id) {
        return Result.success(scheduleService.getById(id));
    }

    @ApiOperation("创建日程")
    @PostMapping
    public Result<Schedule> create(@Valid @RequestBody ScheduleDTO dto) {
        return Result.success(scheduleService.create(dto));
    }

    @ApiOperation("更新日程")
    @PutMapping("/{id}")
    public Result<Void> update(@PathVariable Long id, @Valid @RequestBody ScheduleDTO dto) {
        scheduleService.update(id, dto);
        return Result.success();
    }

    @ApiOperation("完成日程")
    @PutMapping("/{id}/complete")
    public Result<Void> complete(@PathVariable Long id) {
        scheduleService.complete(id);
        return Result.success();
    }

    @ApiOperation("删除日程")
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        scheduleService.delete(id);
        return Result.success();
    }
}
