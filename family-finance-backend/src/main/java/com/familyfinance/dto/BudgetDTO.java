package com.familyfinance.dto;

import lombok.Data;
import javax.validation.constraints.NotNull;

@Data
public class BudgetDTO {
    private Long categoryId;

    @NotNull(message = "预算金额不能为空")
    private Long amount;

    @NotNull(message = "周期类型不能为空")
    private Integer period;

    @NotNull(message = "年份不能为空")
    private Integer year;

    private Integer month;
    private Integer alertThreshold;
}
