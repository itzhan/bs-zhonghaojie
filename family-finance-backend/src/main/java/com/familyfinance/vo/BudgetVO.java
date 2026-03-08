package com.familyfinance.vo;

import lombok.Data;
import java.time.LocalDateTime;

@Data
public class BudgetVO {
    private Long id;
    private Long userId;
    private Long categoryId;
    private Long amount;
    private Integer period;
    private Integer year;
    private Integer month;
    private Integer alertThreshold;
    private Long usedAmount;        // 已使用金额
    private Integer usagePercent;   // 使用百分比
    private Boolean overBudget;     // 是否超预算
    private LocalDateTime createTime;
}
