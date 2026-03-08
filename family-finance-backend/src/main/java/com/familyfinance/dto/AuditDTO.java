package com.familyfinance.dto;

import lombok.Data;
import javax.validation.constraints.NotNull;

@Data
public class AuditDTO {
    @NotNull(message = "审核状态不能为空")
    private Integer auditStatus;    // 1=通过, 2=驳回
    private String auditRemark;
}
