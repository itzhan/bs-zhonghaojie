# 家庭智能财务管理系统 API 文档

## 目录
- [API 概述](#api-概述)
- [认证 (Auth)](#认证-auth)
- [用户 (Users)](#用户-users)
- [家庭 (Families)](#家庭-families)
- [账户 (Accounts)](#账户-accounts)
- [分类 (Categories)](#分类-categories)
- [标签 (Tags)](#标签-tags)
- [交易记录 (Transactions)](#交易记录-transactions)
- [预算 (Budgets)](#预算-budgets)
- [储蓄目标 (Savings Goals)](#储蓄目标-savings-goals)
- [日程 (Schedules)](#日程-schedules)
- [通知 (Notifications)](#通知-notifications)
- [系统配置 (System Config)](#系统配置-system-config)
- [审计日志 (Audit Logs)](#审计日志-audit-logs)
- [统计 (Statistics)](#统计-statistics)
- [错误码说明](#错误码说明)

---

## API 概述

### 基础信息
- **Base URL**: `http://localhost:8080/api`
- **认证方式**: JWT Bearer Token
- **Content-Type**: `application/json`
- **响应格式**: 统一 JSON 格式

### 统一响应格式

#### 成功响应
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    // 响应数据
  }
}
```

#### 分页响应
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "records": [],
    "total": 100,
    "page": 1,
    "size": 10
  }
}
```

#### 错误响应
```json
{
  "code": 400,
  "message": "错误信息",
  "data": null
}
```

### 金额说明
- 所有金额字段以**分（cents）**为单位存储
- 1元 = 100分
- 例如：`10000` 表示 100.00 元

### 认证说明
- 需要在请求头中添加：`Authorization: Bearer {token}`
- 未标注 `(admin)` 的接口普通用户可访问
- 标注 `(admin)` 的接口需要管理员权限

---

## 认证 (Auth)

### POST /auth/login
用户登录

**请求体**
```json
{
  "username": "admin",
  "password": "123456"
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "登录成功",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "userId": 1,
    "username": "admin",
    "nickname": "管理员",
    "role": "ADMIN",
    "avatar": "https://example.com/avatar.jpg"
  }
}
```

**字段说明**
- `token`: JWT 令牌，后续请求需在 Header 中携带
- `userId`: 用户ID
- `username`: 用户名
- `nickname`: 昵称
- `role`: 角色（ADMIN/USER）
- `avatar`: 头像URL

---

### POST /auth/register
用户注册

**请求体**
```json
{
  "username": "user001",
  "password": "123456",
  "nickname": "用户001",
  "email": "user001@example.com",
  "phone": "13800138000"
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "注册成功",
  "data": null
}
```

---

## 用户 (Users)

### GET /users/current
获取当前用户信息

**请求头**
```
Authorization: Bearer {token}
```

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "id": 1,
    "username": "admin",
    "nickname": "管理员",
    "email": "admin@example.com",
    "phone": "13800138000",
    "avatar": "https://example.com/avatar.jpg",
    "role": "ADMIN",
    "status": "ACTIVE",
    "createTime": "2024-01-01T00:00:00"
  }
}
```

---

### PUT /users/profile
更新个人资料

**请求体**
```json
{
  "nickname": "新昵称",
  "avatar": "https://example.com/new-avatar.jpg",
  "email": "newemail@example.com",
  "phone": "13900139000"
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "更新成功",
  "data": {
    "id": 1,
    "nickname": "新昵称",
    "avatar": "https://example.com/new-avatar.jpg",
    "email": "newemail@example.com",
    "phone": "13900139000"
  }
}
```

---

### PUT /users/password
修改密码

**请求体**
```json
{
  "oldPassword": "123456",
  "newPassword": "654321"
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "密码修改成功",
  "data": null
}
```

---

### GET /users
获取用户列表（管理员）

**查询参数**
- `page`: 页码（默认：1）
- `size`: 每页数量（默认：10）
- `keyword`: 关键词（用户名/昵称）
- `role`: 角色筛选（ADMIN/USER）
- `status`: 状态筛选（ACTIVE/INACTIVE）

**请求示例**
```
GET /users?page=1&size=10&keyword=admin&role=ADMIN
```

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "records": [
      {
        "id": 1,
        "username": "admin",
        "nickname": "管理员",
        "email": "admin@example.com",
        "phone": "13800138000",
        "role": "ADMIN",
        "status": "ACTIVE",
        "createTime": "2024-01-01T00:00:00"
      }
    ],
    "total": 1,
    "page": 1,
    "size": 10
  }
}
```

---

### GET /users/{id}
获取用户详情（管理员）

**路径参数**
- `id`: 用户ID

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "id": 1,
    "username": "admin",
    "nickname": "管理员",
    "email": "admin@example.com",
    "phone": "13800138000",
    "avatar": "https://example.com/avatar.jpg",
    "role": "ADMIN",
    "status": "ACTIVE",
    "createTime": "2024-01-01T00:00:00"
  }
}
```

---

### PUT /users/{id}
更新用户信息（管理员）

**路径参数**
- `id`: 用户ID

**请求体**
```json
{
  "nickname": "新昵称",
  "email": "newemail@example.com",
  "phone": "13900139000",
  "role": "USER",
  "status": "ACTIVE"
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "更新成功",
  "data": {
    "id": 1,
    "nickname": "新昵称",
    "email": "newemail@example.com",
    "phone": "13900139000",
    "role": "USER",
    "status": "ACTIVE"
  }
}
```

---

### DELETE /users/{id}
删除用户（管理员）

**路径参数**
- `id`: 用户ID

**响应示例**
```json
{
  "code": 200,
  "message": "删除成功",
  "data": null
}
```

---

## 家庭 (Families)

### GET /families
获取家庭列表

**查询参数**
- `page`: 页码（默认：1）
- `size`: 每页数量（默认：10）
- `keyword`: 关键词（家庭名称）

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "records": [
      {
        "id": 1,
        "name": "我的家庭",
        "description": "家庭描述",
        "memberCount": 3,
        "createTime": "2024-01-01T00:00:00"
      }
    ],
    "total": 1,
    "page": 1,
    "size": 10
  }
}
```

---

### GET /families/{id}
获取家庭详情

**路径参数**
- `id`: 家庭ID

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "id": 1,
    "name": "我的家庭",
    "description": "家庭描述",
    "memberCount": 3,
    "createTime": "2024-01-01T00:00:00",
    "updateTime": "2024-01-01T00:00:00"
  }
}
```

---

### POST /families
创建家庭

**请求体**
```json
{
  "name": "我的家庭",
  "description": "家庭描述"
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "创建成功",
  "data": {
    "id": 1,
    "name": "我的家庭",
    "description": "家庭描述",
    "createTime": "2024-01-01T00:00:00"
  }
}
```

---

### PUT /families/{id}
更新家庭信息

**路径参数**
- `id`: 家庭ID

**请求体**
```json
{
  "name": "更新后的家庭名称",
  "description": "更新后的描述"
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "更新成功",
  "data": {
    "id": 1,
    "name": "更新后的家庭名称",
    "description": "更新后的描述",
    "updateTime": "2024-01-01T00:00:00"
  }
}
```

---

### DELETE /families/{id}
删除家庭

**路径参数**
- `id`: 家庭ID

**响应示例**
```json
{
  "code": 200,
  "message": "删除成功",
  "data": null
}
```

---

### GET /families/{id}/members
获取家庭成员列表

**路径参数**
- `id`: 家庭ID

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": [
    {
      "userId": 1,
      "username": "user001",
      "nickname": "用户001",
      "avatar": "https://example.com/avatar.jpg",
      "role": "MEMBER",
      "joinTime": "2024-01-01T00:00:00"
    }
  ]
}
```

---

### POST /families/{id}/members/{userId}
添加家庭成员

**路径参数**
- `id`: 家庭ID
- `userId`: 用户ID

**响应示例**
```json
{
  "code": 200,
  "message": "添加成功",
  "data": null
}
```

---

### DELETE /families/{id}/members/{userId}
移除家庭成员

**路径参数**
- `id`: 家庭ID
- `userId`: 用户ID

**响应示例**
```json
{
  "code": 200,
  "message": "移除成功",
  "data": null
}
```

---

## 账户 (Accounts)

### GET /accounts
获取当前用户的账户列表

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": [
    {
      "id": 1,
      "name": "现金",
      "type": 1,
      "typeName": "现金",
      "balance": 100000,
      "icon": "cash",
      "color": "#FF5722",
      "remark": "日常现金",
      "createTime": "2024-01-01T00:00:00"
    }
  ]
}
```

**账户类型说明**
- `1`: 现金
- `2`: 银行卡
- `3`: 信用卡
- `4`: 支付宝
- `5`: 微信
- `6`: 其他

---

### GET /accounts/user/{userId}
获取指定用户的账户列表（管理员）

**路径参数**
- `userId`: 用户ID

**响应格式**: 同 `GET /accounts`

---

### GET /accounts/{id}
获取账户详情

**路径参数**
- `id`: 账户ID

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "id": 1,
    "name": "现金",
    "type": 1,
    "typeName": "现金",
    "balance": 100000,
    "icon": "cash",
    "color": "#FF5722",
    "remark": "日常现金",
    "createTime": "2024-01-01T00:00:00",
    "updateTime": "2024-01-01T00:00:00"
  }
}
```

---

### POST /accounts
创建账户

**请求体**
```json
{
  "name": "现金",
  "type": 1,
  "balance": 100000,
  "icon": "cash",
  "color": "#FF5722",
  "remark": "日常现金"
}
```

**字段说明**
- `name`: 账户名称（必填）
- `type`: 账户类型，1-6（必填）
- `balance`: 初始余额（分），默认 0
- `icon`: 图标名称（可选）
- `color`: 颜色代码（可选）
- `remark`: 备注（可选）

**响应示例**
```json
{
  "code": 200,
  "message": "创建成功",
  "data": {
    "id": 1,
    "name": "现金",
    "type": 1,
    "balance": 100000,
    "icon": "cash",
    "color": "#FF5722",
    "remark": "日常现金",
    "createTime": "2024-01-01T00:00:00"
  }
}
```

---

### PUT /accounts/{id}
更新账户信息

**路径参数**
- `id`: 账户ID

**请求体**
```json
{
  "name": "更新后的账户名",
  "type": 2,
  "icon": "bank",
  "color": "#2196F3",
  "remark": "更新后的备注"
}
```

**注意**: `balance` 字段不能直接修改，需通过交易记录变更

**响应示例**
```json
{
  "code": 200,
  "message": "更新成功",
  "data": {
    "id": 1,
    "name": "更新后的账户名",
    "type": 2,
    "balance": 100000,
    "icon": "bank",
    "color": "#2196F3",
    "remark": "更新后的备注",
    "updateTime": "2024-01-01T00:00:00"
  }
}
```

---

### DELETE /accounts/{id}
删除账户

**路径参数**
- `id`: 账户ID

**响应示例**
```json
{
  "code": 200,
  "message": "删除成功",
  "data": null
}
```

---

## 分类 (Categories)

### GET /categories/tree
获取当前用户的分类树

**查询参数**
- `type`: 分类类型（1=支出, 2=收入）

**请求示例**
```
GET /categories/tree?type=1
```

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": [
    {
      "id": 1,
      "parentId": 0,
      "name": "餐饮",
      "type": 1,
      "icon": "food",
      "sortOrder": 1,
      "children": [
        {
          "id": 2,
          "parentId": 1,
          "name": "早餐",
          "type": 1,
          "icon": "breakfast",
          "sortOrder": 1,
          "children": []
        }
      ]
    }
  ]
}
```

---

### GET /categories/tree/all
获取所有分类树（管理员）

**查询参数**
- `type`: 分类类型（1=支出, 2=收入）

**响应格式**: 同 `GET /categories/tree`

---

### GET /categories
获取分类列表（扁平结构）

**查询参数**
- `type`: 分类类型（1=支出, 2=收入）

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": [
    {
      "id": 1,
      "parentId": 0,
      "name": "餐饮",
      "type": 1,
      "icon": "food",
      "sortOrder": 1
    },
    {
      "id": 2,
      "parentId": 1,
      "name": "早餐",
      "type": 1,
      "icon": "breakfast",
      "sortOrder": 1
    }
  ]
}
```

---

### GET /categories/{id}
获取分类详情

**路径参数**
- `id`: 分类ID

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "id": 1,
    "parentId": 0,
    "name": "餐饮",
    "type": 1,
    "icon": "food",
    "sortOrder": 1,
    "createTime": "2024-01-01T00:00:00"
  }
}
```

---

### POST /categories
创建分类

**请求体**
```json
{
  "parentId": 0,
  "name": "餐饮",
  "type": 1,
  "icon": "food",
  "sortOrder": 1
}
```

**字段说明**
- `parentId`: 父分类ID，0 表示顶级分类（必填）
- `name`: 分类名称（必填）
- `type`: 分类类型，1=支出, 2=收入（必填）
- `icon`: 图标名称（可选）
- `sortOrder`: 排序顺序（可选）

**响应示例**
```json
{
  "code": 200,
  "message": "创建成功",
  "data": {
    "id": 1,
    "parentId": 0,
    "name": "餐饮",
    "type": 1,
    "icon": "food",
    "sortOrder": 1,
    "createTime": "2024-01-01T00:00:00"
  }
}
```

---

### PUT /categories/{id}
更新分类

**路径参数**
- `id`: 分类ID

**请求体**
```json
{
  "name": "更新后的分类名",
  "icon": "new-icon",
  "sortOrder": 2
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "更新成功",
  "data": {
    "id": 1,
    "parentId": 0,
    "name": "更新后的分类名",
    "type": 1,
    "icon": "new-icon",
    "sortOrder": 2,
    "updateTime": "2024-01-01T00:00:00"
  }
}
```

---

### DELETE /categories/{id}
删除分类

**路径参数**
- `id`: 分类ID

**响应示例**
```json
{
  "code": 200,
  "message": "删除成功",
  "data": null
}
```

---

## 标签 (Tags)

### GET /tags
获取标签列表

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": [
    {
      "id": 1,
      "name": "重要",
      "color": "#FF5722",
      "createTime": "2024-01-01T00:00:00"
    }
  ]
}
```

---

### GET /tags/{id}
获取标签详情

**路径参数**
- `id`: 标签ID

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "id": 1,
    "name": "重要",
    "color": "#FF5722",
    "createTime": "2024-01-01T00:00:00"
  }
}
```

---

### POST /tags
创建标签

**请求体**
```json
{
  "name": "重要",
  "color": "#FF5722"
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "创建成功",
  "data": {
    "id": 1,
    "name": "重要",
    "color": "#FF5722",
    "createTime": "2024-01-01T00:00:00"
  }
}
```

---

### PUT /tags/{id}
更新标签

**路径参数**
- `id`: 标签ID

**请求体**
```json
{
  "name": "更新后的标签名",
  "color": "#2196F3"
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "更新成功",
  "data": {
    "id": 1,
    "name": "更新后的标签名",
    "color": "#2196F3",
    "updateTime": "2024-01-01T00:00:00"
  }
}
```

---

### DELETE /tags/{id}
删除标签

**路径参数**
- `id`: 标签ID

**响应示例**
```json
{
  "code": 200,
  "message": "删除成功",
  "data": null
}
```

---

## 交易记录 (Transactions)

### GET /transactions
获取交易记录列表

**查询参数**
- `page`: 页码（默认：1）
- `size`: 每页数量（默认：10）
- `type`: 交易类型（1=支出, 2=收入, 3=转账）
- `categoryId`: 分类ID
- `accountId`: 账户ID
- `startDate`: 开始日期（格式：yyyy-MM-dd）
- `endDate`: 结束日期（格式：yyyy-MM-dd）
- `keyword`: 关键词（描述）

**请求示例**
```
GET /transactions?page=1&size=10&type=1&startDate=2024-01-01&endDate=2024-01-31
```

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "records": [
      {
        "id": 1,
        "accountId": 1,
        "accountName": "现金",
        "transferAccountId": null,
        "transferAccountName": null,
        "categoryId": 1,
        "categoryName": "餐饮",
        "type": 1,
        "typeName": "支出",
        "amount": 5000,
        "description": "午餐",
        "transactionDate": "2024-01-15",
        "tagIds": [1],
        "tags": [
          {
            "id": 1,
            "name": "重要",
            "color": "#FF5722"
          }
        ],
        "auditStatus": 1,
        "auditStatusName": "已通过",
        "auditRemark": null,
        "createTime": "2024-01-15T12:00:00"
      }
    ],
    "total": 1,
    "page": 1,
    "size": 10
  }
}
```

