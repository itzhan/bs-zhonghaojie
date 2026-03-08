package com.familyfinance.dto;

import lombok.Data;
import javax.validation.constraints.NotBlank;

@Data
public class FamilyDTO {
    @NotBlank(message = "家庭名称不能为空")
    private String name;
    private String description;
}
