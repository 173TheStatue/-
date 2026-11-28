SET NOCOUNT ON;
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.venue', N'U') IS NULL
CREATE TABLE dbo.[venue] (
    [venue_id] int IDENTITY(1,1) NOT NULL,
    [name] nvarchar(120) NOT NULL,
    [address] nvarchar(200) NULL,
    [description] nvarchar(400) NULL,
    CONSTRAINT [PK_venue] PRIMARY KEY ([venue_id]),
    CONSTRAINT [uq_venue_name] UNIQUE ([name])
);
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.event', N'U') IS NULL
CREATE TABLE dbo.[event] (
    [event_id] int IDENTITY(1,1) NOT NULL,
    [name] nvarchar(120) NOT NULL,
    [event_type] nvarchar(30) NOT NULL,
    [start_date] date NOT NULL,
    [end_date] date NOT NULL,
    [description] nvarchar(400) NULL,
    [venue_id] int NOT NULL,
    [status] nvarchar(20) NOT NULL DEFAULT (N'Planned'),
    CONSTRAINT [PK_event] PRIMARY KEY ([event_id]),
    CONSTRAINT [uq_event_name] UNIQUE ([name])
);
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.booth', N'U') IS NULL
CREATE TABLE dbo.[booth] (
    [booth_id] int IDENTITY(1,1) NOT NULL,
    [location] nvarchar(60) NOT NULL,
    [event_id] int NOT NULL,
    CONSTRAINT [PK_booth] PRIMARY KEY ([booth_id]),
    CONSTRAINT [uq_booth_loc] UNIQUE ([event_id], [location])
);
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.product', N'U') IS NULL
CREATE TABLE dbo.[product] (
    [product_id] int IDENTITY(1,1) NOT NULL,
    [name] nvarchar(60) NOT NULL,
    [description] nvarchar(300) NULL,
    [wholesale_cost] decimal(10,2) NOT NULL,
    [min_selling_price] decimal(10,2) NOT NULL,
    CONSTRAINT [PK_product] PRIMARY KEY ([product_id]),
    CONSTRAINT [uq_product_name] UNIQUE ([name])
);
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.salesperson', N'U') IS NULL
CREATE TABLE dbo.[salesperson] (
    [salesperson_id] int IDENTITY(1,1) NOT NULL,
    [first_name] nvarchar(40) NOT NULL,
    [last_name] nvarchar(40) NOT NULL,
    [phone] nvarchar(30) NULL,
    [address] nvarchar(200) NULL,
    [commission_rate] decimal(5,4) NOT NULL DEFAULT ((0.1000)),
    CONSTRAINT [PK_salesperson] PRIMARY KEY ([salesperson_id])
);
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.customer', N'U') IS NULL
CREATE TABLE dbo.[customer] (
    [customer_id] int IDENTITY(1,1) NOT NULL,
    [username] nvarchar(50) NOT NULL,
    [password_hash] nvarchar(255) NOT NULL,
    [full_name] nvarchar(100) NOT NULL,
    [phone] nvarchar(30) NOT NULL,
    [email] nvarchar(100) NULL,
    [address] nvarchar(255) NULL,
    [is_active] bit NOT NULL DEFAULT ((1)),
    [created_at] datetime2(0) NOT NULL DEFAULT (sysdatetime()),
    CONSTRAINT [PK_customer] PRIMARY KEY ([customer_id]),
    CONSTRAINT [UQ__customer__F3DBC57210964A6C] UNIQUE ([username])
);
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.sys_user', N'U') IS NULL
CREATE TABLE dbo.[sys_user] (
    [user_id] int IDENTITY(1,1) NOT NULL,
    [username] nvarchar(50) NOT NULL,
    [password_hash] nvarchar(255) NOT NULL,
    [full_name] nvarchar(100) NOT NULL,
    [role] nvarchar(30) NOT NULL DEFAULT ('Admin'),
    [phone] nvarchar(30) NULL,
    [email] nvarchar(100) NULL,
    [is_active] bit NOT NULL DEFAULT ((1)),
    [created_at] datetime2(0) NOT NULL DEFAULT (sysdatetime()),
    CONSTRAINT [PK_sys_user] PRIMARY KEY ([user_id]),
    CONSTRAINT [UQ__sys_user__F3DBC5723F6847B1] UNIQUE ([username])
);
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.shift', N'U') IS NULL
CREATE TABLE dbo.[shift] (
    [shift_id] int IDENTITY(1,1) NOT NULL,
    [shift_date] date NOT NULL,
    [start_time] time(0) NOT NULL,
    [end_time] time(0) NOT NULL,
    [salesperson_id] int NOT NULL,
    [booth_id] int NOT NULL,
    [status] nvarchar(20) NOT NULL DEFAULT (N'Assigned'),
    CONSTRAINT [PK_shift] PRIMARY KEY ([shift_id])
);
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.sale', N'U') IS NULL
CREATE TABLE dbo.[sale] (
    [sale_id] int IDENTITY(1,1) NOT NULL,
    [quantity] int NOT NULL,
    [actual_selling_price] decimal(10,2) NOT NULL,
    [sale_time] datetime NOT NULL DEFAULT (sysdatetime()),
    [shift_id] int NOT NULL,
    [product_id] int NOT NULL,
    [customer_id] int NULL,
    CONSTRAINT [PK_sale] PRIMARY KEY ([sale_id])
);
GO
-- @@BATCH@@
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'fk_booth_event') ALTER TABLE dbo.[booth] WITH CHECK ADD CONSTRAINT [fk_booth_event] FOREIGN KEY ([event_id]) REFERENCES dbo.[event] ([event_id]);
GO
-- @@BATCH@@
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'fk_event_venue') ALTER TABLE dbo.[event] WITH CHECK ADD CONSTRAINT [fk_event_venue] FOREIGN KEY ([venue_id]) REFERENCES dbo.[venue] ([venue_id]);
GO
-- @@BATCH@@
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'fk_sale_customer') ALTER TABLE dbo.[sale] WITH CHECK ADD CONSTRAINT [fk_sale_customer] FOREIGN KEY ([customer_id]) REFERENCES dbo.[customer] ([customer_id]);
GO
-- @@BATCH@@
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'fk_sale_product') ALTER TABLE dbo.[sale] WITH CHECK ADD CONSTRAINT [fk_sale_product] FOREIGN KEY ([product_id]) REFERENCES dbo.[product] ([product_id]);
GO
-- @@BATCH@@
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'fk_sale_shift') ALTER TABLE dbo.[sale] WITH CHECK ADD CONSTRAINT [fk_sale_shift] FOREIGN KEY ([shift_id]) REFERENCES dbo.[shift] ([shift_id]);
GO
-- @@BATCH@@
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'fk_shift_booth') ALTER TABLE dbo.[shift] WITH CHECK ADD CONSTRAINT [fk_shift_booth] FOREIGN KEY ([booth_id]) REFERENCES dbo.[booth] ([booth_id]);
GO
-- @@BATCH@@
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'fk_shift_salesrep') ALTER TABLE dbo.[shift] WITH CHECK ADD CONSTRAINT [fk_shift_salesrep] FOREIGN KEY ([salesperson_id]) REFERENCES dbo.[salesperson] ([salesperson_id]);
GO
-- @@BATCH@@
SET IDENTITY_INSERT dbo.[venue] ON;
INSERT INTO dbo.[venue] ([venue_id], [name], [address], [description]) VALUES (1, N'Ontario Place Waterfront Park', N'955 Lake Shore Blvd W, Toronto, ON', N'临湖露天场地，草坪与硬化地面混合。观众停车请走 Remembrance Dr 停车场，展商货车由 B 门进入。');
INSERT INTO dbo.[venue] ([venue_id], [name], [address], [description]) VALUES (2, N'Exhibition Place', N'100 Princes'' Blvd, Toronto, ON', N'大型综合会展中心，含室内展厅与室外广场。设有展商专用装卸区与 E 区停车楼。');
INSERT INTO dbo.[venue] ([venue_id], [name], [address], [description]) VALUES (3, N'Spencer Smith Park', N'1400 Lakeshore Rd, Burlington, ON', N'湖畔带状公园，人流沿湖步道分布。路边计时停车，展期禁停需持通行证。');
INSERT INTO dbo.[venue] ([venue_id], [name], [address], [description]) VALUES (4, N'Markham Fairgrounds', N'10801 McCowan Rd, Markham, ON', N'城郊大草坪，场地开阔松软，雨季需注意防陷。自有免费大型停车场。');
INSERT INTO dbo.[venue] ([venue_id], [name], [address], [description]) VALUES (5, N'Riverside Park', N'1 Cameron St, Ottawa, ON', N'河畔公园，树荫较多，日间客流集中。停车位有限，建议使用主办方接驳车。');
SET IDENTITY_INSERT dbo.[venue] OFF;
GO
-- @@BATCH@@
SET IDENTITY_INSERT dbo.[event] ON;
INSERT INTO dbo.[event] ([event_id], [name], [event_type], [start_date], [end_date], [description], [venue_id], [status]) VALUES (1, N'Toronto Waterfront Festival 2026', N'Waterfront Festival', '2026-07-03', '2026-07-05', N'多伦多水岸节，连续三日，日均客流约 4 万人次，主推冷感类与泡泡类快消品。', 1, N'Archived');
INSERT INTO dbo.[event] ([event_id], [name], [event_type], [start_date], [end_date], [description], [venue_id], [status]) VALUES (2, N'Burlington Rib Fest 2026', N'Rib Fest', '2026-08-14', '2026-08-16', N'伯灵顿烤肉美食节，家庭客群为主，多件打包购买比例高，议价诉求强烈。', 3, N'Archived');
INSERT INTO dbo.[event] ([event_id], [name], [event_type], [start_date], [end_date], [description], [venue_id], [status]) VALUES (3, N'Ontario Spring Trade Show 2026', N'Trade Show', '2026-06-10', '2026-06-12', N'安省春季贸易展，室内场馆，客单价高，适合高毛利电子类商品。', 2, N'Reconciled');
INSERT INTO dbo.[event] ([event_id], [name], [event_type], [start_date], [end_date], [description], [venue_id], [status]) VALUES (4, N'Toronto Summer Music Festival 2026', N'Music Festival', '2026-07-24', '2026-07-26', N'多伦多夏季音乐节，夜间客流集中，发光类商品走量明显。', 1, N'Reconciled');
INSERT INTO dbo.[event] ([event_id], [name], [event_type], [start_date], [end_date], [description], [venue_id], [status]) VALUES (5, N'Craft Beer Festival 2026', N'Beer Festival', '2026-09-04', '2026-09-06', N'精酿啤酒节，年轻客群，冲动型单件购买居多。', 2, N'Reconciled');
INSERT INTO dbo.[event] ([event_id], [name], [event_type], [start_date], [end_date], [description], [venue_id], [status]) VALUES (6, N'GTA City Sports Meet 2026', N'Sporting Event', '2026-06-20', '2026-06-21', N'大多伦多城市运动会，两日赛程，防晒与降温类商品需求突出。', 4, N'Archived');
INSERT INTO dbo.[event] ([event_id], [name], [event_type], [start_date], [end_date], [description], [venue_id], [status]) VALUES (7, N'Downtown Street Festival 2026', N'Street Festival', '2026-08-28', '2026-08-30', N'市中心街头文化节，已闭幕，正等待合伙人发起展后对账。', 2, N'Closed');
INSERT INTO dbo.[event] ([event_id], [name], [event_type], [start_date], [end_date], [description], [venue_id], [status]) VALUES (8, N'Ottawa River Rib Fest 2026', N'Rib Fest', '2026-07-10', '2026-07-12', N'渥太华河畔烤肉节，跨城第二场，用于与伯灵顿场次做同比对照。', 5, N'Reconciled');
INSERT INTO dbo.[event] ([event_id], [name], [event_type], [start_date], [end_date], [description], [venue_id], [status]) VALUES (9, N'Lakeside Music Nights 2026', N'Music Festival', '2026-08-07', '2026-08-09', N'湖畔音乐之夜，已完成销售录入，正在进行佣金核算。', 5, N'Reconciling');
INSERT INTO dbo.[event] ([event_id], [name], [event_type], [start_date], [end_date], [description], [venue_id], [status]) VALUES (10, N'Toronto Home & Garden Trade Show 2027', N'Trade Show', '2027-03-12', '2027-03-14', N'2027 年春季家居园艺贸易展，已完成展位划分与销售排班，尚未开幕。', 2, N'Scheduled');
SET IDENTITY_INSERT dbo.[event] OFF;
GO
-- @@BATCH@@
SET IDENTITY_INSERT dbo.[booth] ON;
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (3, N'Row N / N03', 1);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (1, N'Row S / S11', 1);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (2, N'Row S / S12', 1);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (4, N'Row A / A01', 2);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (5, N'Row A / A02', 2);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (6, N'Hall B / B10', 3);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (7, N'Hall B / B11', 3);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (8, N'Hall C / C05', 3);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (10, N'Row N / N03', 4);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (9, N'Row S / S11', 4);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (11, N'Hall B / B10', 5);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (12, N'Hall B / B11', 5);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (13, N'Hall B / B12', 5);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (14, N'Paddock / P01', 6);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (15, N'Paddock / P02', 6);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (16, N'Row D / D07', 7);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (17, N'Row D / D08', 7);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (18, N'Row E / E02', 7);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (19, N'Row A / A01', 8);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (20, N'Row A / A02', 8);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (22, N'Row N / N03', 9);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (21, N'Row S / S11', 9);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (23, N'Hall B / B10', 10);
INSERT INTO dbo.[booth] ([booth_id], [location], [event_id]) VALUES (24, N'Hall B / B11', 10);
SET IDENTITY_INSERT dbo.[booth] OFF;
GO
-- @@BATCH@@
SET IDENTITY_INSERT dbo.[product] ON;
INSERT INTO dbo.[product] ([product_id], [name], [description], [wholesale_cost], [min_selling_price]) VALUES (1, N'泡泡枪 Bubble Gun', N'电动连发泡泡枪，含补液瓶，现场互动演示热销单品。', 32.00, 59.00);
INSERT INTO dbo.[product] ([product_id], [name], [description], [wholesale_cost], [min_selling_price]) VALUES (2, N'冷感毛巾 Cooling Towel', N'Arctic Skin 冷感降温毛巾，浸水甩动即凉，适配户外高温场景。', 18.00, 35.00);
INSERT INTO dbo.[product] ([product_id], [name], [description], [wholesale_cost], [min_selling_price]) VALUES (3, N'表情抱枕 Emoji Pillow', N'毛绒表情抱枕，多款表情可选，情侣与亲子客群偏好。', 25.00, 49.00);
INSERT INTO dbo.[product] ([product_id], [name], [description], [wholesale_cost], [min_selling_price]) VALUES (4, N'迷你无人机 Mini Drone', N'掌上四轴无人机，含手抛起飞与定高功能，高毛利电商品类。', 210.00, 399.00);
INSERT INTO dbo.[product] ([product_id], [name], [description], [wholesale_cost], [min_selling_price]) VALUES (5, N'LED 发光手环 LED Bracelet', N'多色可调发光手环，夜间演出与音乐节场景走量款。', 6.50, 15.00);
INSERT INTO dbo.[product] ([product_id], [name], [description], [wholesale_cost], [min_selling_price]) VALUES (6, N'便携涡轮风扇 Mini Turbo Fan', N'手持涡轮增压风扇，三档风速，长时间续航。', 22.00, 45.00);
INSERT INTO dbo.[product] ([product_id], [name], [description], [wholesale_cost], [min_selling_price]) VALUES (7, N'星空投影灯 Star Projector', N'卧室星空投影灯，含蓝牙音响与多色渐变模式。', 55.00, 99.00);
INSERT INTO dbo.[product] ([product_id], [name], [description], [wholesale_cost], [min_selling_price]) VALUES (8, N'防晒冰袖 Cooling Sleeves', N'UPF50+ 冰感防晒袖套，成对装，运动赛事刚需。', 9.00, 20.00);
SET IDENTITY_INSERT dbo.[product] OFF;
GO
-- @@BATCH@@
SET IDENTITY_INSERT dbo.[salesperson] ON;
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (1, N'Emily', N'Chen', N'416-555-0101', N'Toronto, ON M5V 2T6', 0.1000);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (2, N'Jason', N'Wong', N'416-555-0102', N'Scarborough, ON M1P 3A9', 0.1000);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (3, N'Sophia', N'Patel', N'905-555-0103', N'Mississauga, ON L5B 1M2', 0.1200);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (4, N'Daniel', N'Kim', N'416-555-0104', N'North York, ON M2N 5V4', 0.1000);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (5, N'Olivia', N'Brown', N'905-555-0105', N'Burlington, ON L7R 2G5', 0.1000);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (6, N'Ethan', N'Nguyen', N'416-555-0106', N'Etobicoke, ON M9A 1B3', 0.0800);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (7, N'Ava', N'Thompson', N'905-555-0107', N'Oakville, ON L6H 5R7', 0.1200);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (8, N'Noah', N'Wilson', N'416-555-0108', N'Vaughan, ON L4J 1C4', 0.1000);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (9, N'Mia', N'Garcia', N'905-555-0109', N'Brampton, ON L6T 3R5', 0.1000);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (10, N'Lucas', N'Martin', N'416-555-0110', N'Toronto, ON M4Y 2C1', 0.0800);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (11, N'Isabella', N'Rossi', N'905-555-0111', N'Markham, ON L3P 2R6', 0.1500);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (12, N'Mason', N'Clark', N'416-555-0112', N'East York, ON M4C 3G2', 0.1000);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (13, N'Chloe', N'Dubois', N'613-555-0113', N'Ottawa, ON K1S 3G4', 0.1200);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (14, N'Ryan', N'Okafor', N'416-555-0114', N'Ajax, ON L1S 4N7', 0.1000);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (15, N'Grace', N'Lam', N'905-555-0115', N'Richmond Hill, ON L4C 4Y8', 0.1000);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (16, N'Tyler', N'Bennett', N'613-555-0116', N'Ottawa, ON K2P 1L5', 0.0800);
INSERT INTO dbo.[salesperson] ([salesperson_id], [first_name], [last_name], [phone], [address], [commission_rate]) VALUES (17, N'Hannah', N'Silva', N'416-555-0117', N'Pickering, ON L1V 2P9', 0.1200);
SET IDENTITY_INSERT dbo.[salesperson] OFF;
GO
-- @@BATCH@@
SET IDENTITY_INSERT dbo.[customer] ON;
INSERT INTO dbo.[customer] ([customer_id], [username], [password_hash], [full_name], [phone], [email], [address], [is_active], [created_at]) VALUES (1, N'alice', N'6d28f028675fc9d59dbd6a6955b5387a775306fea347133424ffd1e1ea61576e', N'Alice Johnson', N'416-555-8888', N'alice@gmail.com', N'789 Bay St, Toronto, ON', 1, '2026-11-08 23:28:07.000');
INSERT INTO dbo.[customer] ([customer_id], [username], [password_hash], [full_name], [phone], [email], [address], [is_active], [created_at]) VALUES (2, N'bob', N'82ba3857fa9dd14a326c9360fa4226b79e0a79f7f785cedf2677f83df10e9e88', N'Bob Smith', N'905-555-9999', N'bob@gmail.com', N'123 Main St, Mississauga, ON', 1, '2026-11-08 23:28:07.000');
INSERT INTO dbo.[customer] ([customer_id], [username], [password_hash], [full_name], [phone], [email], [address], [is_active], [created_at]) VALUES (3, N'customer1', N'a07294fc0978762c6fd51388e8f32da1a7ff99a5aee1e913f93999c5ed837572', N'David Wang', N'647-555-6666', N'david@gmail.com', N'456 Yonge St, Toronto, ON', 1, '2026-11-08 23:28:07.000');
SET IDENTITY_INSERT dbo.[customer] OFF;
GO
-- @@BATCH@@
SET IDENTITY_INSERT dbo.[sys_user] ON;
INSERT INTO dbo.[sys_user] ([user_id], [username], [password_hash], [full_name], [role], [phone], [email], [is_active], [created_at]) VALUES (1, N'admin', N'2995f577a803aee220793d53664959806db8795da7fb2f9a1012f30a28b4af10', N'Mitchell Fox (系统管理员/运营主管)', N'Admin', N'416-555-0100', N'mitchell@foxcore.ca', 1, '2026-11-08 23:28:07.000');
INSERT INTO dbo.[sys_user] ([user_id], [username], [password_hash], [full_name], [role], [phone], [email], [is_active], [created_at]) VALUES (2, N'liam', N'7b549a93c0a85f2b2c335dd9eebbc3f1dcf8eab10719c4d96d9647d2c24faf84', N'Liam Corrigan (商务投资主管)', N'Manager', N'416-555-0101', N'liam@foxcore.ca', 1, '2026-11-08 23:28:07.000');
INSERT INTO dbo.[sys_user] ([user_id], [username], [password_hash], [full_name], [role], [phone], [email], [is_active], [created_at]) VALUES (3, N'staff', N'bec187d71fa7d41ba75b28461457eb3dbf1f6f50ea181eb9ded646656f7c0047', N'Emily Chen (展位销售代表)', N'SalesStaff', N'416-555-0102', N'emily@foxcore.ca', 1, '2026-11-08 23:28:07.000');
SET IDENTITY_INSERT dbo.[sys_user] OFF;
GO
-- @@BATCH@@
SET IDENTITY_INSERT dbo.[shift] ON;
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (1, '2026-07-03', '10:00:00.000', '15:00:00.000', 1, 1, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (2, '2026-07-03', '15:00:00.000', '20:00:00.000', 2, 1, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (3, '2026-07-03', '10:00:00.000', '15:00:00.000', 3, 2, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (4, '2026-07-03', '15:00:00.000', '20:00:00.000', 4, 2, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (5, '2026-07-03', '10:00:00.000', '15:00:00.000', 5, 3, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (6, '2026-07-03', '15:00:00.000', '20:00:00.000', 6, 3, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (7, '2026-07-04', '10:00:00.000', '15:00:00.000', 7, 1, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (8, '2026-07-04', '15:00:00.000', '20:00:00.000', 8, 1, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (9, '2026-07-04', '10:00:00.000', '15:00:00.000', 9, 2, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (10, '2026-07-04', '15:00:00.000', '20:00:00.000', 10, 2, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (11, '2026-07-04', '10:00:00.000', '15:00:00.000', 11, 3, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (12, '2026-07-04', '15:00:00.000', '20:00:00.000', 12, 3, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (13, '2026-07-05', '10:00:00.000', '15:00:00.000', 13, 1, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (14, '2026-07-05', '15:00:00.000', '20:00:00.000', 14, 1, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (15, '2026-07-05', '10:00:00.000', '15:00:00.000', 15, 2, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (16, '2026-07-05', '15:00:00.000', '20:00:00.000', 16, 2, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (17, '2026-07-05', '10:00:00.000', '15:00:00.000', 17, 3, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (18, '2026-07-05', '15:00:00.000', '20:00:00.000', 1, 3, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (19, '2026-08-14', '10:00:00.000', '15:00:00.000', 2, 4, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (20, '2026-08-14', '15:00:00.000', '20:00:00.000', 3, 4, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (21, '2026-08-14', '10:00:00.000', '15:00:00.000', 4, 5, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (22, '2026-08-14', '15:00:00.000', '20:00:00.000', 5, 5, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (23, '2026-08-15', '10:00:00.000', '15:00:00.000', 6, 4, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (24, '2026-08-15', '15:00:00.000', '20:00:00.000', 7, 4, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (25, '2026-08-15', '10:00:00.000', '15:00:00.000', 8, 5, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (26, '2026-08-15', '15:00:00.000', '20:00:00.000', 9, 5, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (27, '2026-08-16', '10:00:00.000', '15:00:00.000', 10, 4, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (28, '2026-08-16', '15:00:00.000', '20:00:00.000', 11, 4, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (29, '2026-08-16', '10:00:00.000', '15:00:00.000', 12, 5, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (30, '2026-08-16', '15:00:00.000', '20:00:00.000', 13, 5, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (31, '2026-06-10', '10:00:00.000', '15:00:00.000', 14, 6, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (32, '2026-06-10', '15:00:00.000', '20:00:00.000', 15, 6, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (33, '2026-06-10', '10:00:00.000', '15:00:00.000', 16, 7, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (34, '2026-06-10', '15:00:00.000', '20:00:00.000', 17, 7, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (35, '2026-06-10', '10:00:00.000', '15:00:00.000', 1, 8, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (36, '2026-06-10', '15:00:00.000', '20:00:00.000', 2, 8, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (37, '2026-06-11', '10:00:00.000', '15:00:00.000', 3, 6, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (38, '2026-06-11', '15:00:00.000', '20:00:00.000', 4, 6, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (39, '2026-06-11', '10:00:00.000', '15:00:00.000', 5, 7, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (40, '2026-06-11', '15:00:00.000', '20:00:00.000', 6, 7, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (41, '2026-06-11', '10:00:00.000', '15:00:00.000', 7, 8, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (42, '2026-06-11', '15:00:00.000', '20:00:00.000', 8, 8, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (43, '2026-06-12', '10:00:00.000', '15:00:00.000', 9, 6, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (44, '2026-06-12', '15:00:00.000', '20:00:00.000', 10, 6, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (45, '2026-06-12', '10:00:00.000', '15:00:00.000', 11, 7, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (46, '2026-06-12', '15:00:00.000', '20:00:00.000', 12, 7, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (47, '2026-06-12', '10:00:00.000', '15:00:00.000', 13, 8, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (48, '2026-06-12', '15:00:00.000', '20:00:00.000', 14, 8, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (49, '2026-07-24', '10:00:00.000', '15:00:00.000', 15, 9, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (50, '2026-07-24', '15:00:00.000', '20:00:00.000', 16, 9, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (51, '2026-07-24', '10:00:00.000', '15:00:00.000', 17, 10, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (52, '2026-07-24', '15:00:00.000', '20:00:00.000', 1, 10, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (53, '2026-07-25', '10:00:00.000', '15:00:00.000', 2, 9, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (54, '2026-07-25', '15:00:00.000', '20:00:00.000', 3, 9, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (55, '2026-07-25', '10:00:00.000', '15:00:00.000', 4, 10, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (56, '2026-07-25', '15:00:00.000', '20:00:00.000', 5, 10, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (57, '2026-07-26', '10:00:00.000', '15:00:00.000', 6, 9, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (58, '2026-07-26', '15:00:00.000', '20:00:00.000', 7, 9, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (59, '2026-07-26', '10:00:00.000', '15:00:00.000', 8, 10, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (60, '2026-07-26', '15:00:00.000', '20:00:00.000', 9, 10, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (61, '2026-09-04', '10:00:00.000', '15:00:00.000', 10, 11, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (62, '2026-09-04', '15:00:00.000', '20:00:00.000', 11, 11, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (63, '2026-09-04', '10:00:00.000', '15:00:00.000', 12, 12, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (64, '2026-09-04', '15:00:00.000', '20:00:00.000', 13, 12, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (65, '2026-09-04', '10:00:00.000', '15:00:00.000', 14, 13, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (66, '2026-09-04', '15:00:00.000', '20:00:00.000', 15, 13, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (67, '2026-09-05', '10:00:00.000', '15:00:00.000', 16, 11, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (68, '2026-09-05', '15:00:00.000', '20:00:00.000', 17, 11, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (69, '2026-09-05', '10:00:00.000', '15:00:00.000', 1, 12, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (70, '2026-09-05', '15:00:00.000', '20:00:00.000', 2, 12, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (71, '2026-09-05', '10:00:00.000', '15:00:00.000', 3, 13, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (72, '2026-09-05', '15:00:00.000', '20:00:00.000', 4, 13, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (73, '2026-09-06', '10:00:00.000', '15:00:00.000', 5, 11, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (74, '2026-09-06', '15:00:00.000', '20:00:00.000', 6, 11, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (75, '2026-09-06', '10:00:00.000', '15:00:00.000', 7, 12, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (76, '2026-09-06', '15:00:00.000', '20:00:00.000', 8, 12, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (77, '2026-09-06', '10:00:00.000', '15:00:00.000', 9, 13, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (78, '2026-09-06', '15:00:00.000', '20:00:00.000', 10, 13, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (79, '2026-06-20', '10:00:00.000', '15:00:00.000', 11, 14, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (80, '2026-06-20', '15:00:00.000', '20:00:00.000', 12, 14, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (81, '2026-06-20', '10:00:00.000', '15:00:00.000', 13, 15, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (82, '2026-06-20', '15:00:00.000', '20:00:00.000', 14, 15, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (83, '2026-06-21', '10:00:00.000', '15:00:00.000', 15, 14, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (84, '2026-06-21', '15:00:00.000', '20:00:00.000', 16, 14, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (85, '2026-06-21', '10:00:00.000', '15:00:00.000', 17, 15, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (86, '2026-06-21', '15:00:00.000', '20:00:00.000', 1, 15, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (87, '2026-08-28', '10:00:00.000', '15:00:00.000', 2, 16, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (88, '2026-08-28', '15:00:00.000', '20:00:00.000', 3, 16, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (89, '2026-08-28', '10:00:00.000', '15:00:00.000', 4, 17, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (90, '2026-08-28', '15:00:00.000', '20:00:00.000', 5, 17, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (91, '2026-08-28', '10:00:00.000', '15:00:00.000', 6, 18, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (92, '2026-08-28', '15:00:00.000', '20:00:00.000', 7, 18, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (93, '2026-08-29', '10:00:00.000', '15:00:00.000', 8, 16, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (94, '2026-08-29', '15:00:00.000', '20:00:00.000', 9, 16, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (95, '2026-08-29', '10:00:00.000', '15:00:00.000', 10, 17, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (96, '2026-08-29', '15:00:00.000', '20:00:00.000', 11, 17, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (97, '2026-08-29', '10:00:00.000', '15:00:00.000', 12, 18, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (98, '2026-08-29', '15:00:00.000', '20:00:00.000', 13, 18, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (99, '2026-08-30', '10:00:00.000', '15:00:00.000', 14, 16, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (100, '2026-08-30', '15:00:00.000', '20:00:00.000', 15, 16, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (101, '2026-08-30', '10:00:00.000', '15:00:00.000', 16, 17, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (102, '2026-08-30', '15:00:00.000', '20:00:00.000', 17, 17, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (103, '2026-08-30', '10:00:00.000', '15:00:00.000', 1, 18, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (104, '2026-08-30', '15:00:00.000', '20:00:00.000', 2, 18, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (105, '2026-07-10', '10:00:00.000', '15:00:00.000', 3, 19, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (106, '2026-07-10', '15:00:00.000', '20:00:00.000', 4, 19, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (107, '2026-07-10', '10:00:00.000', '15:00:00.000', 5, 20, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (108, '2026-07-10', '15:00:00.000', '20:00:00.000', 6, 20, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (109, '2026-07-11', '10:00:00.000', '15:00:00.000', 7, 19, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (110, '2026-07-11', '15:00:00.000', '20:00:00.000', 8, 19, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (111, '2026-07-11', '10:00:00.000', '15:00:00.000', 9, 20, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (112, '2026-07-11', '15:00:00.000', '20:00:00.000', 10, 20, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (113, '2026-07-12', '10:00:00.000', '15:00:00.000', 11, 19, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (114, '2026-07-12', '15:00:00.000', '20:00:00.000', 12, 19, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (115, '2026-07-12', '10:00:00.000', '15:00:00.000', 13, 20, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (116, '2026-07-12', '15:00:00.000', '20:00:00.000', 14, 20, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (117, '2026-08-07', '10:00:00.000', '15:00:00.000', 15, 21, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (118, '2026-08-07', '15:00:00.000', '20:00:00.000', 16, 21, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (119, '2026-08-07', '10:00:00.000', '15:00:00.000', 17, 22, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (120, '2026-08-07', '15:00:00.000', '20:00:00.000', 1, 22, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (121, '2026-08-08', '10:00:00.000', '15:00:00.000', 2, 21, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (122, '2026-08-08', '15:00:00.000', '20:00:00.000', 3, 21, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (123, '2026-08-08', '10:00:00.000', '15:00:00.000', 4, 22, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (124, '2026-08-08', '15:00:00.000', '20:00:00.000', 5, 22, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (125, '2026-08-09', '10:00:00.000', '15:00:00.000', 6, 21, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (126, '2026-08-09', '15:00:00.000', '20:00:00.000', 7, 21, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (127, '2026-08-09', '10:00:00.000', '15:00:00.000', 8, 22, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (128, '2026-08-09', '15:00:00.000', '20:00:00.000', 9, 22, N'Audited');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (129, '2027-03-12', '10:00:00.000', '15:00:00.000', 10, 23, N'Assigned');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (130, '2027-03-12', '15:00:00.000', '20:00:00.000', 11, 23, N'Assigned');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (131, '2027-03-12', '10:00:00.000', '15:00:00.000', 12, 24, N'Assigned');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (132, '2027-03-12', '15:00:00.000', '20:00:00.000', 13, 24, N'Assigned');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (133, '2027-03-13', '10:00:00.000', '15:00:00.000', 14, 23, N'Assigned');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (134, '2027-03-13', '15:00:00.000', '20:00:00.000', 15, 23, N'Assigned');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (135, '2027-03-13', '10:00:00.000', '15:00:00.000', 16, 24, N'Assigned');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (136, '2027-03-13', '15:00:00.000', '20:00:00.000', 17, 24, N'Assigned');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (137, '2027-03-14', '10:00:00.000', '15:00:00.000', 1, 23, N'Assigned');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (138, '2027-03-14', '15:00:00.000', '20:00:00.000', 2, 23, N'Assigned');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (139, '2027-03-14', '10:00:00.000', '15:00:00.000', 3, 24, N'Assigned');
INSERT INTO dbo.[shift] ([shift_id], [shift_date], [start_time], [end_time], [salesperson_id], [booth_id], [status]) VALUES (140, '2027-03-14', '15:00:00.000', '20:00:00.000', 4, 24, N'Closed');
SET IDENTITY_INSERT dbo.[shift] OFF;
GO
-- @@BATCH@@
SET IDENTITY_INSERT dbo.[sale] ON;
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (1, 1, 75.29, '2026-07-03 10:23:33.000', 1, 1, 1);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (2, 2, 46.54, '2026-07-03 10:27:25.000', 1, 2, 1);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (3, 5, 52.94, '2026-07-03 12:07:14.000', 1, 3, 1);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (4, 2, 42.44, '2026-07-03 13:58:54.000', 1, 2, 2);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (5, 1, 44.01, '2026-07-03 10:45:25.000', 1, 2, 2);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (6, 3, 58.41, '2026-07-03 10:34:09.000', 1, 6, 3);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (7, 3, 36.08, '2026-07-03 19:59:44.000', 2, 2, 3);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (8, 1, 46.13, '2026-07-03 15:03:05.000', 2, 6, 3);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (9, 2, 18.88, '2026-07-03 17:55:25.000', 2, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (10, 1, 56.04, '2026-07-03 17:40:29.000', 2, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (11, 5, 77.25, '2026-07-03 12:19:26.000', 3, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (12, 1, 37.76, '2026-07-03 10:33:11.000', 3, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (13, 5, 39.44, '2026-07-03 10:22:17.000', 3, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (14, 2, 21.30, '2026-07-03 11:32:00.000', 3, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (15, 1, 23.38, '2026-07-03 10:44:19.000', 3, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (16, 5, 102.01, '2026-07-03 10:49:34.000', 3, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (17, 1, 65.63, '2026-07-03 12:06:02.000', 3, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (18, 3, 53.54, '2026-07-03 12:19:48.000', 3, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (19, 1, 512.91, '2026-07-03 14:12:18.000', 5, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (20, 1, 63.76, '2026-07-03 10:31:59.000', 5, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (21, 1, 61.82, '2026-07-03 18:42:21.000', 6, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (22, 1, 57.52, '2026-07-03 17:49:33.000', 6, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (23, 5, 483.70, '2026-07-04 13:52:57.000', 7, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (24, 3, 16.93, '2026-07-04 11:21:03.000', 7, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (25, 1, 45.02, '2026-07-04 15:08:39.000', 8, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (26, 5, 510.52, '2026-07-04 19:05:54.000', 8, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (27, 2, 54.57, '2026-07-04 19:10:45.000', 8, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (28, 2, 24.71, '2026-07-04 18:38:09.000', 8, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (29, 1, 66.10, '2026-07-04 15:53:53.000', 8, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (30, 1, 104.90, '2026-07-04 19:15:36.000', 8, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (31, 1, 74.36, '2026-07-04 19:34:13.000', 8, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (32, 2, 101.89, '2026-07-04 16:46:17.000', 8, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (33, 1, 38.03, '2026-07-04 11:32:50.000', 9, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (34, 3, 63.47, '2026-07-04 18:09:59.000', 10, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (35, 5, 25.79, '2026-07-04 13:17:24.000', 11, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (36, 1, 481.30, '2026-07-04 13:22:58.000', 11, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (37, 1, 118.37, '2026-07-04 14:39:51.000', 11, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (38, 2, 24.90, '2026-07-04 14:53:33.000', 11, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (39, 1, 61.89, '2026-07-04 14:48:12.000', 11, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (40, 1, 37.90, '2026-07-04 13:19:13.000', 11, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (41, 1, 53.88, '2026-07-04 12:07:58.000', 11, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (42, 1, 41.27, '2026-07-04 13:04:38.000', 11, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (43, 1, 46.94, '2026-07-04 12:25:52.000', 11, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (44, 1, 50.18, '2026-07-04 16:06:59.000', 12, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (45, 2, 55.01, '2026-07-05 14:33:11.000', 13, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (46, 1, 18.90, '2026-07-05 10:40:35.000', 13, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (47, 3, 22.29, '2026-07-05 13:39:58.000', 13, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (48, 1, 25.53, '2026-07-05 12:47:58.000', 13, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (49, 3, 109.92, '2026-07-05 11:36:03.000', 13, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (50, 3, 63.82, '2026-07-05 13:59:41.000', 13, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (51, 2, 126.51, '2026-07-05 11:20:42.000', 13, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (52, 1, 57.07, '2026-07-05 15:52:53.000', 14, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (53, 2, 55.21, '2026-07-05 15:58:11.000', 14, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (54, 2, 71.33, '2026-07-05 17:59:53.000', 14, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (55, 1, 55.23, '2026-07-05 19:47:43.000', 14, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (56, 1, 49.11, '2026-07-05 19:18:50.000', 14, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (57, 1, 499.39, '2026-07-05 17:36:12.000', 14, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (58, 5, 25.00, '2026-07-05 19:58:44.000', 14, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (59, 2, 45.30, '2026-07-05 16:13:00.000', 14, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (60, 2, 26.15, '2026-07-05 10:48:58.000', 15, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (61, 2, 73.23, '2026-07-05 19:33:30.000', 16, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (62, 5, 52.75, '2026-07-05 19:45:03.000', 16, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (63, 5, 62.36, '2026-07-05 16:33:11.000', 16, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (64, 1, 23.50, '2026-07-05 17:44:29.000', 16, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (65, 1, 52.74, '2026-07-05 15:27:29.000', 16, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (66, 1, 480.01, '2026-07-05 15:10:12.000', 16, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (67, 1, 17.67, '2026-07-05 15:52:47.000', 16, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (68, 5, 74.41, '2026-07-05 16:28:08.000', 16, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (69, 1, 48.50, '2026-07-05 15:17:12.000', 16, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (70, 1, 462.72, '2026-07-05 10:45:06.000', 17, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (71, 2, 498.61, '2026-07-05 19:53:18.000', 18, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (72, 1, 40.06, '2026-08-14 12:44:29.000', 19, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (73, 2, 64.19, '2026-08-14 10:28:22.000', 19, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (74, 1, 61.46, '2026-08-14 13:16:17.000', 19, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (75, 2, 44.54, '2026-08-14 10:36:54.000', 19, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (76, 2, 57.59, '2026-08-14 10:34:01.000', 19, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (77, 1, 59.21, '2026-08-14 14:05:25.000', 19, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (78, 1, 77.02, '2026-08-14 12:01:58.000', 19, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (79, 3, 64.21, '2026-08-14 17:33:27.000', 20, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (80, 5, 50.30, '2026-08-14 17:16:51.000', 20, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (81, 3, 63.81, '2026-08-14 14:57:29.000', 21, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (82, 1, 514.87, '2026-08-14 11:51:03.000', 21, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (83, 3, 46.64, '2026-08-14 12:28:31.000', 21, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (84, 1, 70.66, '2026-08-14 10:17:50.000', 21, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (85, 5, 19.01, '2026-08-14 12:25:18.000', 21, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (86, 1, 19.91, '2026-08-14 12:09:51.000', 21, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (87, 1, 127.84, '2026-08-14 13:08:42.000', 21, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (88, 1, 462.07, '2026-08-14 13:37:34.000', 21, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (89, 5, 401.94, '2026-08-14 11:55:20.000', 21, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (90, 3, 110.71, '2026-08-14 15:04:21.000', 22, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (91, 2, 52.66, '2026-08-15 15:16:45.000', 24, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (92, 1, 61.11, '2026-08-15 18:47:01.000', 24, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (93, 2, 18.70, '2026-08-15 18:51:49.000', 24, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (94, 2, 109.96, '2026-08-15 19:53:54.000', 24, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (95, 1, 57.25, '2026-08-15 15:07:09.000', 24, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (96, 1, 51.31, '2026-08-15 10:53:31.000', 25, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (97, 5, 53.70, '2026-08-15 11:38:51.000', 25, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (98, 1, 15.78, '2026-08-15 10:23:56.000', 25, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (99, 1, 123.04, '2026-08-15 14:59:50.000', 25, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (100, 5, 38.17, '2026-08-15 10:59:47.000', 25, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (101, 2, 22.57, '2026-08-15 14:32:49.000', 25, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (102, 3, 37.66, '2026-08-15 12:03:11.000', 25, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (103, 1, 19.40, '2026-08-15 13:32:55.000', 25, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (104, 2, 24.90, '2026-08-15 13:23:50.000', 25, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (105, 1, 20.40, '2026-08-15 17:34:44.000', 26, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (106, 2, 537.22, '2026-08-15 19:44:57.000', 26, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (107, 3, 62.01, '2026-08-15 18:32:55.000', 26, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (108, 1, 59.31, '2026-08-15 17:38:22.000', 26, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (109, 5, 15.39, '2026-08-15 16:13:26.000', 26, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (110, 2, 57.78, '2026-08-15 16:18:49.000', 26, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (111, 1, 19.30, '2026-08-16 10:32:41.000', 27, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (112, 5, 21.86, '2026-08-16 10:57:34.000', 27, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (113, 1, 123.40, '2026-08-16 10:06:57.000', 27, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (114, 1, 463.46, '2026-08-16 10:56:54.000', 27, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (115, 2, 446.50, '2026-08-16 16:31:07.000', 28, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (116, 1, 45.97, '2026-08-16 17:29:03.000', 28, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (117, 1, 15.14, '2026-08-16 18:42:21.000', 28, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (118, 1, 443.34, '2026-08-16 18:38:05.000', 28, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (119, 1, 18.76, '2026-08-16 16:37:07.000', 28, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (120, 1, 55.55, '2026-08-16 16:43:48.000', 28, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (121, 1, 42.02, '2026-08-16 11:41:52.000', 29, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (122, 1, 47.66, '2026-08-16 10:15:47.000', 29, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (123, 2, 505.41, '2026-08-16 12:43:08.000', 29, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (124, 1, 21.48, '2026-08-16 10:11:34.000', 29, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (125, 2, 16.10, '2026-08-16 10:36:43.000', 29, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (126, 1, 18.53, '2026-08-16 14:21:47.000', 29, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (127, 1, 18.38, '2026-08-16 11:23:52.000', 29, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (128, 1, 118.33, '2026-08-16 18:13:55.000', 30, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (129, 1, 25.79, '2026-08-16 18:06:32.000', 30, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (130, 1, 20.34, '2026-08-16 15:57:36.000', 30, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (131, 1, 77.93, '2026-06-10 10:34:48.000', 31, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (132, 5, 455.30, '2026-06-10 13:11:00.000', 31, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (133, 3, 19.53, '2026-06-10 14:03:27.000', 31, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (134, 1, 46.87, '2026-06-10 14:39:32.000', 31, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (135, 2, 43.26, '2026-06-10 11:41:52.000', 31, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (136, 5, 68.23, '2026-06-10 15:30:46.000', 32, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (137, 5, 54.06, '2026-06-10 16:13:37.000', 32, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (138, 3, 74.36, '2026-06-10 18:43:10.000', 32, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (139, 3, 470.96, '2026-06-10 13:02:09.000', 33, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (140, 1, 45.91, '2026-06-10 17:52:40.000', 34, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (141, 2, 51.55, '2026-06-10 16:12:46.000', 34, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (142, 2, 26.37, '2026-06-10 19:37:20.000', 34, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (143, 3, 52.41, '2026-06-10 15:47:33.000', 34, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (144, 1, 37.75, '2026-06-10 17:36:11.000', 34, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (145, 1, 25.13, '2026-06-10 18:23:18.000', 34, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (146, 2, 106.87, '2026-06-10 18:40:47.000', 34, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (147, 1, 50.84, '2026-06-10 15:49:20.000', 34, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (148, 3, 45.21, '2026-06-10 19:24:14.000', 34, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (149, 5, 25.25, '2026-06-10 11:07:28.000', 35, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (150, 3, 76.15, '2026-06-10 13:58:59.000', 35, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (151, 3, 37.72, '2026-06-10 10:24:22.000', 35, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (152, 2, 64.66, '2026-06-10 13:43:25.000', 35, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (153, 1, 102.13, '2026-06-10 13:27:12.000', 35, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (154, 2, 51.20, '2026-06-10 11:58:52.000', 35, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (155, 1, 58.38, '2026-06-10 18:35:05.000', 36, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (156, 1, 61.56, '2026-06-11 13:21:53.000', 37, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (157, 1, 16.41, '2026-06-11 19:21:44.000', 38, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (158, 5, 516.89, '2026-06-11 11:33:58.000', 39, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (159, 1, 61.46, '2026-06-11 11:22:41.000', 39, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (160, 3, 15.81, '2026-06-11 11:43:26.000', 39, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (161, 1, 53.86, '2026-06-11 13:46:46.000', 39, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (162, 1, 21.01, '2026-06-11 11:06:54.000', 41, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (163, 2, 108.47, '2026-06-11 11:15:05.000', 41, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (164, 2, 55.42, '2026-06-11 11:48:28.000', 41, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (165, 3, 105.07, '2026-06-11 11:46:07.000', 41, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (166, 5, 57.50, '2026-06-11 13:19:30.000', 41, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (167, 1, 17.61, '2026-06-11 13:09:13.000', 41, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (168, 1, 44.40, '2026-06-11 11:37:48.000', 41, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (169, 2, 401.91, '2026-06-11 10:08:18.000', 41, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (170, 1, 22.75, '2026-06-11 11:17:20.000', 41, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (171, 1, 41.00, '2026-06-11 16:20:59.000', 42, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (172, 1, 49.33, '2026-06-11 15:37:09.000', 42, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (173, 1, 65.80, '2026-06-11 19:21:18.000', 42, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (174, 2, 67.62, '2026-06-11 17:02:49.000', 42, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (175, 1, 59.98, '2026-06-11 15:43:28.000', 42, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (176, 2, 16.26, '2026-06-11 18:18:54.000', 42, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (177, 5, 76.54, '2026-06-12 10:09:53.000', 43, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (178, 1, 19.13, '2026-06-12 12:06:25.000', 43, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (179, 1, 21.12, '2026-06-12 10:09:35.000', 43, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (180, 1, 51.93, '2026-06-12 12:11:37.000', 43, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (181, 5, 60.65, '2026-06-12 13:56:04.000', 43, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (182, 2, 26.87, '2026-06-12 10:13:36.000', 43, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (183, 1, 49.28, '2026-06-12 19:38:45.000', 44, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (184, 1, 60.49, '2026-06-12 14:34:54.000', 45, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (185, 5, 65.79, '2026-06-12 14:51:17.000', 45, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (186, 1, 74.01, '2026-06-12 13:54:57.000', 45, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (187, 5, 102.20, '2026-06-12 12:40:20.000', 47, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (188, 2, 48.22, '2026-06-12 14:08:20.000', 47, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (189, 1, 23.78, '2026-06-12 14:39:49.000', 47, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (190, 5, 59.08, '2026-06-12 12:32:57.000', 47, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (191, 2, 522.88, '2026-06-12 14:36:51.000', 47, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (192, 1, 54.72, '2026-06-12 11:15:16.000', 47, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (193, 1, 48.76, '2026-06-12 16:18:55.000', 48, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (194, 1, 35.85, '2026-06-12 18:33:15.000', 48, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (195, 1, 99.01, '2026-06-12 15:22:08.000', 48, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (196, 5, 128.49, '2026-06-12 19:46:44.000', 48, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (197, 5, 73.25, '2026-06-12 16:26:54.000', 48, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (198, 1, 72.49, '2026-06-12 18:47:15.000', 48, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (199, 2, 58.36, '2026-06-12 19:20:06.000', 48, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (200, 1, 24.31, '2026-06-12 15:06:44.000', 48, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (201, 2, 111.43, '2026-07-24 10:53:12.000', 49, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (202, 5, 457.22, '2026-07-24 14:07:24.000', 49, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (203, 3, 50.27, '2026-07-24 10:14:49.000', 49, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (204, 2, 18.01, '2026-07-24 11:41:38.000', 49, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (205, 5, 502.57, '2026-07-24 10:45:54.000', 49, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (206, 2, 414.06, '2026-07-24 10:53:23.000', 49, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (207, 1, 16.54, '2026-07-24 11:00:08.000', 49, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (208, 2, 19.02, '2026-07-24 11:17:20.000', 49, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (209, 1, 23.63, '2026-07-24 17:06:34.000', 50, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (210, 5, 64.76, '2026-07-24 19:15:49.000', 50, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (211, 2, 15.14, '2026-07-24 17:52:48.000', 50, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (212, 1, 530.15, '2026-07-24 17:33:51.000', 50, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (213, 3, 104.16, '2026-07-24 15:37:26.000', 50, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (214, 1, 26.02, '2026-07-24 17:22:21.000', 50, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (215, 2, 55.40, '2026-07-24 16:47:59.000', 50, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (216, 1, 38.90, '2026-07-24 19:08:35.000', 50, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (217, 1, 130.52, '2026-07-24 12:14:24.000', 51, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (218, 2, 41.24, '2026-07-24 11:06:10.000', 51, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (219, 2, 69.26, '2026-07-24 14:02:49.000', 51, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (220, 3, 73.40, '2026-07-24 13:11:19.000', 51, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (221, 1, 59.69, '2026-07-24 14:29:58.000', 51, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (222, 1, 16.37, '2026-07-24 14:04:10.000', 51, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (223, 2, 17.20, '2026-07-24 18:15:35.000', 52, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (224, 1, 53.33, '2026-07-24 16:07:49.000', 52, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (225, 5, 56.22, '2026-07-24 16:41:55.000', 52, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (226, 1, 20.09, '2026-07-24 16:32:03.000', 52, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (227, 2, 124.57, '2026-07-24 19:49:46.000', 52, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (228, 5, 18.25, '2026-07-24 15:29:38.000', 52, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (229, 1, 20.05, '2026-07-24 18:04:02.000', 52, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (230, 3, 473.15, '2026-07-24 18:57:48.000', 52, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (231, 1, 62.75, '2026-07-25 14:27:20.000', 53, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (232, 1, 108.91, '2026-07-25 13:39:11.000', 53, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (233, 1, 16.39, '2026-07-25 14:02:18.000', 53, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (234, 1, 108.34, '2026-07-25 14:46:25.000', 53, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (235, 2, 472.43, '2026-07-25 13:46:07.000', 53, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (236, 1, 52.29, '2026-07-25 11:15:05.000', 53, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (237, 3, 56.42, '2026-07-25 14:54:51.000', 53, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (238, 1, 516.68, '2026-07-25 12:34:14.000', 53, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (239, 3, 16.91, '2026-07-25 14:19:49.000', 53, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (240, 1, 477.66, '2026-07-25 17:55:51.000', 54, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (241, 1, 417.04, '2026-07-25 18:44:04.000', 54, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (242, 2, 24.27, '2026-07-25 18:08:34.000', 54, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (243, 1, 65.99, '2026-07-25 15:13:41.000', 54, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (244, 1, 40.87, '2026-07-25 17:54:32.000', 54, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (245, 1, 72.13, '2026-07-25 10:18:35.000', 55, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (246, 2, 131.48, '2026-07-25 16:06:01.000', 56, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (247, 1, 24.78, '2026-07-25 18:21:30.000', 56, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (248, 1, 60.68, '2026-07-25 16:58:28.000', 56, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (249, 1, 18.65, '2026-07-25 17:49:09.000', 56, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (250, 5, 123.02, '2026-07-25 18:10:47.000', 56, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (251, 1, 510.44, '2026-07-25 19:15:43.000', 56, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (252, 1, 57.82, '2026-07-25 17:59:53.000', 56, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (253, 2, 37.02, '2026-07-25 18:28:19.000', 56, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (254, 3, 54.39, '2026-07-25 18:23:29.000', 56, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (255, 3, 19.24, '2026-07-26 10:03:58.000', 57, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (256, 1, 59.05, '2026-07-26 13:58:59.000', 57, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (257, 5, 39.80, '2026-07-26 11:07:35.000', 57, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (258, 2, 70.76, '2026-07-26 10:02:32.000', 57, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (259, 5, 120.44, '2026-07-26 12:24:07.000', 59, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (260, 3, 52.84, '2026-07-26 10:26:34.000', 59, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (261, 1, 492.21, '2026-07-26 19:59:51.000', 60, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (262, 1, 18.20, '2026-07-26 18:03:05.000', 60, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (263, 2, 15.75, '2026-07-26 17:15:20.000', 60, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (264, 2, 56.16, '2026-07-26 17:56:00.000', 60, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (265, 1, 128.94, '2026-07-26 17:10:41.000', 60, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (266, 1, 72.84, '2026-07-26 19:07:16.000', 60, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (267, 3, 411.16, '2026-09-04 12:33:12.000', 61, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (268, 1, 19.98, '2026-09-04 12:16:19.000', 61, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (269, 2, 43.33, '2026-09-04 12:55:50.000', 61, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (270, 1, 100.13, '2026-09-04 18:36:11.000', 62, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (271, 1, 68.84, '2026-09-04 16:45:58.000', 62, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (272, 2, 51.18, '2026-09-04 18:23:31.000', 62, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (273, 5, 493.38, '2026-09-04 15:37:59.000', 62, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (274, 2, 46.02, '2026-09-04 15:16:59.000', 62, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (275, 2, 18.47, '2026-09-04 10:57:12.000', 63, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (276, 1, 470.56, '2026-09-04 11:24:49.000', 63, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (277, 3, 71.30, '2026-09-04 13:44:10.000', 63, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (278, 3, 66.04, '2026-09-04 19:10:21.000', 64, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (279, 2, 79.23, '2026-09-04 16:34:44.000', 64, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (280, 5, 61.28, '2026-09-04 16:48:52.000', 64, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (281, 2, 71.31, '2026-09-04 16:00:03.000', 64, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (282, 1, 24.94, '2026-09-04 14:42:50.000', 65, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (283, 5, 19.55, '2026-09-04 12:58:25.000', 65, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (284, 5, 24.31, '2026-09-04 14:04:03.000', 65, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (285, 5, 18.78, '2026-09-04 11:21:32.000', 65, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (286, 1, 123.66, '2026-09-04 10:32:55.000', 65, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (287, 1, 53.61, '2026-09-04 19:20:09.000', 66, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (288, 2, 52.14, '2026-09-04 16:47:38.000', 66, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (289, 2, 19.27, '2026-09-04 19:42:42.000', 66, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (290, 1, 126.03, '2026-09-04 15:04:44.000', 66, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (291, 5, 60.25, '2026-09-04 15:54:36.000', 66, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (292, 1, 24.27, '2026-09-05 12:45:22.000', 67, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (293, 2, 70.06, '2026-09-05 11:47:46.000', 67, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (294, 1, 74.79, '2026-09-05 14:11:59.000', 67, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (295, 1, 66.33, '2026-09-05 17:04:43.000', 68, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (296, 2, 25.04, '2026-09-05 18:45:52.000', 68, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (297, 2, 46.60, '2026-09-05 15:41:17.000', 68, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (298, 1, 50.02, '2026-09-05 17:21:54.000', 68, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (299, 2, 117.09, '2026-09-05 19:56:25.000', 68, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (300, 2, 468.63, '2026-09-05 18:10:36.000', 68, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (301, 1, 64.93, '2026-09-05 16:10:03.000', 68, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (302, 1, 20.88, '2026-09-05 12:51:04.000', 69, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (303, 2, 75.91, '2026-09-05 10:38:47.000', 69, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (304, 3, 120.26, '2026-09-05 14:53:17.000', 69, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (305, 5, 39.29, '2026-09-05 16:22:59.000', 70, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (306, 1, 36.13, '2026-09-05 18:25:15.000', 70, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (307, 5, 60.18, '2026-09-05 18:13:16.000', 70, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (308, 1, 59.13, '2026-09-05 15:50:29.000', 70, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (309, 1, 38.94, '2026-09-05 17:23:41.000', 70, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (310, 1, 55.20, '2026-09-05 19:28:34.000', 70, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (311, 1, 16.95, '2026-09-05 12:29:50.000', 71, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (312, 3, 124.01, '2026-09-05 13:33:46.000', 71, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (313, 1, 70.29, '2026-09-05 10:48:41.000', 71, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (314, 2, 419.65, '2026-09-05 12:51:25.000', 71, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (315, 5, 65.38, '2026-09-05 11:19:20.000', 71, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (316, 1, 59.14, '2026-09-05 19:11:36.000', 72, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (317, 1, 65.99, '2026-09-05 19:07:33.000', 72, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (318, 2, 117.85, '2026-09-05 17:33:16.000', 72, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (319, 1, 535.03, '2026-09-05 19:06:32.000', 72, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (320, 5, 24.93, '2026-09-05 18:03:41.000', 72, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (321, 5, 55.09, '2026-09-06 10:07:35.000', 73, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (322, 5, 72.62, '2026-09-06 12:55:52.000', 73, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (323, 1, 49.66, '2026-09-06 13:50:46.000', 73, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (324, 1, 57.03, '2026-09-06 13:37:05.000', 73, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (325, 2, 15.32, '2026-09-06 14:14:33.000', 73, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (326, 1, 56.98, '2026-09-06 12:34:20.000', 73, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (327, 1, 57.02, '2026-09-06 15:10:04.000', 74, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (328, 3, 66.37, '2026-09-06 18:17:33.000', 74, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (329, 1, 45.78, '2026-09-06 18:32:23.000', 74, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (330, 2, 22.67, '2026-09-06 16:57:46.000', 74, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (331, 1, 43.13, '2026-09-06 10:35:39.000', 75, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (332, 1, 401.18, '2026-09-06 10:28:26.000', 75, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (333, 5, 21.98, '2026-09-06 14:33:40.000', 75, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (334, 2, 38.45, '2026-09-06 14:06:46.000', 75, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (335, 1, 19.64, '2026-09-06 14:34:10.000', 75, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (336, 5, 22.19, '2026-09-06 14:33:14.000', 75, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (337, 1, 18.55, '2026-09-06 11:21:49.000', 75, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (338, 5, 67.37, '2026-09-06 11:20:11.000', 75, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (339, 3, 65.16, '2026-09-06 12:06:19.000', 75, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (340, 1, 513.36, '2026-09-06 15:57:03.000', 76, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (341, 1, 111.15, '2026-09-06 19:29:12.000', 76, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (342, 1, 496.82, '2026-09-06 15:04:42.000', 76, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (343, 1, 119.42, '2026-09-06 14:23:41.000', 77, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (344, 3, 68.08, '2026-09-06 11:16:35.000', 77, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (345, 2, 111.22, '2026-09-06 15:59:14.000', 78, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (346, 1, 52.89, '2026-09-06 15:37:21.000', 78, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (347, 2, 16.57, '2026-09-06 19:36:42.000', 78, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (348, 1, 130.05, '2026-09-06 17:45:46.000', 78, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (349, 1, 19.10, '2026-09-06 17:39:06.000', 78, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (350, 1, 17.33, '2026-09-06 19:28:09.000', 78, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (351, 2, 16.29, '2026-09-06 15:34:59.000', 78, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (352, 2, 64.29, '2026-09-06 18:44:25.000', 78, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (353, 5, 487.73, '2026-09-06 16:42:48.000', 78, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (354, 1, 58.43, '2026-06-20 11:21:58.000', 79, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (355, 1, 109.66, '2026-06-20 14:46:01.000', 79, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (356, 1, 48.63, '2026-06-20 10:39:16.000', 79, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (357, 1, 19.87, '2026-06-20 13:45:03.000', 79, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (358, 1, 59.55, '2026-06-20 10:27:51.000', 79, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (359, 5, 60.47, '2026-06-20 11:28:02.000', 79, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (360, 3, 18.35, '2026-06-20 16:34:58.000', 80, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (361, 2, 112.22, '2026-06-20 10:22:36.000', 81, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (362, 3, 37.78, '2026-06-20 11:39:40.000', 81, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (363, 1, 35.53, '2026-06-20 14:04:51.000', 81, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (364, 1, 17.32, '2026-06-20 10:58:30.000', 81, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (365, 2, 36.35, '2026-06-20 10:35:22.000', 81, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (366, 5, 61.12, '2026-06-20 10:45:52.000', 81, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (367, 5, 41.33, '2026-06-20 11:01:43.000', 81, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (368, 2, 52.07, '2026-06-20 12:00:12.000', 81, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (369, 1, 111.58, '2026-06-20 18:21:40.000', 82, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (370, 1, 62.01, '2026-06-20 17:15:23.000', 82, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (371, 1, 52.81, '2026-06-21 14:33:38.000', 83, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (372, 1, 59.87, '2026-06-21 12:17:44.000', 83, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (373, 1, 419.53, '2026-06-21 12:19:48.000', 83, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (374, 5, 59.28, '2026-06-21 12:54:43.000', 83, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (375, 2, 25.27, '2026-06-21 12:10:24.000', 83, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (376, 2, 508.56, '2026-06-21 14:31:46.000', 83, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (377, 5, 35.79, '2026-06-21 10:17:56.000', 83, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (378, 1, 111.98, '2026-06-21 10:51:31.000', 83, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (379, 5, 25.33, '2026-06-21 18:15:05.000', 84, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (380, 1, 19.53, '2026-06-21 15:55:17.000', 84, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (381, 1, 126.07, '2026-06-21 19:49:47.000', 84, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (382, 1, 18.76, '2026-06-21 18:38:48.000', 84, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (383, 1, 52.26, '2026-06-21 19:21:55.000', 84, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (384, 1, 460.12, '2026-06-21 19:10:34.000', 84, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (385, 1, 407.51, '2026-06-21 15:05:48.000', 84, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (386, 2, 402.86, '2026-06-21 16:12:44.000', 84, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (387, 5, 412.94, '2026-06-21 11:05:41.000', 85, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (388, 1, 59.43, '2026-06-21 14:31:01.000', 85, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (389, 1, 20.17, '2026-06-21 14:05:31.000', 85, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (390, 1, 52.36, '2026-06-21 10:51:57.000', 85, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (391, 2, 59.37, '2026-06-21 10:36:42.000', 85, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (392, 1, 46.49, '2026-06-21 18:44:46.000', 86, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (393, 1, 20.51, '2026-06-21 17:27:29.000', 86, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (394, 3, 49.88, '2026-06-21 16:38:32.000', 86, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (395, 1, 20.16, '2026-08-28 11:18:10.000', 87, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (396, 3, 40.97, '2026-08-28 11:05:49.000', 87, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (397, 3, 53.04, '2026-08-28 14:50:03.000', 87, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (398, 1, 127.75, '2026-08-28 13:32:00.000', 87, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (399, 1, 51.36, '2026-08-28 12:17:50.000', 87, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (400, 2, 75.71, '2026-08-28 19:00:53.000', 88, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (401, 1, 20.21, '2026-08-28 17:47:13.000', 88, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (402, 5, 58.29, '2026-08-28 18:13:22.000', 88, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (403, 1, 517.81, '2026-08-28 16:42:08.000', 90, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (404, 1, 48.53, '2026-08-28 16:03:55.000', 90, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (405, 3, 60.50, '2026-08-28 15:39:33.000', 90, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (406, 2, 463.91, '2026-08-28 17:46:19.000', 90, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (407, 1, 36.91, '2026-08-28 15:11:24.000', 90, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (408, 1, 40.68, '2026-08-28 16:53:09.000', 90, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (409, 1, 24.72, '2026-08-28 19:05:01.000', 90, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (410, 1, 131.63, '2026-08-28 16:50:57.000', 90, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (411, 1, 62.87, '2026-08-28 12:33:19.000', 91, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (412, 5, 64.41, '2026-08-28 10:37:20.000', 91, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (413, 1, 61.88, '2026-08-28 19:16:42.000', 92, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (414, 1, 47.49, '2026-08-28 16:43:21.000', 92, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (415, 1, 57.30, '2026-08-28 16:31:22.000', 92, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (416, 3, 63.64, '2026-08-28 17:50:33.000', 92, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (417, 1, 25.95, '2026-08-28 15:00:28.000', 92, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (418, 5, 122.88, '2026-08-28 16:54:04.000', 92, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (419, 5, 113.88, '2026-08-28 17:35:08.000', 92, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (420, 1, 109.50, '2026-08-28 19:09:26.000', 92, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (421, 2, 54.08, '2026-08-29 10:14:54.000', 93, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (422, 1, 59.73, '2026-08-29 11:08:38.000', 93, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (423, 3, 56.21, '2026-08-29 11:37:52.000', 93, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (424, 1, 78.08, '2026-08-29 13:19:57.000', 93, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (425, 5, 67.50, '2026-08-29 14:02:15.000', 93, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (426, 2, 431.79, '2026-08-29 12:29:50.000', 93, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (427, 3, 49.99, '2026-08-29 11:49:52.000', 93, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (428, 5, 50.92, '2026-08-29 11:35:29.000', 93, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (429, 5, 52.03, '2026-08-29 16:11:02.000', 94, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (430, 2, 17.98, '2026-08-29 18:32:30.000', 94, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (431, 5, 44.67, '2026-08-29 16:29:25.000', 94, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (432, 2, 56.12, '2026-08-29 16:27:52.000', 94, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (433, 2, 512.52, '2026-08-29 17:20:59.000', 94, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (434, 1, 23.36, '2026-08-29 15:54:39.000', 94, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (435, 1, 53.72, '2026-08-29 19:17:39.000', 94, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (436, 1, 499.79, '2026-08-29 14:46:34.000', 95, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (437, 1, 38.24, '2026-08-29 10:47:14.000', 95, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (438, 3, 25.77, '2026-08-29 10:37:28.000', 95, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (439, 1, 61.07, '2026-08-29 11:44:30.000', 95, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (440, 2, 21.90, '2026-08-29 13:41:40.000', 95, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (441, 1, 48.84, '2026-08-29 10:03:26.000', 95, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (442, 3, 476.17, '2026-08-29 14:14:14.000', 95, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (443, 1, 485.17, '2026-08-29 15:49:03.000', 96, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (444, 1, 447.88, '2026-08-29 18:56:11.000', 96, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (445, 2, 64.80, '2026-08-29 12:28:37.000', 97, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (446, 3, 443.39, '2026-08-29 14:55:17.000', 97, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (447, 1, 18.25, '2026-08-29 11:40:21.000', 97, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (448, 3, 64.25, '2026-08-29 11:03:15.000', 97, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (449, 2, 72.70, '2026-08-29 13:37:16.000', 97, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (450, 1, 510.04, '2026-08-29 19:38:38.000', 98, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (451, 1, 25.13, '2026-08-29 17:17:26.000', 98, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (452, 1, 105.56, '2026-08-29 17:25:37.000', 98, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (453, 1, 104.45, '2026-08-29 18:12:18.000', 98, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (454, 2, 49.88, '2026-08-29 16:56:51.000', 98, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (455, 1, 23.60, '2026-08-29 15:35:17.000', 98, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (456, 1, 61.53, '2026-08-29 15:25:23.000', 98, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (457, 1, 61.83, '2026-08-29 15:46:54.000', 98, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (458, 1, 63.02, '2026-08-29 18:42:55.000', 98, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (459, 3, 64.93, '2026-08-30 13:06:11.000', 99, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (460, 1, 35.72, '2026-08-30 12:02:05.000', 99, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (461, 3, 47.83, '2026-08-30 13:48:43.000', 99, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (462, 3, 21.53, '2026-08-30 12:59:31.000', 99, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (463, 1, 37.14, '2026-08-30 14:26:54.000', 99, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (464, 2, 448.64, '2026-08-30 14:47:10.000', 99, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (465, 1, 46.25, '2026-08-30 12:41:36.000', 99, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (466, 1, 107.59, '2026-08-30 15:05:05.000', 100, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (467, 3, 15.82, '2026-08-30 19:36:38.000', 100, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (468, 2, 123.66, '2026-08-30 15:52:28.000', 100, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (469, 3, 459.41, '2026-08-30 17:29:50.000', 100, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (470, 3, 45.69, '2026-08-30 16:13:31.000', 102, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (471, 1, 53.41, '2026-08-30 16:06:47.000', 102, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (472, 1, 46.26, '2026-08-30 15:19:24.000', 102, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (473, 3, 115.69, '2026-08-30 12:27:49.000', 103, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (474, 2, 47.63, '2026-08-30 14:24:08.000', 103, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (475, 5, 60.92, '2026-08-30 11:59:06.000', 103, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (476, 1, 21.75, '2026-08-30 12:55:31.000', 103, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (477, 1, 18.52, '2026-08-30 11:58:22.000', 103, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (478, 2, 59.58, '2026-08-30 10:45:26.000', 103, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (479, 1, 20.66, '2026-08-30 10:39:59.000', 103, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (480, 2, 15.63, '2026-08-30 19:48:28.000', 104, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (481, 2, 128.95, '2026-07-10 10:40:08.000', 105, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (482, 1, 110.47, '2026-07-10 14:06:40.000', 105, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (483, 2, 511.84, '2026-07-10 12:45:21.000', 105, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (484, 2, 112.36, '2026-07-10 16:55:04.000', 106, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (485, 1, 48.24, '2026-07-10 17:22:00.000', 106, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (486, 1, 17.12, '2026-07-10 18:08:03.000', 106, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (487, 2, 57.18, '2026-07-10 18:36:53.000', 106, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (488, 5, 37.21, '2026-07-10 19:45:46.000', 106, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (489, 1, 23.46, '2026-07-10 11:38:23.000', 107, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (490, 1, 75.31, '2026-07-10 10:02:05.000', 107, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (491, 1, 23.89, '2026-07-10 12:12:54.000', 107, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (492, 2, 17.82, '2026-07-10 10:38:39.000', 107, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (493, 3, 125.27, '2026-07-10 13:47:03.000', 107, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (494, 1, 55.67, '2026-07-10 12:52:40.000', 107, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (495, 1, 22.44, '2026-07-10 12:14:35.000', 107, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (496, 1, 128.60, '2026-07-10 11:01:57.000', 107, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (497, 1, 16.38, '2026-07-10 16:53:42.000', 108, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (498, 3, 46.84, '2026-07-10 18:47:07.000', 108, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (499, 1, 59.29, '2026-07-10 16:58:45.000', 108, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (500, 1, 124.53, '2026-07-10 18:20:39.000', 108, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (501, 1, 25.86, '2026-07-10 17:00:51.000', 108, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (502, 1, 482.42, '2026-07-10 15:49:11.000', 108, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (503, 1, 61.25, '2026-07-10 15:19:08.000', 108, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (504, 1, 15.45, '2026-07-11 12:42:11.000', 109, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (505, 5, 51.50, '2026-07-11 14:28:45.000', 109, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (506, 5, 100.95, '2026-07-11 11:34:28.000', 109, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (507, 2, 26.84, '2026-07-11 10:11:39.000', 109, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (508, 1, 16.41, '2026-07-11 14:17:09.000', 109, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (509, 2, 446.99, '2026-07-11 19:05:44.000', 110, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (510, 1, 20.46, '2026-07-11 14:46:00.000', 111, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (511, 3, 58.94, '2026-07-11 10:25:48.000', 111, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (512, 1, 21.10, '2026-07-11 14:41:58.000', 111, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (513, 1, 62.10, '2026-07-11 13:03:05.000', 111, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (514, 1, 43.20, '2026-07-11 10:40:40.000', 111, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (515, 1, 24.97, '2026-07-11 19:22:31.000', 112, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (516, 5, 70.58, '2026-07-11 18:08:17.000', 112, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (517, 1, 46.79, '2026-07-12 13:29:32.000', 113, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (518, 1, 63.78, '2026-07-12 10:50:06.000', 113, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (519, 2, 60.00, '2026-07-12 14:18:36.000', 113, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (520, 3, 59.33, '2026-07-12 14:37:29.000', 113, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (521, 1, 113.09, '2026-07-12 18:10:39.000', 114, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (522, 1, 68.05, '2026-07-12 14:06:27.000', 115, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (523, 1, 16.12, '2026-07-12 11:07:07.000', 115, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (524, 2, 115.67, '2026-07-12 13:05:33.000', 115, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (525, 1, 41.59, '2026-07-12 10:37:41.000', 115, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (526, 1, 22.59, '2026-07-12 14:48:17.000', 115, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (527, 1, 115.31, '2026-07-12 12:53:04.000', 115, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (528, 1, 496.47, '2026-07-12 16:45:57.000', 116, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (529, 1, 35.30, '2026-08-07 13:37:59.000', 117, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (530, 1, 60.34, '2026-08-07 12:53:38.000', 117, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (531, 1, 79.58, '2026-08-07 10:53:08.000', 117, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (532, 3, 63.63, '2026-08-07 12:53:43.000', 117, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (533, 3, 101.95, '2026-08-07 12:51:02.000', 117, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (534, 1, 64.57, '2026-08-07 13:19:18.000', 117, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (535, 2, 18.33, '2026-08-07 15:57:39.000', 118, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (536, 1, 58.62, '2026-08-07 18:40:45.000', 118, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (537, 1, 46.02, '2026-08-07 18:09:13.000', 118, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (538, 3, 40.92, '2026-08-07 15:47:05.000', 118, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (539, 1, 37.94, '2026-08-07 18:31:40.000', 118, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (540, 1, 50.25, '2026-08-07 15:00:04.000', 118, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (541, 5, 476.63, '2026-08-07 15:49:23.000', 118, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (542, 3, 100.87, '2026-08-07 11:24:56.000', 119, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (543, 2, 18.83, '2026-08-07 11:17:20.000', 119, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (544, 5, 133.33, '2026-08-07 10:57:58.000', 119, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (545, 2, 53.51, '2026-08-07 10:47:43.000', 119, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (546, 3, 55.64, '2026-08-07 14:28:01.000', 119, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (547, 1, 107.70, '2026-08-07 15:43:50.000', 120, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (548, 1, 440.79, '2026-08-07 15:07:47.000', 120, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (549, 5, 477.61, '2026-08-07 17:31:50.000', 120, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (550, 1, 49.20, '2026-08-07 18:13:43.000', 120, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (551, 1, 41.06, '2026-08-07 19:01:04.000', 120, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (552, 1, 516.23, '2026-08-07 18:52:58.000', 120, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (553, 1, 133.52, '2026-08-07 15:51:30.000', 120, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (554, 5, 424.49, '2026-08-07 18:02:50.000', 120, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (555, 2, 71.31, '2026-08-08 12:11:34.000', 121, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (556, 1, 55.68, '2026-08-08 10:12:30.000', 121, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (557, 1, 17.86, '2026-08-08 13:24:16.000', 121, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (558, 1, 43.53, '2026-08-08 14:33:14.000', 121, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (559, 1, 46.91, '2026-08-08 13:58:23.000', 121, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (560, 1, 64.28, '2026-08-08 13:41:02.000', 121, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (561, 1, 77.06, '2026-08-08 14:06:26.000', 121, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (562, 1, 43.07, '2026-08-08 10:42:15.000', 121, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (563, 2, 65.67, '2026-08-08 12:47:39.000', 121, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (564, 1, 65.00, '2026-08-08 16:05:24.000', 122, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (565, 1, 37.37, '2026-08-08 19:27:25.000', 122, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (566, 1, 48.76, '2026-08-08 15:28:38.000', 122, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (567, 1, 455.83, '2026-08-08 17:52:46.000', 122, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (568, 1, 114.51, '2026-08-08 16:55:59.000', 122, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (569, 2, 414.04, '2026-08-08 18:47:28.000', 122, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (570, 5, 16.48, '2026-08-08 17:00:34.000', 122, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (571, 2, 73.75, '2026-08-08 19:17:51.000', 122, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (572, 2, 76.29, '2026-08-08 11:53:45.000', 123, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (573, 1, 25.11, '2026-08-08 11:18:48.000', 123, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (574, 1, 26.23, '2026-08-09 13:17:58.000', 125, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (575, 2, 18.83, '2026-08-09 10:57:13.000', 125, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (576, 1, 17.87, '2026-08-09 11:47:24.000', 125, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (577, 1, 37.42, '2026-08-09 14:34:13.000', 125, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (578, 2, 17.05, '2026-08-09 12:46:54.000', 125, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (579, 1, 50.00, '2026-08-09 15:55:49.000', 126, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (580, 1, 66.12, '2026-08-09 16:28:42.000', 126, 3, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (581, 1, 21.56, '2026-08-09 16:56:20.000', 126, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (582, 1, 409.16, '2026-08-09 19:39:48.000', 126, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (583, 1, 112.36, '2026-08-09 11:52:47.000', 127, 7, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (584, 1, 36.13, '2026-08-09 14:04:30.000', 127, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (585, 1, 43.67, '2026-08-09 12:15:24.000', 127, 2, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (586, 1, 24.12, '2026-08-09 10:25:46.000', 127, 8, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (587, 1, 76.19, '2026-08-09 19:45:58.000', 128, 1, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (588, 3, 46.48, '2026-08-09 17:56:59.000', 128, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (589, 1, 423.87, '2026-08-09 16:46:54.000', 128, 4, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (590, 2, 60.21, '2026-08-09 17:33:15.000', 128, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (591, 1, 58.53, '2026-08-09 18:44:12.000', 128, 6, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (592, 2, 15.84, '2026-08-09 19:21:42.000', 128, 5, NULL);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (602, 2, 59.00, '2026-11-08 23:32:32.470', 140, 1, 1);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (603, 1, 59.00, '2026-11-08 23:32:54.007', 140, 1, 1);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (604, 1, 59.00, '2026-11-14 16:46:45.503', 140, 1, 1);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (605, 1, 59.00, '2026-11-14 17:00:44.333', 140, 1, 1);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (606, 1, 59.00, '2026-11-14 17:09:32.183', 140, 1, 1);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (607, 1, 59.00, '2026-11-14 19:10:30.267', 140, 1, 1);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (608, 1, 59.00, '2026-11-18 20:45:48.860', 139, 1, 1);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (609, 1, 59.00, '2026-11-18 21:26:43.887', 139, 1, 1);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (610, 1, 59.00, '2026-11-21 14:20:10.050', 139, 1, 1);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (611, 1, 59.00, '2026-11-21 14:26:30.123', 139, 1, 1);
INSERT INTO dbo.[sale] ([sale_id], [quantity], [actual_selling_price], [sale_time], [shift_id], [product_id], [customer_id]) VALUES (612, 1, 59.00, '2026-11-21 14:43:54.877', 139, 1, 1);
SET IDENTITY_INSERT dbo.[sale] OFF;
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.v_category_performance', N'V') IS NOT NULL DROP VIEW dbo.[v_category_performance];
GO
-- @@BATCH@@
/* ---------------------------------------------------------------------
   v_category_performance —— 展会类型 × 商品 交叉表现（UC10）
   --------------------------------------------------------------------- */
CREATE VIEW dbo.v_category_performance
AS
SELECT  e.event_type,
        e.event_id,
        p.product_id,
        p.name                                        AS product_name,
        COUNT(sa.sale_id)                             AS sale_count,
        SUM(sa.quantity)                              AS total_qty,
        SUM(sa.quantity * sa.actual_selling_price)    AS total_revenue,
        SUM(sa.quantity * (sa.actual_selling_price - p.wholesale_cost)) AS gross_profit,
        CAST(AVG(sa.actual_selling_price) AS DECIMAL(10,2))             AS avg_price
FROM dbo.sale sa
JOIN dbo.shift sh ON sh.shift_id = sa.shift_id
JOIN dbo.booth bo ON bo.booth_id = sh.booth_id
JOIN dbo.event e  ON e.event_id = bo.event_id
JOIN dbo.product p ON p.product_id = sa.product_id
GROUP BY e.event_type, e.event_id, p.product_id, p.name;
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.v_commission', N'V') IS NOT NULL DROP VIEW dbo.[v_commission];
GO
-- @@BATCH@@
CREATE VIEW dbo.v_commission
AS
SELECT  e.event_id,
        e.name                    AS event_name,
        sp.salesperson_id,
        (sp.first_name + ' ' + sp.last_name) AS salesperson_name,
        sp.commission_rate,
        COUNT(DISTINCT sh.shift_id)                    AS shift_count,
        ISNULL(SUM(sa.quantity), 0)                    AS total_qty,
        ISNULL(SUM(sa.quantity * sa.actual_selling_price), 0) AS sales_total,
        ISNULL(SUM(sa.quantity * (sa.actual_selling_price - p.wholesale_cost)), 0)
                                                       AS gross_profit,
        CAST(ISNULL(SUM(sa.quantity * sa.actual_selling_price), 0)
             * sp.commission_rate AS DECIMAL(14,2))    AS commission
FROM dbo.event e
JOIN dbo.booth bo       ON bo.event_id = e.event_id
JOIN dbo.shift sh       ON sh.booth_id = bo.booth_id
JOIN dbo.salesperson sp ON sp.salesperson_id = sh.salesperson_id
LEFT JOIN dbo.sale sa   ON sa.shift_id = sh.shift_id
LEFT JOIN dbo.product p ON p.product_id = sa.product_id
GROUP BY e.event_id, e.name, sp.salesperson_id,
         sp.first_name, sp.last_name, sp.commission_rate;
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.v_event_summary', N'V') IS NOT NULL DROP VIEW dbo.[v_event_summary];
GO
-- @@BATCH@@
/* =====================================================================
   [4] 报表聚合视图
       按设计约束（UC08 / UC10）：报表生成主要依赖高效的 SQL JOIN 与
       GROUP BY 聚合视图实现，避免在内存中进行低效的循环计算。
   ===================================================================== */

/* ---------------------------------------------------------------------
   v_event_summary —— 展会全局销售汇总（UC08 步骤 5）
   --------------------------------------------------------------------- */
CREATE VIEW dbo.v_event_summary
AS
SELECT  e.event_id,
        e.name                     AS event_name,
        e.event_type,
        e.status,
        e.start_date,
        e.end_date,
        v.name                     AS venue_name,
        ISNULL(b.booth_count, 0)   AS booth_count,
        ISNULL(s.shift_count, 0)   AS shift_count,
        ISNULL(s.total_qty, 0)     AS total_qty,
        ISNULL(s.total_revenue, 0) AS total_revenue,
        ISNULL(s.total_cost, 0)    AS total_cost,
        ISNULL(s.total_revenue, 0) - ISNULL(s.total_cost, 0) AS gross_profit,
        CAST(CASE WHEN ISNULL(s.total_revenue, 0) = 0 THEN 0
                  ELSE (ISNULL(s.total_revenue, 0) - ISNULL(s.total_cost, 0))
                       / s.total_revenue * 100
             END AS DECIMAL(9,2))  AS gross_margin_pct
FROM dbo.event e
JOIN dbo.venue v ON v.venue_id = e.venue_id
OUTER APPLY (
    SELECT COUNT(*) AS booth_count
    FROM dbo.booth bb WHERE bb.event_id = e.event_id
) b
OUTER APPLY (
    SELECT COUNT(DISTINCT sh.shift_id)                       AS shift_count,
           SUM(sa.quantity)                                  AS total_qty,
           SUM(sa.quantity * sa.actual_selling_price)        AS total_revenue,
           SUM(sa.quantity * p.wholesale_cost)               AS total_cost
    FROM dbo.booth bo
    JOIN dbo.shift sh ON sh.booth_id = bo.booth_id
    LEFT JOIN dbo.sale sa ON sa.shift_id = sh.shift_id
    LEFT JOIN dbo.product p ON p.product_id = sa.product_id
    WHERE bo.event_id = e.event_id
) s;
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.v_shift_sales', N'V') IS NOT NULL DROP VIEW dbo.[v_shift_sales];
GO
-- @@BATCH@@
/* ---------------------------------------------------------------------
   v_shift_sales —— 班次维度销售流水汇总（UC09 查询班次销售流水）
   --------------------------------------------------------------------- */
CREATE VIEW dbo.v_shift_sales
AS
SELECT  sh.shift_id,
        sh.shift_date,
        sh.start_time,
        sh.end_time,
        sh.status,
        sp.salesperson_id,
        sp.last_name + sp.first_name AS salesperson_name,
        sp.commission_rate,
        bo.booth_id,
        bo.location                  AS booth_location,
        e.event_id,
        e.name                       AS event_name,
        COUNT(sa.sale_id)                                  AS sale_count,
        ISNULL(SUM(sa.quantity), 0)                        AS total_qty,
        ISNULL(SUM(sa.quantity * sa.actual_selling_price), 0) AS sales_total,
        CAST(ISNULL(SUM(sa.quantity * sa.actual_selling_price), 0)
             * sp.commission_rate AS DECIMAL(14,2))        AS commission
FROM dbo.shift sh
JOIN dbo.salesperson sp ON sp.salesperson_id = sh.salesperson_id
JOIN dbo.booth bo       ON bo.booth_id = sh.booth_id
JOIN dbo.event e        ON e.event_id = bo.event_id
LEFT JOIN dbo.sale sa   ON sa.shift_id = sh.shift_id
GROUP BY sh.shift_id, sh.shift_date, sh.start_time, sh.end_time, sh.status,
         sp.salesperson_id, sp.last_name, sp.first_name, sp.commission_rate,
         bo.booth_id, bo.location, e.event_id, e.name;
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.trg_sale_price_guard', N'TR') IS NOT NULL DROP TRIGGER dbo.[trg_sale_price_guard];
GO
-- @@BATCH@@
/* =====================================================================
   [3] 业务规则触发器
       7 条业务规则中，BR-03 / BR-04 / BR-06 / BR-07(a) 已由外键与 CHECK
       约束覆盖；下面三个触发器负责跨表才能判定的 BR-01 / BR-02 / BR-07(b)。
   ===================================================================== */

/* ---------------------------------------------------------------------
   BR-01 定价红线规则：
   任何销售记录的实际成交单价不得低于该商品的最低售价。
        ∀ s ∈ Sale, s.ActualSellingPrice >= s.Product.MinSellingPrice
   违规处置：回滚事务 + 抛出严重级 16 错误，交易被强制拦截。
   --------------------------------------------------------------------- */
CREATE TRIGGER dbo.trg_sale_price_guard
ON dbo.sale
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.product p ON p.product_id = i.product_id
        WHERE i.actual_selling_price < p.min_selling_price
    )
    BEGIN
        ROLLBACK TRANSACTION;
        RAISERROR (N'BR-01 违规：实际成交单价低于该商品最低限价，交易已被系统拦截。', 16, 1);
        RETURN;
    END
END;
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.trg_shift_date_guard', N'TR') IS NOT NULL DROP TRIGGER dbo.[trg_shift_date_guard];
GO
-- @@BATCH@@
/* ---------------------------------------------------------------------
   BR-07(b) 班次时间合法性规则：
   班次日期必须处于所属展会（经 Booth 归属的 Event）的起止日期范围之内。
        S.Date ∈ [E.StartDate, E.EndDate]
   --------------------------------------------------------------------- */
CREATE TRIGGER dbo.trg_shift_date_guard
ON dbo.shift
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.booth b ON b.booth_id = i.booth_id
        JOIN dbo.event e ON e.event_id = b.event_id
        WHERE i.shift_date < e.start_date
           OR i.shift_date > e.end_date
    )
    BEGIN
        ROLLBACK TRANSACTION;
        RAISERROR (N'BR-07 违规：排班日期不在所属展会的举办日期区间内。', 16, 1);
        RETURN;
    END
END;
GO
-- @@BATCH@@
IF OBJECT_ID(N'dbo.trg_shift_overlap_guard', N'TR') IS NOT NULL DROP TRIGGER dbo.[trg_shift_overlap_guard];
GO
-- @@BATCH@@
/* ---------------------------------------------------------------------
   BR-02 排班时空互斥规则：
   同一名销售顾问在存在重叠的时间段内，严禁被排入两个不同的班次。
        Overlap(S1, S2) ∧ S1.Rep = S2.Rep  ⟹  Conflict
   --------------------------------------------------------------------- */
CREATE TRIGGER dbo.trg_shift_overlap_guard
ON dbo.shift
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN dbo.shift s
             ON  s.salesperson_id = i.salesperson_id
             AND s.shift_id       <> i.shift_id
             AND s.shift_date      = i.shift_date
             AND s.start_time      < i.end_time
             AND s.end_time        > i.start_time
    )
    BEGIN
        ROLLBACK TRANSACTION;
        RAISERROR (N'BR-02 违规：该销售顾问在所选时间段内已存在重叠排班，排班被拒绝。', 16, 1);
        RETURN;
    END
END;
GO
-- @@BATCH@@