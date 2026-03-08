package com.familyfinance.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("account")
public class Account {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long userId;
    private String name;
    private Integer type;       // 1=现金,2=银行卡,3=支付宝,4=微信,5=信用卡,6=其他
    private Long balance;       // 以分为单位
    private String icon;
    private String color;
    private Integer sortOrder;
    private Integer status;     // 0=禁用, 1=启用
    private String remark;
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;
    @TableLogic
    private Integer deleted;
}
