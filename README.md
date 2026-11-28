# Foxcore Retail 展会零售与销售追踪系统 (v3.1)

基于 FastAPI 与 Microsoft SQL Server 的展会快闪零售管理系统，包含管理人员后台与客户选购商城两个入口。

## 在线体验入口

- **网站门户（推荐电脑端打开）**：[http://8.163.118.230:8000/portal](http://8.163.118.230:8000/portal)
- **手机端客户商城扫码体验**（模拟现场观众扫码登录 `/customer/login`）：

<img src="docs/qr_customer.png" width="220" alt="手机端客户商城扫码登录二维码" />

> 电脑端可通过上方门户链接进入管理人员后台或客户商城；手机端扫码可直接进入客户商城登录页体验选品与自提下单。

| 入口 | 地址 | 说明 |
| :--- | :--- | :--- |
| 双端门户 | http://8.163.118.230:8000/portal | 管理端 / 客户端选择页 |
| 管理端登录 | http://8.163.118.230:8000/admin/login | 运营排班、POS 开单、结算与分析 |
| 客户商城 | http://8.163.118.230:8000/customer/login | 展会浏览、商品选购与自提下单 |
| 接口文档 | http://8.163.118.230:8000/docs | FastAPI Swagger UI |

### 演示账号

**管理人员（`dbo.sys_user`）**

| 角色 | 账号 | 密码 | 说明 |
| :--- | :--- | :--- | :--- |
| 系统管理员 / 运营主管 | `admin` | `admin123` | Mitchell Fox，拥有全模块管理及展后审计锁定权限 |
| 商务投资主管 | `liam` | `liam123` | Liam Corrigan，负责场馆展会维护与多维交叉分析 |
| 展位销售代表 | `staff` | `staff123` | Emily Chen，负责现场 POS 开单与个人提成流水查看 |

**客户（`dbo.customer`）**

| 账号 | 密码 | 姓名 | 联系电话 |
| :--- | :--- | :--- | :--- |
| `alice` | `alice123` | Alice Johnson | 416-555-8888 |
| `bob` | `bob123` | Bob Smith | 905-555-9999 |
| `customer1` | `123456` | David Wang | 647-555-6666 |

> 客户商城也支持通过 `/customer/register` 自助注册新账号。

---

## 功能概述

### 管理端（`/admin/login`）
- **基础主数据（UC01~UC05）**：场馆、展会、展位、商品、销售顾问及注册客户档案维护。
- **展位排班（UC06）**：为展会展位指派销售顾问与工作时段，自动检查展期范围及时间冲突。
- **现场开单 POS（UC07）**：选择商品与数量并录入成交单价，低于商品最低售价时实时阻止提交。
- **班次流水与提成（UC09）**：销售顾问查看本人各班次的成交明细、总销售额及预估提成。
- **展后结算与审计锁定（UC08）**：汇总单场展会的总营业额、采购成本、毛利及各顾问佣金；确认结算后将班次锁定为 `Audited`、展会置为 `Reconciled`，历史记录不可再修改。
- **展会场景交叉分析（UC10）**：按 7 类展会场景与商品维度统计销量、销售额、均价与毛利表现。

### 客户端（`/customer/login`）
- **展会导览**：查看各巡回展会日程、场馆信息及展位分布。
- **商品选购与下单**：浏览在售商品与参考价，加入购物车并选择现场展位下单，生成 `FOX-...` 自提核销码。
- **订单与个人中心**：查看个人历史订单、成交单价与提货码，维护联系方式与常用地址。

---

## 核心业务规则

系统在应用服务层与 SQL Server 数据库层（约束与触发器）同时执行业务校验：

- **BR-01 最低限价保护**：实际成交单价必须满足 `actual_selling_price >= min_selling_price`，前端提供 `/api/sales/validate-price` 实时校验，数据库触发器 `trg_sale_price_guard` 负责兜底拦截并回滚事务。
- **BR-02 排班时间互斥**：同一销售顾问在同一天不可被安排时间重叠的两个班次，由服务层与触发器 `trg_shift_overlap_guard` 双重拦截。
- **BR-06 采购价格梯度**：创建或修改商品时校验 `wholesale_cost < min_selling_price`。
- **BR-07 展期窗口限制**：排班日期必须位于所属展会的 `[start_date, end_date]` 区间内（触发器 `trg_shift_date_guard`）。

---

## 项目结构

```text
.
├── app/
│   ├── main.py              # FastAPI 应用入口与中间件配置
│   ├── models.py            # 请求/响应数据模型
│   ├── routers/             # 页面路由与 REST API 路由
│   ├── services/            # 业务逻辑与数据库访问封装
│   ├── static/              # 样式、脚本与静态图片
│   └── templates/           # Jinja2 前端页面模板（管理端与客户端）
├── docs/
│   └── qr_customer.png      # 手机端客户商城扫码登录二维码
├── sql/
│   └── foxcore_full.sql     # SQL Server 建表、视图、触发器及初始数据脚本
├── tests/
│   └── test_system.py       # 系统集成测试脚本
├── config.py                # 配置加载模块
├── db.py                    # pymssql 数据库连接与异常处理
├── run.py                   # 本地启动脚本
├── requirements.txt         # Python 依赖清单
├── Dockerfile               # Docker 构建文件
├── docker-compose.yml       # Docker Compose 编排文件
└── .env.example             # 环境变量配置模板
```

---

## 本地运行与部署

### 1. 初始化数据库

在 Microsoft SQL Server 中创建数据库 `FoxcoreDB` 及对应登录账号，然后执行 [sql/foxcore_full.sql](sql/foxcore_full.sql) 创建 9 张数据表、4 个统计视图（`v_event_summary`、`v_commission`、`v_shift_sales`、`v_category_performance`）、3 个触发器及示例数据。

### 2. 配置环境变量

```bash
cp .env.example .env
```

编辑 `.env`，填写实际的 SQL Server 连接信息（`DB_SERVER`、`DB_PORT`、`DB_NAME`、`DB_USER`、`DB_PASSWORD` 等）。

### 3. 启动应用

方式一：本地 Python 运行（需要 Python 3.10+）

```bash
pip install -r requirements.txt
python run.py
```

方式二：Docker Compose 运行

```bash
docker compose up -d --build
```

服务启动后访问 `http://localhost:8000/portal`。

---

## 集成测试

确保 `.env` 中的数据库连接可用后，运行：

```bash
python tests/test_system.py
```

测试覆盖数据库连接、主数据读取、BR-01 / BR-02 / BR-06 规则校验、UC08 / UC09 / UC10 计算逻辑以及双端身份认证与下单流程。

---

## 技术栈

- **后端**：Python 3.10+、FastAPI、Uvicorn、Jinja2
- **数据库**：Microsoft SQL Server、`pymssql`
