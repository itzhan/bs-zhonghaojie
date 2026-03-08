package com.familyfinance.dto;

import lombok.Data;
import javax.validation.constraints.NotBlank;

@Data
public class SystemConfigDTO {
    @NotBlank(message = "配置键不能为空")
    private String configKey;
    @NotBlank(message = "配置值不能为空")
    private String configValue;
    private String description;
}