**交易类型说明**
- `1`: 支出
- `2`: 收入
- `3`: 转账

**审核状态说明**
- `0`: 待审核
- `1`: 已通过
- `2`: 已驳回

---

### GET /transactions/all
获取所有交易记录（管理员）

**查询参数**
- 包含 `GET /transactions` 的所有参数
- `userId`: 用户ID
- `auditStatus`: 审核状态（0=待审核, 1=已通过, 2=已驳回）

**响应格式**: 同 `GET /transactions`

---

### GET /transactions/{id}
获取交易记录详情

**路径参数**
- `id`: 交易记录ID

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "id": 1,
    "accountId": 1,
    "accountName": "现金",
    "transferAccountId": null,
    "transferAccountName": null,
    "categoryId": 1,
    "categoryName": "餐饮",
    "type": 1,
    "typeName": "支出",
    "amount": 5000,
    "description": "午餐",
    "transactionDate": "2024-01-15",
    "tagIds": [1],
    "tags": [
      {
        "id": 1,
        "name": "重要",
        "color": "#FF5722"
      }
    ],
    "auditStatus": 1,
    "auditStatusName": "已通过",
    "auditRemark": null,
    "createTime": "2024-01-15T12:00:00",
    "updateTime": "2024-01-15T12:00:00"
  }
}
```

---

### POST /transactions
创建交易记录

**请求体**
```json
{
  "accountId": 1,
  "transferAccountId": null,
  "categoryId": 1,
  "type": 1,
  "amount": 5000,
  "description": "午餐",
  "transactionDate": "2024-01-15",
  "tagIds": [1]
}
```

**字段说明**
- `accountId`: 账户ID（必填）
- `transferAccountId`: 转账目标账户ID（仅 type=3 时必填）
- `categoryId`: 分类ID（type=3 时可为空）
- `type`: 交易类型，1=支出, 2=收入, 3=转账（必填）
- `amount`: 金额（分）（必填）
- `description`: 描述（可选）
- `transactionDate`: 交易日期，格式：yyyy-MM-dd（必填）
- `tagIds`: 标签ID数组（可选）

**转账说明**
- 当 `type=3` 时，需要同时提供 `accountId` 和 `transferAccountId`
- 转账金额从 `accountId` 账户扣除，转入 `transferAccountId` 账户

**响应示例**
```json
{
  "code": 200,
  "message": "创建成功",
  "data": {
    "id": 1,
    "accountId": 1,
    "categoryId": 1,
    "type": 1,
    "amount": 5000,
    "description": "午餐",
    "transactionDate": "2024-01-15",
    "tagIds": [1],
    "createTime": "2024-01-15T12:00:00"
  }
}
```

---

### PUT /transactions/{id}
更新交易记录

**路径参数**
- `id`: 交易记录ID

**请求体**
```json
{
  "accountId": 1,
  "categoryId": 2,
  "type": 1,
  "amount": 6000,
  "description": "更新后的描述",
  "transactionDate": "2024-01-16",
  "tagIds": [1, 2]
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "更新成功",
  "data": {
    "id": 1,
    "accountId": 1,
    "categoryId": 2,
    "type": 1,
    "amount": 6000,
    "description": "更新后的描述",
    "transactionDate": "2024-01-16",
    "tagIds": [1, 2],
    "updateTime": "2024-01-16T12:00:00"
  }
}
```

---

### DELETE /transactions/{id}
删除交易记录

**路径参数**
- `id`: 交易记录ID

**响应示例**
```json
{
  "code": 200,
  "message": "删除成功",
  "data": null
}
```

---

### PUT /transactions/{id}/audit
审核交易记录（管理员）

**路径参数**
- `id`: 交易记录ID

**请求体**
```json
{
  "auditStatus": 1,
  "auditRemark": "审核通过"
}
```

**字段说明**
- `auditStatus`: 审核状态，1=通过, 2=驳回（必填）
- `auditRemark`: 审核备注（可选）

**响应示例**
```json
{
  "code": 200,
  "message": "审核成功",
  "data": {
    "id": 1,
    "auditStatus": 1,
    "auditStatusName": "已通过",
    "auditRemark": "审核通过",
    "auditTime": "2024-01-15T13:00:00"
  }
}
```

---

## 预算 (Budgets)

### GET /budgets
获取预算列表

**查询参数**
- `year`: 年份（默认：当前年份）
- `month`: 月份（1-12，默认：当前月份）

**请求示例**
```
GET /budgets?year=2024&month=1
```

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": [
    {
      "id": 1,
      "categoryId": 1,
      "categoryName": "餐饮",
      "amount": 100000,
      "usedAmount": 50000,
      "period": 1,
      "periodName": "月度",
      "year": 2024,
      "month": 1,
      "alertThreshold": 80,
      "createTime": "2024-01-01T00:00:00"
    }
  ]
}
```

