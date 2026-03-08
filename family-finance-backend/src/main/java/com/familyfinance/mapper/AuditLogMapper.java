package com.familyfinance.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.familyfinance.entity.AuditLog;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface AuditLogMapper extends BaseMapper<AuditLog> {
}
