package com.familyfinance.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("budget")
public class Budget {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long userId;
    private Long categoryId;        // NULL=总预算
    private Long amount;            // 以分为单位
    private Integer period;         // 1=月度, 2=年度
    private Integer year;
    private Integer month;          // 月度预算必填
    private Integer alertThreshold; // 预警阈值(%)
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;
    @TableLogic
    private Integer deleted;
}