**周期说明**
- `1`: 月度
- `2`: 年度

---

### GET /budgets/{id}
获取预算详情

**路径参数**
- `id`: 预算ID

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "id": 1,
    "categoryId": 1,
    "categoryName": "餐饮",
    "amount": 100000,
    "usedAmount": 50000,
    "period": 1,
    "periodName": "月度",
    "year": 2024,
    "month": 1,
    "alertThreshold": 80,
    "createTime": "2024-01-01T00:00:00",
    "updateTime": "2024-01-01T00:00:00"
  }
}
```

---

### POST /budgets
创建预算

**请求体**
```json
{
  "categoryId": 1,
  "amount": 100000,
  "period": 1,
  "year": 2024,
  "month": 1,
  "alertThreshold": 80
}
```

**字段说明**
- `categoryId`: 分类ID（必填）
- `amount`: 预算金额（分）（必填）
- `period`: 周期，1=月度, 2=年度（必填）
- `year`: 年份（必填）
- `month`: 月份（1-12，period=1 时必填）
- `alertThreshold`: 预警阈值（百分比，0-100，可选）

**响应示例**
```json
{
  "code": 200,
  "message": "创建成功",
  "data": {
    "id": 1,
    "categoryId": 1,
    "amount": 100000,
    "period": 1,
    "year": 2024,
    "month": 1,
    "alertThreshold": 80,
    "createTime": "2024-01-01T00:00:00"
  }
}
```

---

### PUT /budgets/{id}
更新预算

**路径参数**
- `id`: 预算ID

**请求体**
```json
{
  "amount": 120000,
  "alertThreshold": 90
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "更新成功",
  "data": {
    "id": 1,
    "categoryId": 1,
    "amount": 120000,
    "usedAmount": 50000,
    "period": 1,
    "year": 2024,
    "month": 1,
    "alertThreshold": 90,
    "updateTime": "2024-01-01T00:00:00"
  }
}
```

---

### DELETE /budgets/{id}
删除预算

**路径参数**
- `id`: 预算ID

**响应示例**
```json
{
  "code": 200,
  "message": "删除成功",
  "data": null
}
```

---

## 储蓄目标 (Savings Goals)

### GET /savings-goals
获取储蓄目标列表

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": [
    {
      "id": 1,
      "name": "买车",
      "targetAmount": 20000000,
      "currentAmount": 5000000,
      "deadline": "2024-12-31",
      "remark": "目标车型：XX",
      "progress": 25.0,
      "createTime": "2024-01-01T00:00:00"
    }
  ]
}
```

