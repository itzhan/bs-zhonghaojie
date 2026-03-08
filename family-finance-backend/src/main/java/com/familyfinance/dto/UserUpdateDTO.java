package com.familyfinance.dto;

import lombok.Data;

@Data
public class UserUpdateDTO {
    private String nickname;
    private String avatar;
    private String email;
    private String phone;
    private String password;
    private Integer role;
    private Integer status;
    private Long familyId;
}
