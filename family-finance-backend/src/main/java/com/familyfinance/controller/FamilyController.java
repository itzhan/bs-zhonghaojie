package com.familyfinance.controller;

import com.familyfinance.common.result.PageResult;
import com.familyfinance.common.result.Result;
import com.familyfinance.dto.FamilyDTO;
import com.familyfinance.entity.Family;
import com.familyfinance.entity.User;
import com.familyfinance.service.FamilyService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import javax.validation.Valid;
import java.util.List;

@Api(tags = "家庭管理")
@RestController
@RequestMapping("/families")
@RequiredArgsConstructor
public class FamilyController {

    private final FamilyService familyService;

    @ApiOperation("分页查询家庭")
    @GetMapping
    public Result<PageResult<Family>> page(
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) String keyword) {
        return Result.success(familyService.page(page, size, keyword));
    }

    @ApiOperation("获取家庭详情")
    @GetMapping("/{id}")
    public Result<Family> getById(@PathVariable Long id) {
        return Result.success(familyService.getById(id));
    }

    @ApiOperation("创建家庭")
    @PostMapping
    public Result<Family> create(@Valid @RequestBody FamilyDTO dto) {
        return Result.success(familyService.create(dto));
    }

    @ApiOperation("更新家庭")
    @PutMapping("/{id}")
    public Result<Void> update(@PathVariable Long id, @Valid @RequestBody FamilyDTO dto) {
        familyService.update(id, dto);
        return Result.success();
    }

    @ApiOperation("删除家庭")
    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<Void> delete(@PathVariable Long id) {
        familyService.delete(id);
        return Result.success();
    }

    @ApiOperation("获取家庭成员")
    @GetMapping("/{id}/members")
    public Result<List<User>> getMembers(@PathVariable Long id) {
        return Result.success(familyService.getMembers(id));
    }

    @ApiOperation("添加家庭成员")
    @PostMapping("/{id}/members/{userId}")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<Void> addMember(@PathVariable Long id, @PathVariable Long userId) {
        familyService.addMember(id, userId);
        return Result.success();
    }

    @ApiOperation("移除家庭成员")
    @DeleteMapping("/{id}/members/{userId}")
    @PreAuthorize("hasRole('ADMIN')")
    public Result<Void> removeMember(@PathVariable Long id, @PathVariable Long userId) {
        familyService.removeMember(id, userId);
        return Result.success();
    }
}
