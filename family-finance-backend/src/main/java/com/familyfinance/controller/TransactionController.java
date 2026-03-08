package com.familyfinance.controller;

import com.familyfinance.common.result.PageResult;
import com.familyfinance.common.result.Result;
import com.familyfinance.dto.AuditDTO;
import com.familyfinance.dto.TransactionDTO;
import com.familyfinance.entity.TransactionRecord;
import com.familyfinance.service.TransactionService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import javax.validation.Valid;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Api(tags = "交易记录管理")
@RestController
@RequestMapping("/transactions")
@RequiredArgsConstructor
public class TransactionController {

    private final TransactionService transactionService;

    @ApiOperation("查询当前用户交易记录")
    @GetMapping
    public Result<PageResult<TransactionRecord>> page(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) Integer type,
            @RequestParam(required = false) Long categoryId,
            @RequestParam(required = false) Long accountId,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate,
            @RequestParam(required = false) String keyword) {
        return Result.success(transactionService.pageCurrentUser(page, size, type, categoryId, accountId, startDate, endDate, keyword));
    }

    @ApiOperation("查询所有交易记录 (管理端)")
    @GetMapping("/all")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<PageResult<TransactionRecord>> pageAll(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) Long userId,
            @RequestParam(required = false) Integer type,
            @RequestParam(required = false) Long categoryId,
            @RequestParam(required = false) Long accountId,
            @RequestParam(required = false) Integer auditStatus,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd") LocalDate endDate,
            @RequestParam(required = false) String keyword) {
        return Result.success(transactionService.page(page, size, userId, type, categoryId, accountId, auditStatus, startDate, endDate, keyword));
    }

    @ApiOperation("获取交易记录详情")
    @GetMapping("/{id}")
    public Result<Map<String, Object>> getById(@PathVariable Long id) {
        TransactionRecord record = transactionService.getById(id);
        List<Long> tagIds = transactionService.getTagIds(id);
        Map<String, Object> result = new HashMap<>();
        result.put("record", record);
        result.put("tagIds", tagIds);
        return Result.success(result);
    }

    @ApiOperation("创建交易记录")
    @PostMapping
    public Result<TransactionRecord> create(@Valid @RequestBody TransactionDTO dto) {
        return Result.success(transactionService.create(dto));
    }

    @ApiOperation("更新交易记录")
    @PutMapping("/{id}")
    public Result<Void> update(@PathVariable Long id, @Valid @RequestBody TransactionDTO dto) {
        transactionService.update(id, dto);
        return Result.success();
    }

    @ApiOperation("删除交易记录")
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        transactionService.delete(id);
        return Result.success();
    }

    @ApiOperation("审核交易记录 (管理员)")
    @PutMapping("/{id}/audit")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<Void> audit(@PathVariable Long id, @Valid @RequestBody AuditDTO dto) {
        transactionService.audit(id, dto);
        return Result.success();
    }
}
