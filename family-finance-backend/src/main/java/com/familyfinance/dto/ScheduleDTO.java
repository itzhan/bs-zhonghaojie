package com.familyfinance.dto;

import lombok.Data;
import javax.validation.constraints.NotBlank;
import javax.validation.constraints.NotNull;
import java.time.LocalDate;
import java.time.LocalTime;

@Data
public class ScheduleDTO {
    @NotBlank(message = "标题不能为空")
    private String title;

    private String content;

    @NotNull(message = "提醒日期不能为空")
    private LocalDate remindDate;

    private LocalTime remindTime;
    private Integer repeatType;
    private Integer status;
}
