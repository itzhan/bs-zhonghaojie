# 数据库设计文档

## 概述

- 数据库：MySQL 8.0
- 数据库名：family_finance
- 字符集：utf8mb4
- 排序规则：utf8mb4_general_ci
- 金额单位：分（1元 = 100分）
- 软删除：deleted 字段（0=未删, 1=已删）

## 实体关系

```
family (1) ←→ (N) user
user (1) ←→ (N) account
user (1) ←→ (N) transaction_record
user (1) ←→ (N) budget
user (1) ←→ (N) savings_goal
user (1) ←→ (N) schedule
user (1) ←→ (N) notification
user (1) ←→ (N) tag
transaction_record (N) ←→ (N) tag (通过 transaction_tag)
category (1) ←→ (N) category (自关联, parent_id)
category (1) ←→ (N) transaction_record
category (1) ←→ (N) budget
```

## 表结构

### 1. family - 家庭表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, AUTO_INCREMENT | 主键 |
| name | VARCHAR(100) | NOT NULL | 家庭名称 |
| description | VARCHAR(500) | | 描述 |
| created_by | BIGINT | NOT NULL | 创建者用户ID |
| create_time | DATETIME | NOT NULL | 创建时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |
| deleted | TINYINT | NOT NULL, DEFAULT 0 | 逻辑删除 |

### 2. user - 用户表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, AUTO_INCREMENT | 主键 |
| username | VARCHAR(50) | NOT NULL, UNIQUE | 用户名 |
| password | VARCHAR(255) | NOT NULL | 密码(BCrypt) |
| nickname | VARCHAR(50) | | 昵称 |
| avatar | VARCHAR(255) | | 头像URL |
| email | VARCHAR(100) | | 邮箱 |
| phone | VARCHAR(20) | | 手机号 |
| role | TINYINT | NOT NULL, DEFAULT 0 | 角色(0=普通,1=管理员) |
| family_id | BIGINT | FK → family.id | 所属家庭 |
| status | TINYINT | NOT NULL, DEFAULT 1 | 状态(0=禁用,1=启用) |
| create_time | DATETIME | NOT NULL | 创建时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |
| deleted | TINYINT | NOT NULL, DEFAULT 0 | 逻辑删除 |

### 3. account - 账户表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, AUTO_INCREMENT | 主键 |
| user_id | BIGINT | NOT NULL, FK → user.id | 所属用户 |
| name | VARCHAR(100) | NOT NULL | 账户名称 |
| type | TINYINT | NOT NULL | 类型(1=现金,2=银行卡,3=支付宝,4=微信,5=信用卡,6=其他) |
| balance | BIGINT | NOT NULL, DEFAULT 0 | 余额(分) |
| icon | VARCHAR(50) | | 图标 |
| color | VARCHAR(20) | | 颜色 |
| sort_order | INT | NOT NULL, DEFAULT 0 | 排序 |
| status | TINYINT | NOT NULL, DEFAULT 1 | 状态 |
| remark | VARCHAR(255) | | 备注 |
| create_time | DATETIME | NOT NULL | 创建时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |
| deleted | TINYINT | NOT NULL, DEFAULT 0 | 逻辑删除 |

### 4. category - 分类表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, AUTO_INCREMENT | 主键 |
| parent_id | BIGINT | NOT NULL, DEFAULT 0 | 父分类(0=顶级) |
| name | VARCHAR(50) | NOT NULL | 名称 |
| type | TINYINT | NOT NULL | 类型(1=支出,2=收入) |
| icon | VARCHAR(50) | | 图标 |
| sort_order | INT | NOT NULL, DEFAULT 0 | 排序 |
| user_id | BIGINT | | 所属用户(NULL=系统默认) |
| create_time | DATETIME | NOT NULL | 创建时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |
| deleted | TINYINT | NOT NULL, DEFAULT 0 | 逻辑删除 |

### 5. tag - 标签表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, AUTO_INCREMENT | 主键 |
| name | VARCHAR(50) | NOT NULL | 标签名 |
| color | VARCHAR(20) | | 颜色 |
| user_id | BIGINT | NOT NULL, FK → user.id | 所属用户 |
| create_time | DATETIME | NOT NULL | 创建时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |
| deleted | TINYINT | NOT NULL, DEFAULT 0 | 逻辑删除 |

### 6. transaction_record - 交易记录表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, AUTO_INCREMENT | 主键 |
| user_id | BIGINT | NOT NULL | 用户ID |
| account_id | BIGINT | NOT NULL | 账户ID |
| transfer_account_id | BIGINT | | 转入账户(仅转账) |
| category_id | BIGINT | | 分类ID(转账可空) |
| type | TINYINT | NOT NULL | 类型(1=支出,2=收入,3=转账) |
| amount | BIGINT | NOT NULL | 金额(分) |
| description | VARCHAR(500) | | 描述 |
| transaction_date | DATE | NOT NULL | 交易日期 |
| audit_status | TINYINT | NOT NULL, DEFAULT 0 | 审核(0=待审,1=通过,2=驳回) |
| audited_by | BIGINT | | 审核人ID |
| audit_remark | VARCHAR(255) | | 审核备注 |
| audit_time | DATETIME | | 审核时间 |
| create_time | DATETIME | NOT NULL | 创建时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |
| deleted | TINYINT | NOT NULL, DEFAULT 0 | 逻辑删除 |

