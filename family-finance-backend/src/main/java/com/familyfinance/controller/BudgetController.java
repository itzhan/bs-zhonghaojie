package com.familyfinance.controller;

import com.familyfinance.common.result.Result;
import com.familyfinance.dto.BudgetDTO;
import com.familyfinance.entity.Budget;
import com.familyfinance.service.BudgetService;
import com.familyfinance.vo.BudgetVO;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import org.springframework.security.access.prepost.PreAuthorize;

import javax.validation.Valid;
import java.util.List;

@Api(tags = "预算管理")
@RestController
@RequestMapping("/budgets")
@RequiredArgsConstructor
public class BudgetController {

    private final BudgetService budgetService;

    @ApiOperation("获取当前用户预算列表")
    @GetMapping
    public Result<List<BudgetVO>> list(
            @RequestParam(required = false) Integer year,
            @RequestParam(required = false) Integer month) {
        return Result.success(budgetService.listByCurrentUser(year, month));
    }

    @ApiOperation("管理员获取所有预算")
    @GetMapping("/all")
    @PreAuthorize("hasAuthority('ROLE_ADMIN')")
    public Result<List<BudgetVO>> listAll(
            @RequestParam(required = false) Integer year,
            @RequestParam(required = false) Integer month) {
        return Result.success(budgetService.listAll(year, month));
    }

    @ApiOperation("获取预算详情")
    @GetMapping("/{id}")
    public Result<Budget> getById(@PathVariable Long id) {
        return Result.success(budgetService.getById(id));
    }

    @ApiOperation("创建预算")
    @PostMapping
    public Result<Budget> create(@Valid @RequestBody BudgetDTO dto) {
        return Result.success(budgetService.create(dto));
    }

    @ApiOperation("更新预算")
    @PutMapping("/{id}")
    public Result<Void> update(@PathVariable Long id, @Valid @RequestBody BudgetDTO dto) {
        budgetService.update(id, dto);
        return Result.success();
    }

    @ApiOperation("删除预算")
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        budgetService.delete(id);
        return Result.success();
    }
}
