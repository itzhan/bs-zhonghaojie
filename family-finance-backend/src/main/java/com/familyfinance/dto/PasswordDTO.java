package com.familyfinance.dto;

import lombok.Data;
import javax.validation.constraints.NotBlank;

@Data
public class PasswordDTO {
    @NotBlank(message = "旧密码不能为空")
    private String oldPassword;
    @NotBlank(message = "新密码不能为空")
    private String newPassword;
}
