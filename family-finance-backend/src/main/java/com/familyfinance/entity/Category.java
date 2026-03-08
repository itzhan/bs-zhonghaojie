package com.familyfinance.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("category")
public class Category {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long parentId;      // 0=顶级分类
    private String name;
    private Integer type;       // 1=支出, 2=收入
    private String icon;
    private Integer sortOrder;
    private Long userId;        // NULL=系统默认, 非NULL=用户自定义
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;
    @TableLogic
    private Integer deleted;
}
