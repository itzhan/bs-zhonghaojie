package com.familyfinance.controller;

import com.familyfinance.common.result.Result;
import com.familyfinance.dto.CategoryDTO;
import com.familyfinance.entity.Category;
import com.familyfinance.service.CategoryService;
import com.familyfinance.vo.CategoryVO;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import javax.validation.Valid;
import java.util.List;

@Api(tags = "分类管理")
@RestController
@RequestMapping("/categories")
@RequiredArgsConstructor
public class CategoryController {

    private final CategoryService categoryService;

    @ApiOperation("获取分类树 (当前用户可用)")
    @GetMapping("/tree")
    public Result<List<CategoryVO>> tree(@RequestParam(required = false) Integer type) {
        return Result.success(categoryService.listTree(type));
    }

    @ApiOperation("获取所有分类树 (管理端)")
    @GetMapping("/tree/all")
    public Result<List<CategoryVO>> treeAll(@RequestParam(required = false) Integer type) {
        return Result.success(categoryService.listAllTree(type));
    }

    @ApiOperation("获取所有分类列表 (扁平)")
    @GetMapping
    public Result<List<Category>> list(@RequestParam(required = false) Integer type) {
        return Result.success(categoryService.listAll(type));
    }

    @ApiOperation("获取分类详情")
    @GetMapping("/{id}")
    public Result<Category> getById(@PathVariable Long id) {
        return Result.success(categoryService.getById(id));
    }

    @ApiOperation("创建分类")
    @PostMapping
    public Result<Category> create(@Valid @RequestBody CategoryDTO dto) {
        return Result.success(categoryService.create(dto));
    }

    @ApiOperation("更新分类")
    @PutMapping("/{id}")
    public Result<Void> update(@PathVariable Long id, @Valid @RequestBody CategoryDTO dto) {
        categoryService.update(id, dto);
        return Result.success();
    }

    @ApiOperation("删除分类")
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        categoryService.delete(id);
        return Result.success();
    }
}
