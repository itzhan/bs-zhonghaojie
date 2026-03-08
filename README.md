# 家庭智能财务管理系统

基于 Spring Boot + Vue 3 的家庭智能财务管理系统，实现家庭成员的财务记录、预算管理、统计分析等功能。

## 项目结构

```
钟浩杰/
├── family-finance-backend/     # 后端项目（Spring Boot + MyBatis-Plus）
├── family-finance-admin/       # 后台管理端（soybean-admin + NaiveUI）
├── family-finance-portal/      # 用户端（Vue 3 + Arco Design，温暖亲和风）
├── sql/                        # 数据库脚本
│   ├── init.sql               # 建表脚本（DDL）
│   └── data.sql               # 测试数据（DML）
├── docs/                       # 项目文档
│   ├── database-design.md     # 数据库设计文档
│   └── api-document.md        # API 接口文档
├── start.sh                   # Mac/Linux 一键启动
├── start.bat                  # Windows 一键启动
├── stop.sh                    # Mac/Linux 一键停止
└── stop.bat                   # Windows 一键停止
```

## 技术栈

### 后端
- Spring Boot 2.7.18
- MyBatis-Plus 3.5.5
- Spring Security + JWT
- MySQL 8.0
- Knife4j (Swagger API 文档)

### 后台管理端
- Vue 3 + TypeScript
- soybean-admin 框架
- NaiveUI 组件库
- UnoCSS
- Pinia 状态管理

### 用户端
- Vue 3 + TypeScript
- Arco Design 组件库
- ECharts 图表
- Pinia 状态管理
- 温暖亲和风设计（暖橙/米白/浅蓝绿色调）

## 快速开始

### 一键启动（推荐）

```bash
# Mac/Linux
chmod +x start.sh stop.sh
./start.sh

# Windows
start.bat
```

脚本会自动检查环境、初始化数据库、安装依赖并启动所有服务。

### 手动启动

#### 1. 环境要求

- JDK 11+
- Maven 3.6+
- MySQL 8.0+
- Node.js 16+
- pnpm 8+

#### 2. 数据库初始化

```bash
mysql -u root -p --default-character-set=utf8mb4 < sql/init.sql
mysql -u root -p --default-character-set=utf8mb4 < sql/data.sql
```

#### 3. 后端启动

```bash
cd family-finance-backend
# 修改 src/main/resources/application.yml 中的数据库配置
mvn spring-boot:run
```

- API 地址：http://localhost:8080/api
- 接口文档：http://localhost:8080/api/doc.html

#### 4. 后台管理端启动

```bash
cd family-finance-admin
pnpm install
pnpm dev
```

访问：http://localhost:8848

#### 5. 用户端启动

```bash
cd family-finance-portal
pnpm install
pnpm dev
```

访问：http://localhost:5173

## 默认账号

| 用户名 | 密码 | 角色 | 说明 |
|--------|------|------|------|
| admin | 123456 | 管理员 | 系统管理员，可登录管理端 |
| zhj | 123456 | 普通用户 | 钟浩杰（家长） |
| wangfang | 123456 | 普通用户 | 王芳（配偶） |
| zhxm | 123456 | 普通用户 | 钟小明（子女） |
| liming | 123456 | 普通用户 | 李明（另一家庭） |

## 功能模块

### 用户端
- ✅ 登录注册
- ✅ 首页概览（收支统计、预算进度、日程提醒）
- ✅ 日常记账（收入/支出/转账）
- ✅ 账户管理（银行卡、支付宝、微信等）
- ✅ 分类管理（二级分类）
- ✅ 标签管理
- ✅ 预算设置与超支提醒
- ✅ 储蓄目标管理
- ✅ 统计报表（收支趋势、分类占比）
- ✅ 日程提醒
- ✅ 消息通知
- ✅ 个人中心

### 管理员端
- ✅ 用户管理
- ✅ 家庭管理
- ✅ 账单审核（通过/驳回）
- ✅ 分类管理
- ✅ 预算管理
- ✅ 通知管理
- ✅ 系统配置
- ✅ 操作审计日志
- ✅ 数据统计

## API 规范

- 统一响应格式：`{ code: 200, message: "操作成功", data: T }`
- 分页响应格式：`{ records: [], total, page, size }`
- 金额以分为单位存储（1元 = 100分）
- 软删除：deleted 字段标记
- 认证方式：JWT Bearer Token

## 项目截图

（待补充）

## License

MIT
