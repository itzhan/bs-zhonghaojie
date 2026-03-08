package com.familyfinance.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.familyfinance.common.exception.BusinessException;
import com.familyfinance.dto.SystemConfigDTO;
import com.familyfinance.entity.SystemConfig;
import com.familyfinance.mapper.SystemConfigMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class SystemConfigService {

    private final SystemConfigMapper systemConfigMapper;

    public List<SystemConfig> listAll() {
        return systemConfigMapper.selectList(new LambdaQueryWrapper<SystemConfig>().orderByAsc(SystemConfig::getId));
    }

    public SystemConfig getByKey(String key) {
        return systemConfigMapper.selectOne(
                new LambdaQueryWrapper<SystemConfig>().eq(SystemConfig::getConfigKey, key));
    }

    public SystemConfig create(SystemConfigDTO dto) {
        SystemConfig existing = getByKey(dto.getConfigKey());
        if (existing != null) throw new BusinessException("配置键已存在");
        SystemConfig config = new SystemConfig();
        config.setConfigKey(dto.getConfigKey());
        config.setConfigValue(dto.getConfigValue());
        config.setDescription(dto.getDescription());
        systemConfigMapper.insert(config);
        return config;
    }

    public void update(Long id, SystemConfigDTO dto) {
        SystemConfig config = systemConfigMapper.selectById(id);
        if (config == null) throw new BusinessException("配置不存在");
        if (dto.getConfigValue() != null) config.setConfigValue(dto.getConfigValue());
        if (dto.getDescription() != null) config.setDescription(dto.getDescription());
        systemConfigMapper.updateById(config);
    }

    public void delete(Long id) {
        systemConfigMapper.deleteById(id);
    }
}