### 7. transaction_tag - 交易-标签关联表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, AUTO_INCREMENT | 主键 |
| transaction_id | BIGINT | NOT NULL | 交易ID |
| tag_id | BIGINT | NOT NULL | 标签ID |

UNIQUE(transaction_id, tag_id)

### 8. budget - 预算表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, AUTO_INCREMENT | 主键 |
| user_id | BIGINT | NOT NULL | 用户ID |
| category_id | BIGINT | | 分类(NULL=总预算) |
| amount | BIGINT | NOT NULL | 预算金额(分) |
| period | TINYINT | NOT NULL, DEFAULT 1 | 周期(1=月,2=年) |
| year | INT | NOT NULL | 年份 |
| month | INT | | 月份 |
| alert_threshold | INT | NOT NULL, DEFAULT 80 | 预警阈值(%) |
| create_time | DATETIME | NOT NULL | 创建时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |
| deleted | TINYINT | NOT NULL, DEFAULT 0 | 逻辑删除 |

### 9. savings_goal - 储蓄目标表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, AUTO_INCREMENT | 主键 |
| user_id | BIGINT | NOT NULL | 用户ID |
| name | VARCHAR(100) | NOT NULL | 目标名称 |
| target_amount | BIGINT | NOT NULL | 目标金额(分) |
| current_amount | BIGINT | NOT NULL, DEFAULT 0 | 当前金额(分) |
| deadline | DATE | | 截止日期 |
| status | TINYINT | NOT NULL, DEFAULT 0 | 状态(0=进行中,1=完成,2=放弃) |
| remark | VARCHAR(500) | | 备注 |
| create_time | DATETIME | NOT NULL | 创建时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |
| deleted | TINYINT | NOT NULL, DEFAULT 0 | 逻辑删除 |

### 10. schedule - 日程提醒表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, AUTO_INCREMENT | 主键 |
| user_id | BIGINT | NOT NULL | 用户ID |
| title | VARCHAR(100) | NOT NULL | 标题 |
| content | VARCHAR(500) | | 内容 |
| remind_date | DATE | NOT NULL | 提醒日期 |
| remind_time | TIME | | 提醒时间 |
| repeat_type | TINYINT | NOT NULL, DEFAULT 0 | 重复(0=不重复,1=天,2=周,3=月,4=年) |
| status | TINYINT | NOT NULL, DEFAULT 0 | 状态(0=待办,1=完成) |
| create_time | DATETIME | NOT NULL | 创建时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |
| deleted | TINYINT | NOT NULL, DEFAULT 0 | 逻辑删除 |

### 11. notification - 消息通知表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, AUTO_INCREMENT | 主键 |
| user_id | BIGINT | NOT NULL | 用户ID |
| title | VARCHAR(100) | NOT NULL | 标题 |
| content | VARCHAR(500) | NOT NULL | 内容 |
| type | TINYINT | NOT NULL | 类型(1=系统,2=预算,3=日程,4=审核) |
| is_read | TINYINT | NOT NULL, DEFAULT 0 | 已读(0=未读,1=已读) |
| create_time | DATETIME | NOT NULL | 创建时间 |

### 12. system_config - 系统配置表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, AUTO_INCREMENT | 主键 |
| config_key | VARCHAR(100) | NOT NULL, UNIQUE | 配置键 |
| config_value | VARCHAR(500) | NOT NULL | 配置值 |
| description | VARCHAR(255) | | 描述 |
| create_time | DATETIME | NOT NULL | 创建时间 |
| update_time | DATETIME | NOT NULL | 更新时间 |

### 13. audit_log - 操作审计日志表

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | BIGINT | PK, AUTO_INCREMENT | 主键 |
| user_id | BIGINT | NOT NULL | 操作用户ID |
| username | VARCHAR(50) | | 操作用户名 |
| operation | VARCHAR(50) | NOT NULL | 操作类型 |
| target_type | VARCHAR(50) | | 目标类型 |
| target_id | BIGINT | | 目标ID |
| detail | VARCHAR(1000) | | 详情 |
| ip | VARCHAR(50) | | IP地址 |
| create_time | DATETIME | NOT NULL | 创建时间 |

## 索引设计

| 表名 | 索引名 | 字段 | 说明 |
|------|--------|------|------|
| user | uk_username | username | 唯一索引 |
| user | idx_family_id | family_id | 按家庭查询 |
| account | idx_user_id | user_id | 按用户查询 |
| category | idx_parent_id | parent_id | 按父分类查询 |
| category | idx_type | type | 按类型查询 |
| transaction_record | idx_user_id | user_id | 按用户查询 |
| transaction_record | idx_transaction_date | transaction_date | 按日期查询 |
| transaction_record | idx_audit_status | audit_status | 按审核状态查询 |
| transaction_tag | uk_transaction_tag | transaction_id, tag_id | 唯一联合索引 |
| budget | idx_user_id | user_id | 按用户查询 |
| budget | idx_year_month | year, month | 按年月查询 |
| savings_goal | idx_user_id | user_id | 按用户查询 |
| schedule | idx_user_id | user_id | 按用户查询 |
| schedule | idx_remind_date | remind_date | 按提醒日期查询 |
| notification | idx_user_id | user_id | 按用户查询 |
| notification | idx_is_read | is_read | 按已读状态查询 |
| system_config | uk_config_key | config_key | 唯一索引 |
| audit_log | idx_user_id | user_id | 按用户查询 |
| audit_log | idx_create_time | create_time | 按时间查询 |