---

### GET /savings-goals/{id}
获取储蓄目标详情

**路径参数**
- `id`: 储蓄目标ID

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "id": 1,
    "name": "买车",
    "targetAmount": 20000000,
    "currentAmount": 5000000,
    "deadline": "2024-12-31",
    "remark": "目标车型：XX",
    "progress": 25.0,
    "createTime": "2024-01-01T00:00:00",
    "updateTime": "2024-01-01T00:00:00"
  }
}
```

---

### POST /savings-goals
创建储蓄目标

**请求体**
```json
{
  "name": "买车",
  "targetAmount": 20000000,
  "deadline": "2024-12-31",
  "remark": "目标车型：XX"
}
```

**字段说明**
- `name`: 目标名称（必填）
- `targetAmount`: 目标金额（分）（必填）
- `deadline`: 截止日期，格式：yyyy-MM-dd（可选）
- `remark`: 备注（可选）

**响应示例**
```json
{
  "code": 200,
  "message": "创建成功",
  "data": {
    "id": 1,
    "name": "买车",
    "targetAmount": 20000000,
    "currentAmount": 0,
    "deadline": "2024-12-31",
    "remark": "目标车型：XX",
    "progress": 0.0,
    "createTime": "2024-01-01T00:00:00"
  }
}
```

---

### PUT /savings-goals/{id}
更新储蓄目标

**路径参数**
- `id`: 储蓄目标ID

**请求体**
```json
{
  "name": "更新后的目标名",
  "targetAmount": 25000000,
  "deadline": "2025-12-31",
  "remark": "更新后的备注"
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "更新成功",
  "data": {
    "id": 1,
    "name": "更新后的目标名",
    "targetAmount": 25000000,
    "currentAmount": 5000000,
    "deadline": "2025-12-31",
    "remark": "更新后的备注",
    "progress": 20.0,
    "updateTime": "2024-01-01T00:00:00"
  }
}
```

---

### DELETE /savings-goals/{id}
删除储蓄目标

**路径参数**
- `id`: 储蓄目标ID

**响应示例**
```json
{
  "code": 200,
  "message": "删除成功",
  "data": null
}
```

---

### POST /savings-goals/{id}/deposit
向储蓄目标存入金额

**路径参数**
- `id`: 储蓄目标ID

**请求体**
```json
{
  "amount": 1000000
}
```

**字段说明**
- `amount`: 存入金额（分）（必填）

**响应示例**
```json
{
  "code": 200,
  "message": "存入成功",
  "data": {
    "id": 1,
    "name": "买车",
    "targetAmount": 20000000,
    "currentAmount": 6000000,
    "progress": 30.0,
    "updateTime": "2024-01-15T12:00:00"
  }
}
```

---

## 日程 (Schedules)

### GET /schedules
获取日程列表

**查询参数**
- `page`: 页码（默认：1）
- `size`: 每页数量（默认：10）
- `status`: 状态（0=未完成, 1=已完成）

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "records": [
      {
        "id": 1,
        "title": "还款提醒",
        "content": "信用卡还款",
        "remindDate": "2024-01-20",
        "remindTime": "09:00",
        "repeatType": 0,
        "repeatTypeName": "不重复",
        "status": 0,
        "statusName": "未完成",
        "createTime": "2024-01-01T00:00:00"
      }
    ],
    "total": 1,
    "page": 1,
    "size": 10
  }
}
```

