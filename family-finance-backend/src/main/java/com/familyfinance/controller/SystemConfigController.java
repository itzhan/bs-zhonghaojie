package com.familyfinance.controller;

import com.familyfinance.common.result.Result;
import com.familyfinance.dto.SystemConfigDTO;
import com.familyfinance.entity.SystemConfig;
import com.familyfinance.service.SystemConfigService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import javax.validation.Valid;
import java.util.List;

@Api(tags = "系统配置管理")
@RestController
@RequestMapping("/system-configs")
@RequiredArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
public class SystemConfigController {

    private final SystemConfigService systemConfigService;

    @ApiOperation("获取所有系统配置")
    @GetMapping
    public Result<List<SystemConfig>> listAll() {
        return Result.success(systemConfigService.listAll());
    }

    @ApiOperation("根据Key获取配置")
    @GetMapping("/key/{key}")
    public Result<SystemConfig> getByKey(@PathVariable String key) {
        return Result.success(systemConfigService.getByKey(key));
    }

    @ApiOperation("创建系统配置")
    @PostMapping
    public Result<SystemConfig> create(@Valid @RequestBody SystemConfigDTO dto) {
        return Result.success(systemConfigService.create(dto));
    }

    @ApiOperation("更新系统配置")
    @PutMapping("/{id}")
    public Result<Void> update(@PathVariable Long id, @Valid @RequestBody SystemConfigDTO dto) {
        systemConfigService.update(id, dto);
        return Result.success();
    }

    @ApiOperation("删除系统配置")
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        systemConfigService.delete(id);
        return Result.success();
    }
}
