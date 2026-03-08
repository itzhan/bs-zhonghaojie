package com.familyfinance.dto;

import lombok.Data;
import javax.validation.constraints.NotBlank;
import javax.validation.constraints.NotNull;

@Data
public class AccountDTO {
    @NotBlank(message = "账户名称不能为空")
    private String name;

    @NotNull(message = "账户类型不能为空")
    private Integer type;

    private Long balance;
    private String icon;
    private String color;
    private Integer sortOrder;
    private String remark;
}
