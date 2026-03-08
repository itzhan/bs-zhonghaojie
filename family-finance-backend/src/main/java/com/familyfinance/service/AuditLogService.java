package com.familyfinance.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.familyfinance.common.result.PageResult;
import com.familyfinance.entity.AuditLog;
import com.familyfinance.mapper.AuditLogMapper;
import com.familyfinance.security.SecurityUtil;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import javax.servlet.http.HttpServletRequest;
import java.time.LocalDate;

@Service
@RequiredArgsConstructor
public class AuditLogService {

    private final AuditLogMapper auditLogMapper;

    public PageResult<AuditLog> page(int page, int size, String operation, String targetType,
                                      Long userId, LocalDate startDate, LocalDate endDate) {
        LambdaQueryWrapper<AuditLog> wrapper = new LambdaQueryWrapper<>();
        if (StringUtils.hasText(operation)) wrapper.eq(AuditLog::getOperation, operation);
        if (StringUtils.hasText(targetType)) wrapper.eq(AuditLog::getTargetType, targetType);
        if (userId != null) wrapper.eq(AuditLog::getUserId, userId);
        if (startDate != null) wrapper.ge(AuditLog::getCreateTime, startDate.atStartOfDay());
        if (endDate != null) wrapper.le(AuditLog::getCreateTime, endDate.plusDays(1).atStartOfDay());
        wrapper.orderByDesc(AuditLog::getCreateTime);
        Page<AuditLog> result = auditLogMapper.selectPage(new Page<>(page, size), wrapper);
        return new PageResult<>(result.getRecords(), result.getTotal(), page, size);
    }

    public void log(String operation, String targetType, Long targetId, String detail, HttpServletRequest request) {
        AuditLog log = new AuditLog();
        log.setUserId(SecurityUtil.getCurrentUserId());
        log.setUsername(SecurityUtil.getCurrentUsername());
        log.setOperation(operation);
        log.setTargetType(targetType);
        log.setTargetId(targetId);
        log.setDetail(detail);
        log.setIp(request != null ? getClientIp(request) : "unknown");
        auditLogMapper.insert(log);
    }

    private String getClientIp(HttpServletRequest request) {
        String ip = request.getHeader("X-Forwarded-For");
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("X-Real-IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getRemoteAddr();
        }
        return ip;
    }
}