**重复类型说明**
- `0`: 不重复
- `1`: 每天
- `2`: 每周
- `3`: 每月
- `4`: 每年

---

### GET /schedules/upcoming
获取即将到来的日程

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": [
    {
      "id": 1,
      "title": "还款提醒",
      "content": "信用卡还款",
      "remindDate": "2024-01-20",
      "remindTime": "09:00",
      "repeatType": 0,
      "status": 0
    }
  ]
}
```

---

### GET /schedules/{id}
获取日程详情

**路径参数**
- `id`: 日程ID

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "id": 1,
    "title": "还款提醒",
    "content": "信用卡还款",
    "remindDate": "2024-01-20",
    "remindTime": "09:00",
    "repeatType": 0,
    "repeatTypeName": "不重复",
    "status": 0,
    "statusName": "未完成",
    "createTime": "2024-01-01T00:00:00",
    "updateTime": "2024-01-01T00:00:00"
  }
}
```

---

### POST /schedules
创建日程

**请求体**
```json
{
  "title": "还款提醒",
  "content": "信用卡还款",
  "remindDate": "2024-01-20",
  "remindTime": "09:00",
  "repeatType": 0
}
```

**字段说明**
- `title`: 标题（必填）
- `content`: 内容（可选）
- `remindDate`: 提醒日期，格式：yyyy-MM-dd（必填）
- `remindTime`: 提醒时间，格式：HH:mm（可选）
- `repeatType`: 重复类型，0-4（必填）

