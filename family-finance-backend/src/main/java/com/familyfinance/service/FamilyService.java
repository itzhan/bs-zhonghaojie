package com.familyfinance.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.familyfinance.common.exception.BusinessException;
import com.familyfinance.common.result.PageResult;
import com.familyfinance.dto.FamilyDTO;
import com.familyfinance.entity.Family;
import com.familyfinance.entity.User;
import com.familyfinance.mapper.FamilyMapper;
import com.familyfinance.mapper.UserMapper;
import com.familyfinance.security.SecurityUtil;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.List;

@Service
@RequiredArgsConstructor
public class FamilyService {

    private final FamilyMapper familyMapper;
    private final UserMapper userMapper;

    public PageResult<Family> page(int page, int size, String keyword) {
        LambdaQueryWrapper<Family> wrapper = new LambdaQueryWrapper<>();
        if (StringUtils.hasText(keyword)) {
            wrapper.like(Family::getName, keyword);
        }
        wrapper.orderByDesc(Family::getCreateTime);
        Page<Family> result = familyMapper.selectPage(new Page<>(page, size), wrapper);
        return new PageResult<>(result.getRecords(), result.getTotal(), page, size);
    }

    public Family getById(Long id) {
        Family family = familyMapper.selectById(id);
        if (family == null) throw new BusinessException("家庭不存在");
        return family;
    }

    public Family create(FamilyDTO dto) {
        Family family = new Family();
        family.setName(dto.getName());
        family.setDescription(dto.getDescription());
        family.setCreatedBy(SecurityUtil.getCurrentUserId());
        familyMapper.insert(family);
        // 将创建者加入家庭
        User user = userMapper.selectById(SecurityUtil.getCurrentUserId());
        user.setFamilyId(family.getId());
        userMapper.updateById(user);
        return family;
    }

    public void update(Long id, FamilyDTO dto) {
        Family family = familyMapper.selectById(id);
        if (family == null) throw new BusinessException("家庭不存在");
        family.setName(dto.getName());
        if (dto.getDescription() != null) family.setDescription(dto.getDescription());
        familyMapper.updateById(family);
    }

    public void delete(Long id) {
        familyMapper.deleteById(id);
    }

    public List<User> getMembers(Long familyId) {
        List<User> members = userMapper.selectList(
                new LambdaQueryWrapper<User>().eq(User::getFamilyId, familyId));
        members.forEach(u -> u.setPassword(null));
        return members;
    }

    public void addMember(Long familyId, Long userId) {
        Family family = familyMapper.selectById(familyId);
        if (family == null) throw new BusinessException("家庭不存在");
        User user = userMapper.selectById(userId);
        if (user == null) throw new BusinessException("用户不存在");
        user.setFamilyId(familyId);
        userMapper.updateById(user);
    }

    public void removeMember(Long familyId, Long userId) {
        User user = userMapper.selectById(userId);
        if (user == null) throw new BusinessException("用户不存在");
        if (user.getFamilyId() == null || !user.getFamilyId().equals(familyId)) {
            throw new BusinessException("该用户不属于此家庭");
        }
        user.setFamilyId(null);
        userMapper.updateById(user);
    }
}
