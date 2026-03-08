package com.familyfinance.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.familyfinance.common.exception.BusinessException;
import com.familyfinance.dto.CategoryDTO;
import com.familyfinance.entity.Category;
import com.familyfinance.mapper.CategoryMapper;
import com.familyfinance.security.SecurityUtil;
import com.familyfinance.vo.CategoryVO;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class CategoryService {

    private final CategoryMapper categoryMapper;

    /**
     * 获取当前用户可用的分类（系统默认 + 用户自定义），支持按类型筛选
     */
    public List<CategoryVO> listTree(Integer type) {
        Long userId = SecurityUtil.getCurrentUserId();
        LambdaQueryWrapper<Category> wrapper = new LambdaQueryWrapper<>();
        wrapper.and(w -> w.isNull(Category::getUserId).or().eq(Category::getUserId, userId));
        if (type != null) wrapper.eq(Category::getType, type);
        wrapper.orderByAsc(Category::getSortOrder);
        List<Category> all = categoryMapper.selectList(wrapper);
        return buildTree(all);
    }

    /**
     * 获取所有分类（管理端）
     */
    public List<CategoryVO> listAllTree(Integer type) {
        LambdaQueryWrapper<Category> wrapper = new LambdaQueryWrapper<>();
        if (type != null) wrapper.eq(Category::getType, type);
        wrapper.orderByAsc(Category::getSortOrder);
        List<Category> all = categoryMapper.selectList(wrapper);
        return buildTree(all);
    }

    public List<Category> listAll(Integer type) {
        LambdaQueryWrapper<Category> wrapper = new LambdaQueryWrapper<>();
        if (type != null) wrapper.eq(Category::getType, type);
        wrapper.orderByAsc(Category::getSortOrder);
        return categoryMapper.selectList(wrapper);
    }

    public Category getById(Long id) {
        Category cat = categoryMapper.selectById(id);
        if (cat == null) throw new BusinessException("分类不存在");
        return cat;
    }

    public Category create(CategoryDTO dto) {
        Category cat = new Category();
        cat.setParentId(dto.getParentId() != null ? dto.getParentId() : 0L);
        cat.setName(dto.getName());
        cat.setType(dto.getType());
        cat.setIcon(dto.getIcon());
        cat.setSortOrder(dto.getSortOrder() != null ? dto.getSortOrder() : 0);
        cat.setUserId(SecurityUtil.isAdmin() ? null : SecurityUtil.getCurrentUserId());
        categoryMapper.insert(cat);
        return cat;
    }

    public void update(Long id, CategoryDTO dto) {
        Category cat = categoryMapper.selectById(id);
        if (cat == null) throw new BusinessException("分类不存在");
        cat.setName(dto.getName());
        if (dto.getParentId() != null) cat.setParentId(dto.getParentId());
        if (dto.getType() != null) cat.setType(dto.getType());
        if (dto.getIcon() != null) cat.setIcon(dto.getIcon());
        if (dto.getSortOrder() != null) cat.setSortOrder(dto.getSortOrder());
        categoryMapper.updateById(cat);
    }

    public void delete(Long id) {
        // 删除子分类
        categoryMapper.delete(new LambdaQueryWrapper<Category>().eq(Category::getParentId, id));
        categoryMapper.deleteById(id);
    }

    private List<CategoryVO> buildTree(List<Category> all) {
        Map<Long, List<Category>> groupByParent = all.stream()
                .collect(Collectors.groupingBy(Category::getParentId));

        List<CategoryVO> roots = new ArrayList<>();
        List<Category> topLevel = groupByParent.getOrDefault(0L, new ArrayList<>());
        for (Category cat : topLevel) {
            CategoryVO vo = toVO(cat);
            List<Category> children = groupByParent.getOrDefault(cat.getId(), new ArrayList<>());
            vo.setChildren(children.stream().map(this::toVO).collect(Collectors.toList()));
            roots.add(vo);
        }
        return roots;
    }

    private CategoryVO toVO(Category cat) {
        CategoryVO vo = new CategoryVO();
        vo.setId(cat.getId());
        vo.setParentId(cat.getParentId());
        vo.setName(cat.getName());
        vo.setType(cat.getType());
        vo.setIcon(cat.getIcon());
        vo.setSortOrder(cat.getSortOrder());
        vo.setUserId(cat.getUserId());
        vo.setChildren(new ArrayList<>());
        return vo;
    }
}