**响应示例**
```json
{
  "code": 200,
  "message": "创建成功",
  "data": {
    "id": 1,
    "title": "还款提醒",
    "content": "信用卡还款",
    "remindDate": "2024-01-20",
    "remindTime": "09:00",
    "repeatType": 0,
    "status": 0,
    "createTime": "2024-01-01T00:00:00"
  }
}
```

---

### PUT /schedules/{id}
更新日程

**路径参数**
- `id`: 日程ID

**请求体**
```json
{
  "title": "更新后的标题",
  "content": "更新后的内容",
  "remindDate": "2024-01-21",
  "remindTime": "10:00",
  "repeatType": 1
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "更新成功",
  "data": {
    "id": 1,
    "title": "更新后的标题",
    "content": "更新后的内容",
    "remindDate": "2024-01-21",
    "remindTime": "10:00",
    "repeatType": 1,
    "updateTime": "2024-01-01T00:00:00"
  }
}
```

---

### PUT /schedules/{id}/complete
标记日程为已完成

**路径参数**
- `id`: 日程ID

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "id": 1,
    "status": 1,
    "statusName": "已完成",
    "updateTime": "2024-01-15T12:00:00"
  }
}
```

---

### DELETE /schedules/{id}
删除日程

**路径参数**
- `id`: 日程ID

**响应示例**
```json
{
  "code": 200,
  "message": "删除成功",
  "data": null
}
```

---

## 通知 (Notifications)

### GET /notifications
获取通知列表

**查询参数**
- `page`: 页码（默认：1）
- `size`: 每页数量（默认：10）
- `type`: 通知类型
- `isRead`: 是否已读（true/false）

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "records": [
      {
        "id": 1,
        "type": "BUDGET_ALERT",
        "typeName": "预算预警",
        "title": "预算预警",
        "content": "餐饮分类预算使用率已达80%",
        "isRead": false,
        "createTime": "2024-01-15T12:00:00"
      }
    ],
    "total": 1,
    "page": 1,
    "size": 10
  }
}
```

