package com.familyfinance.dto;

import lombok.Data;
import javax.validation.constraints.NotBlank;
import javax.validation.constraints.NotNull;
import java.time.LocalDate;

@Data
public class SavingsGoalDTO {
    @NotBlank(message = "目标名称不能为空")
    private String name;

    @NotNull(message = "目标金额不能为空")
    private Long targetAmount;

    private Long currentAmount;
    private LocalDate deadline;
    private Integer status;
    private String remark;
}
