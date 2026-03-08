package com.familyfinance.controller;

import com.familyfinance.common.result.Result;
import com.familyfinance.dto.AccountDTO;
import com.familyfinance.entity.Account;
import com.familyfinance.service.AccountService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import javax.validation.Valid;
import java.util.List;

@Api(tags = "账户管理")
@RestController
@RequestMapping("/accounts")
@RequiredArgsConstructor
public class AccountController {

    private final AccountService accountService;

    @ApiOperation("获取当前用户账户列表")
    @GetMapping
    public Result<List<Account>> list() {
        return Result.success(accountService.listByCurrentUser());
    }

    @ApiOperation("获取指定用户账户列表 (管理员)")
    @GetMapping("/user/{userId}")
    public Result<List<Account>> listByUser(@PathVariable Long userId) {
        return Result.success(accountService.listByUserId(userId));
    }

    @ApiOperation("获取账户详情")
    @GetMapping("/{id}")
    public Result<Account> getById(@PathVariable Long id) {
        return Result.success(accountService.getById(id));
    }

    @ApiOperation("创建账户")
    @PostMapping
    public Result<Account> create(@Valid @RequestBody AccountDTO dto) {
        return Result.success(accountService.create(dto));
    }

    @ApiOperation("更新账户")
    @PutMapping("/{id}")
    public Result<Void> update(@PathVariable Long id, @Valid @RequestBody AccountDTO dto) {
        accountService.update(id, dto);
        return Result.success();
    }

    @ApiOperation("删除账户")
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        accountService.delete(id);
        return Result.success();
    }
}