---

### GET /notifications/unread-count
获取未读通知数量

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "unreadCount": 5
  }
}
```

---

### PUT /notifications/{id}/read
标记通知为已读

**路径参数**
- `id`: 通知ID

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "id": 1,
    "isRead": true,
    "readTime": "2024-01-15T13:00:00"
  }
}
```

---

### PUT /notifications/read-all
标记所有通知为已读

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "readCount": 5
  }
}
```

---

### DELETE /notifications/{id}
删除通知

**路径参数**
- `id`: 通知ID

**响应示例**
```json
{
  "code": 200,
  "message": "删除成功",
  "data": null
}
```

---

## 系统配置 (System Config)

### GET /system-configs
获取系统配置列表（管理员）

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": [
    {
      "id": 1,
      "configKey": "system.name",
      "configValue": "家庭智能财务管理系统",
      "description": "系统名称",
      "createTime": "2024-01-01T00:00:00"
    }
  ]
}
```

---

### GET /system-configs/key/{key}
根据配置键获取配置值（管理员）

**路径参数**
- `key`: 配置键

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "id": 1,
    "configKey": "system.name",
    "configValue": "家庭智能财务管理系统",
    "description": "系统名称"
  }
}
```

---

### POST /system-configs
创建系统配置（管理员）

**请求体**
```json
{
  "configKey": "system.name",
  "configValue": "家庭智能财务管理系统",
  "description": "系统名称"
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "创建成功",
  "data": {
    "id": 1,
    "configKey": "system.name",
    "configValue": "家庭智能财务管理系统",
    "description": "系统名称",
    "createTime": "2024-01-01T00:00:00"
  }
}
```

---

### PUT /system-configs/{id}
更新系统配置（管理员）

**路径参数**
- `id`: 配置ID

**请求体**
```json
{
  "configValue": "更新后的系统名称",
  "description": "更新后的描述"
}
```

**响应示例**
```json
{
  "code": 200,
  "message": "更新成功",
  "data": {
    "id": 1,
    "configKey": "system.name",
    "configValue": "更新后的系统名称",
    "description": "更新后的描述",
    "updateTime": "2024-01-01T00:00:00"
  }
}
```

---

### DELETE /system-configs/{id}
删除系统配置（管理员）

**路径参数**
- `id`: 配置ID

**响应示例**
```json
{
  "code": 200,
  "message": "删除成功",
  "data": null
}
```

---

## 审计日志 (Audit Logs)

### GET /audit-logs
获取审计日志列表（管理员）

**查询参数**
- `page`: 页码（默认：1）
- `size`: 每页数量（默认：10）
- `operation`: 操作类型
- `targetType`: 目标类型
- `userId`: 用户ID
- `startDate`: 开始日期（格式：yyyy-MM-dd）
- `endDate`: 结束日期（格式：yyyy-MM-dd）

**请求示例**
```
GET /audit-logs?page=1&size=10&operation=CREATE&startDate=2024-01-01&endDate=2024-01-31
```

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "records": [
      {
        "id": 1,
        "userId": 1,
        "username": "admin",
        "operation": "CREATE",
        "operationName": "创建",
        "targetType": "TRANSACTION",
        "targetTypeName": "交易记录",
        "targetId": 1,
        "description": "创建交易记录",
        "ipAddress": "127.0.0.1",
        "createTime": "2024-01-15T12:00:00"
      }
    ],
    "total": 1,
    "page": 1,
    "size": 10
  }
}
```

