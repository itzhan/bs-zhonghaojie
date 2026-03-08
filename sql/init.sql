-- ============================================================
-- 家庭智能财务管理系统 - 数据库初始化脚本 (DDL)
-- ============================================================

DROP DATABASE IF EXISTS family_finance;
CREATE DATABASE family_finance DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE family_finance;

SET NAMES utf8mb4;
SET CHARACTER_SET_CLIENT = utf8mb4;
SET CHARACTER_SET_RESULTS = utf8mb4;
SET CHARACTER_SET_CONNECTION = utf8mb4;

-- -----------------------------------------------------------
-- 1. 家庭表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS family;
CREATE TABLE family (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    name        VARCHAR(100) NOT NULL COMMENT '家庭名称',
    description VARCHAR(500) DEFAULT NULL COMMENT '家庭描述',
    created_by  BIGINT       NOT NULL COMMENT '创建者用户ID',
    create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted     TINYINT      NOT NULL DEFAULT 0 COMMENT '逻辑删除(0=未删,1=已删)',
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='家庭表';

-- -----------------------------------------------------------
-- 2. 用户表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS user;
CREATE TABLE user (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    username    VARCHAR(50)  NOT NULL COMMENT '用户名',
    password    VARCHAR(255) NOT NULL COMMENT '密码(BCrypt)',
    nickname    VARCHAR(50)  DEFAULT NULL COMMENT '昵称',
    avatar      VARCHAR(255) DEFAULT NULL COMMENT '头像URL',
    email       VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
    phone       VARCHAR(20)  DEFAULT NULL COMMENT '手机号',
    role        TINYINT      NOT NULL DEFAULT 0 COMMENT '角色(0=普通用户,1=管理员)',
    family_id   BIGINT       DEFAULT NULL COMMENT '所属家庭ID',
    status      TINYINT      NOT NULL DEFAULT 1 COMMENT '状态(0=禁用,1=启用)',
    create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted     TINYINT      NOT NULL DEFAULT 0 COMMENT '逻辑删除(0=未删,1=已删)',
    PRIMARY KEY (id),
    UNIQUE KEY uk_username (username),
    KEY idx_family_id (family_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- -----------------------------------------------------------
-- 3. 账户表 (银行卡/支付宝/微信/现金等)
-- -----------------------------------------------------------
DROP TABLE IF EXISTS account;
CREATE TABLE account (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id     BIGINT       NOT NULL COMMENT '所属用户ID',
    name        VARCHAR(100) NOT NULL COMMENT '账户名称',
    type        TINYINT      NOT NULL COMMENT '账户类型(1=现金,2=银行卡,3=支付宝,4=微信,5=信用卡,6=其他)',
    balance     BIGINT       NOT NULL DEFAULT 0 COMMENT '余额(分)',
    icon        VARCHAR(50)  DEFAULT NULL COMMENT '图标',
    color       VARCHAR(20)  DEFAULT NULL COMMENT '颜色',
    sort_order  INT          NOT NULL DEFAULT 0 COMMENT '排序',
    status      TINYINT      NOT NULL DEFAULT 1 COMMENT '状态(0=禁用,1=启用)',
    remark      VARCHAR(255) DEFAULT NULL COMMENT '备注',
    create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted     TINYINT      NOT NULL DEFAULT 0 COMMENT '逻辑删除',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='账户表';

-- -----------------------------------------------------------
-- 4. 分类表 (支持二级分类)
-- -----------------------------------------------------------
DROP TABLE IF EXISTS category;
CREATE TABLE category (
    id          BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键',
    parent_id   BIGINT      NOT NULL DEFAULT 0 COMMENT '父分类ID(0=顶级)',
    name        VARCHAR(50) NOT NULL COMMENT '分类名称',
    type        TINYINT     NOT NULL COMMENT '分类类型(1=支出,2=收入)',
    icon        VARCHAR(50) DEFAULT NULL COMMENT '图标',
    sort_order  INT         NOT NULL DEFAULT 0 COMMENT '排序',
    user_id     BIGINT      DEFAULT NULL COMMENT '所属用户(NULL=系统默认)',
    create_time DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted     TINYINT     NOT NULL DEFAULT 0 COMMENT '逻辑删除',
    PRIMARY KEY (id),
    KEY idx_parent_id (parent_id),
    KEY idx_user_id (user_id),
    KEY idx_type (type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='分类表';

-- -----------------------------------------------------------
-- 5. 标签表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS tag;
CREATE TABLE tag (
    id          BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键',
    name        VARCHAR(50) NOT NULL COMMENT '标签名称',
    color       VARCHAR(20) DEFAULT NULL COMMENT '标签颜色',
    user_id     BIGINT      NOT NULL COMMENT '所属用户ID',
    create_time DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted     TINYINT     NOT NULL DEFAULT 0 COMMENT '逻辑删除',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='标签表';

-- -----------------------------------------------------------
-- 6. 交易记录表 (收入/支出/转账)
-- -----------------------------------------------------------
DROP TABLE IF EXISTS transaction_record;
CREATE TABLE transaction_record (
    id                  BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id             BIGINT       NOT NULL COMMENT '用户ID',
    account_id          BIGINT       NOT NULL COMMENT '账户ID',
    transfer_account_id BIGINT       DEFAULT NULL COMMENT '转入账户ID(仅转账)',
    category_id         BIGINT       DEFAULT NULL COMMENT '分类ID(转账可为空)',
    type                TINYINT      NOT NULL COMMENT '类型(1=支出,2=收入,3=转账)',
    amount              BIGINT       NOT NULL COMMENT '金额(分)',
    description         VARCHAR(500) DEFAULT NULL COMMENT '描述/备注',
    transaction_date    DATE         NOT NULL COMMENT '交易日期',
    audit_status        TINYINT      NOT NULL DEFAULT 0 COMMENT '审核状态(0=待审核,1=已通过,2=已驳回)',
    audited_by          BIGINT       DEFAULT NULL COMMENT '审核人ID',
    audit_remark        VARCHAR(255) DEFAULT NULL COMMENT '审核备注',
    audit_time          DATETIME     DEFAULT NULL COMMENT '审核时间',
    create_time         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted             TINYINT      NOT NULL DEFAULT 0 COMMENT '逻辑删除',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_account_id (account_id),
    KEY idx_category_id (category_id),
    KEY idx_transaction_date (transaction_date),
    KEY idx_audit_status (audit_status),
    KEY idx_type (type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='交易记录表';

-- -----------------------------------------------------------
-- 7. 交易-标签关联表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS transaction_tag;
CREATE TABLE transaction_tag (
    id             BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
    transaction_id BIGINT NOT NULL COMMENT '交易ID',
    tag_id         BIGINT NOT NULL COMMENT '标签ID',
    PRIMARY KEY (id),
    UNIQUE KEY uk_transaction_tag (transaction_id, tag_id),
    KEY idx_tag_id (tag_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='交易-标签关联表';

-- -----------------------------------------------------------
-- 8. 预算表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS budget;
CREATE TABLE budget (
    id              BIGINT   NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id         BIGINT   NOT NULL COMMENT '用户ID',
    category_id     BIGINT   DEFAULT NULL COMMENT '分类ID(NULL=总预算)',
    amount          BIGINT   NOT NULL COMMENT '预算金额(分)',
    period          TINYINT  NOT NULL DEFAULT 1 COMMENT '周期(1=月度,2=年度)',
    year            INT      NOT NULL COMMENT '年份',
    month           INT      DEFAULT NULL COMMENT '月份(月度预算必填)',
    alert_threshold INT      NOT NULL DEFAULT 80 COMMENT '预警阈值(%)',
    create_time     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted         TINYINT  NOT NULL DEFAULT 0 COMMENT '逻辑删除',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_year_month (year, month)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预算表';

-- -----------------------------------------------------------
-- 9. 储蓄目标表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS savings_goal;
CREATE TABLE savings_goal (
    id             BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id        BIGINT       NOT NULL COMMENT '用户ID',
    name           VARCHAR(100) NOT NULL COMMENT '目标名称',
    target_amount  BIGINT       NOT NULL COMMENT '目标金额(分)',
    current_amount BIGINT       NOT NULL DEFAULT 0 COMMENT '当前金额(分)',
    deadline       DATE         DEFAULT NULL COMMENT '截止日期',
    status         TINYINT      NOT NULL DEFAULT 0 COMMENT '状态(0=进行中,1=已完成,2=已放弃)',
    remark         VARCHAR(500) DEFAULT NULL COMMENT '备注',
    create_time    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted        TINYINT      NOT NULL DEFAULT 0 COMMENT '逻辑删除',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='储蓄目标表';

-- -----------------------------------------------------------
-- 10. 日程提醒表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS schedule;
CREATE TABLE schedule (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id     BIGINT       NOT NULL COMMENT '用户ID',
    title       VARCHAR(100) NOT NULL COMMENT '标题',
    content     VARCHAR(500) DEFAULT NULL COMMENT '内容',
    remind_date DATE         NOT NULL COMMENT '提醒日期',
    remind_time TIME         DEFAULT NULL COMMENT '提醒时间',
    repeat_type TINYINT      NOT NULL DEFAULT 0 COMMENT '重复(0=不重复,1=每天,2=每周,3=每月,4=每年)',
    status      TINYINT      NOT NULL DEFAULT 0 COMMENT '状态(0=待办,1=已完成)',
    create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted     TINYINT      NOT NULL DEFAULT 0 COMMENT '逻辑删除',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_remind_date (remind_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='日程提醒表';

-- -----------------------------------------------------------
-- 11. 消息通知表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS notification;
CREATE TABLE notification (
    id          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id     BIGINT       NOT NULL COMMENT '用户ID',
    title       VARCHAR(100) NOT NULL COMMENT '标题',
    content     VARCHAR(500) NOT NULL COMMENT '内容',
    type        TINYINT      NOT NULL COMMENT '类型(1=系统通知,2=预算预警,3=日程提醒,4=审核通知)',
    is_read     TINYINT      NOT NULL DEFAULT 0 COMMENT '已读(0=未读,1=已读)',
    create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_is_read (is_read)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='消息通知表';

-- -----------------------------------------------------------
-- 12. 系统配置表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS system_config;
CREATE TABLE system_config (
    id           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键',
    config_key   VARCHAR(100) NOT NULL COMMENT '配置键',
    config_value VARCHAR(500) NOT NULL COMMENT '配置值',
    description  VARCHAR(255) DEFAULT NULL COMMENT '描述',
    create_time  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_config_key (config_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统配置表';

-- -----------------------------------------------------------
-- 13. 操作审计日志表
-- -----------------------------------------------------------
DROP TABLE IF EXISTS audit_log;
CREATE TABLE audit_log (
    id          BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id     BIGINT        NOT NULL COMMENT '操作用户ID',
    username    VARCHAR(50)   DEFAULT NULL COMMENT '操作用户名',
    operation   VARCHAR(50)   NOT NULL COMMENT '操作类型',
    target_type VARCHAR(50)   DEFAULT NULL COMMENT '目标类型',
    target_id   BIGINT        DEFAULT NULL COMMENT '目标ID',
    detail      VARCHAR(1000) DEFAULT NULL COMMENT '详情',
    ip          VARCHAR(50)   DEFAULT NULL COMMENT 'IP地址',
    create_time DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    KEY idx_user_id (user_id),
    KEY idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作审计日志表';
