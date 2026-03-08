package com.familyfinance.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@TableName("transaction_record")
public class TransactionRecord {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long userId;
    private Long accountId;
    private Long transferAccountId;     // 转入账户ID(仅转账)
    private Long categoryId;
    private Integer type;               // 1=支出, 2=收入, 3=转账
    private Long amount;                // 以分为单位
    private String description;
    private LocalDate transactionDate;
    private Integer auditStatus;        // 0=待审核, 1=已通过, 2=已驳回
    private Long auditedBy;
    private String auditRemark;
    private LocalDateTime auditTime;
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;
    @TableLogic
    private Integer deleted;

    // ── 非数据库字段，查询时填充 ──
    @TableField(exist = false)
    private String categoryName;
    @TableField(exist = false)
    private String accountName;
}
