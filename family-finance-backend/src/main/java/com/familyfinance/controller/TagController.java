package com.familyfinance.controller;

import com.familyfinance.common.result.Result;
import com.familyfinance.dto.TagDTO;
import com.familyfinance.entity.Tag;
import com.familyfinance.service.TagService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import javax.validation.Valid;
import java.util.List;

@Api(tags = "标签管理")
@RestController
@RequestMapping("/tags")
@RequiredArgsConstructor
public class TagController {

    private final TagService tagService;

    @ApiOperation("获取当前用户标签列表")
    @GetMapping
    public Result<List<Tag>> list() {
        return Result.success(tagService.listByCurrentUser());
    }

    @ApiOperation("获取标签详情")
    @GetMapping("/{id}")
    public Result<Tag> getById(@PathVariable Long id) {
        return Result.success(tagService.getById(id));
    }

    @ApiOperation("创建标签")
    @PostMapping
    public Result<Tag> create(@Valid @RequestBody TagDTO dto) {
        return Result.success(tagService.create(dto));
    }

    @ApiOperation("更新标签")
    @PutMapping("/{id}")
    public Result<Void> update(@PathVariable Long id, @Valid @RequestBody TagDTO dto) {
        tagService.update(id, dto);
        return Result.success();
    }

    @ApiOperation("删除标签")
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        tagService.delete(id);
        return Result.success();
    }
}
