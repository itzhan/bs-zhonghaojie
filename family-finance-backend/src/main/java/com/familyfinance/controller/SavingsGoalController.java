package com.familyfinance.controller;

import com.familyfinance.common.result.Result;
import com.familyfinance.dto.SavingsGoalDTO;
import com.familyfinance.entity.SavingsGoal;
import com.familyfinance.service.SavingsGoalService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import org.springframework.security.access.prepost.PreAuthorize;

import javax.validation.Valid;
import java.util.List;
import java.util.Map;

@Api(tags = "储蓄目标管理")
@RestController
@RequestMapping("/savings-goals")
@RequiredArgsConstructor
public class SavingsGoalController {

    private final SavingsGoalService savingsGoalService;

    @ApiOperation("获取当前用户储蓄目标列表")
    @GetMapping
    public Result<List<SavingsGoal>> list() {
        return Result.success(savingsGoalService.listByCurrentUser());
    }

    @ApiOperation("管理员获取所有储蓄目标")
    @GetMapping("/all")
    @PreAuthorize("hasAuthority('ROLE_ADMIN')")
    public Result<List<SavingsGoal>> listAll() {
        return Result.success(savingsGoalService.listAll());
    }

    @ApiOperation("获取储蓄目标详情")
    @GetMapping("/{id}")
    public Result<SavingsGoal> getById(@PathVariable Long id) {
        return Result.success(savingsGoalService.getById(id));
    }

    @ApiOperation("创建储蓄目标")
    @PostMapping
    public Result<SavingsGoal> create(@Valid @RequestBody SavingsGoalDTO dto) {
        return Result.success(savingsGoalService.create(dto));
    }

    @ApiOperation("更新储蓄目标")
    @PutMapping("/{id}")
    public Result<Void> update(@PathVariable Long id, @Valid @RequestBody SavingsGoalDTO dto) {
        savingsGoalService.update(id, dto);
        return Result.success();
    }

    @ApiOperation("向储蓄目标存入金额")
    @PostMapping("/{id}/deposit")
    public Result<Void> deposit(@PathVariable Long id, @RequestBody Map<String, Long> body) {
        savingsGoalService.deposit(id, body.get("amount"));
        return Result.success();
    }

    @ApiOperation("删除储蓄目标")
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        savingsGoalService.delete(id);
        return Result.success();
    }
}
