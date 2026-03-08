package com.familyfinance.controller;

import com.familyfinance.common.result.Result;
import com.familyfinance.service.StatisticsService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Api(tags = "统计报表")
@RestController
@RequestMapping("/statistics")
@RequiredArgsConstructor
public class StatisticsController {

    private final StatisticsService statisticsService;

    @ApiOperation("首页概览")
    @GetMapping("/overview")
    public Result<Map<String, Object>> overview() {
        return Result.success(statisticsService.overview());
    }

    @ApiOperation("按分类统计支出")
    @GetMapping("/expense-by-category")
    public Result<List<Map<String, Object>>> expenseByCategory(
            @RequestParam @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate) {
        return Result.success(statisticsService.expenseByCategory(startDate, endDate));
    }

    @ApiOperation("收支趋势")
    @GetMapping("/trend")
    public Result<List<Map<String, Object>>> trend(
            @RequestParam @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate) {
        return Result.success(statisticsService.trend(startDate, endDate));
    }

    @ApiOperation("管理端概览")
    @GetMapping("/admin-overview")
    public Result<Map<String, Object>> adminOverview() {
        return Result.success(statisticsService.adminOverview());
    }
}
