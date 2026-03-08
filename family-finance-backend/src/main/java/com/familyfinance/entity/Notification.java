package com.familyfinance.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("notification")
public class Notification {
    @TableId(type = IdType.AUTO)
    private Long id;
    private Long userId;
    private String title;
    private String content;
    private Integer type;       // 1=系统通知,2=预算预警,3=日程提醒,4=审核通知
    private Integer isRead;     // 0=未读, 1=已读
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
}
