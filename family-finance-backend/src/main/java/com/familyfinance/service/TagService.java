package com.familyfinance.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.familyfinance.common.exception.BusinessException;
import com.familyfinance.dto.TagDTO;
import com.familyfinance.entity.Tag;
import com.familyfinance.mapper.TagMapper;
import com.familyfinance.security.SecurityUtil;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class TagService {

    private final TagMapper tagMapper;

    public List<Tag> listByCurrentUser() {
        return tagMapper.selectList(
                new LambdaQueryWrapper<Tag>()
                        .eq(Tag::getUserId, SecurityUtil.getCurrentUserId())
                        .orderByDesc(Tag::getCreateTime));
    }

    public Tag getById(Long id) {
        Tag tag = tagMapper.selectById(id);
        if (tag == null) throw new BusinessException("标签不存在");
        return tag;
    }

    public Tag create(TagDTO dto) {
        Tag tag = new Tag();
        tag.setName(dto.getName());
        tag.setColor(dto.getColor());
        tag.setUserId(SecurityUtil.getCurrentUserId());
        tagMapper.insert(tag);
        return tag;
    }

    public void update(Long id, TagDTO dto) {
        Tag tag = tagMapper.selectById(id);
        if (tag == null) throw new BusinessException("标签不存在");
        tag.setName(dto.getName());
        if (dto.getColor() != null) tag.setColor(dto.getColor());
        tagMapper.updateById(tag);
    }

    public void delete(Long id) {
        tagMapper.deleteById(id);
    }
}