---

## 统计 (Statistics)

### GET /statistics/overview
获取概览统计

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "totalIncome": 500000,
    "totalExpense": 300000,
    "balance": 200000,
    "accountCount": 5,
    "transactionCount": 100,
    "budgetCount": 10,
    "savingsGoalCount": 3
  }
}
```

---

### GET /statistics/expense-by-category
按分类统计支出

**查询参数**
- `startDate`: 开始日期（格式：yyyy-MM-dd）
- `endDate`: 结束日期（格式：yyyy-MM-dd）

**请求示例**
```
GET /statistics/expense-by-category?startDate=2024-01-01&endDate=2024-01-31
```

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": [
    {
      "categoryId": 1,
      "categoryName": "餐饮",
      "amount": 50000,
      "percentage": 50.0
    },
    {
      "categoryId": 2,
      "categoryName": "交通",
      "amount": 30000,
      "percentage": 30.0
    }
  ]
}
```

---

### GET /statistics/trend
获取趋势统计

**查询参数**
- `startDate`: 开始日期（格式：yyyy-MM-dd）
- `endDate`: 结束日期（格式：yyyy-MM-dd）

**请求示例**
```
GET /statistics/trend?startDate=2024-01-01&endDate=2024-01-31
```

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": [
    {
      "date": "2024-01-01",
      "income": 10000,
      "expense": 5000
    },
    {
      "date": "2024-01-02",
      "income": 15000,
      "expense": 8000
    }
  ]
}
```

---

### GET /statistics/admin-overview
获取管理员概览统计（管理员）

**响应示例**
```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "totalUsers": 100,
    "activeUsers": 80,
    "totalTransactions": 1000,
    "pendingAuditCount": 10,
    "totalFamilies": 50
  }
}
```

---

## 错误码说明

### 常见错误码

| 错误码 | 说明 |
|--------|------|
| 200 | 操作成功 |
| 400 | 请求参数错误 |
| 401 | 未授权，需要登录 |
| 403 | 无权限访问 |
| 404 | 资源不存在 |
| 500 | 服务器内部错误 |

### 错误响应示例

```json
{
  "code": 400,
  "message": "用户名不能为空",
  "data": null
}
```

```json
{
  "code": 401,
  "message": "未登录或登录已过期",
  "data": null
}
```

```json
{
  "code": 403,
  "message": "无权限访问",
  "data": null
}
```

```json
{
  "code": 404,
  "message": "资源不存在",
  "data": null
}
```

---

## 附录

### 日期时间格式
- 日期格式：`yyyy-MM-dd`（例如：2024-01-15）
- 时间格式：`HH:mm`（例如：09:00）
- 日期时间格式：`yyyy-MM-ddTHH:mm:ss`（例如：2024-01-15T12:00:00）

### 金额转换示例
- 前端显示：`amount / 100`（分转元）
- 后端存储：`amount * 100`（元转分）

### 认证示例（cURL）
```bash
# 登录获取 token
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"123456"}'

# 使用 token 访问受保护接口
curl -X GET http://localhost:8080/api/users/current \
  -H "Authorization: Bearer {token}"
```

### 认证示例（JavaScript）
```javascript
// 登录
const loginResponse = await fetch('http://localhost:8080/api/auth/login', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    username: 'admin',
    password: '123456'
  })
});

const loginData = await loginResponse.json();
const token = loginData.data.token;

// 使用 token 访问受保护接口
const userResponse = await fetch('http://localhost:8080/api/users/current', {
  headers: {
    'Authorization': `Bearer ${token}`
  }
});

const userData = await userResponse.json();
```

---

**文档版本**: 1.0  
**最后更新**: 2024-01-15
