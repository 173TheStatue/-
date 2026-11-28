# -*- coding: utf-8 -*-
"""
Foxcore Retail 数据模型与请求/响应 DTO 规范 (Pydantic Models)
严格对应系统分析与设计报告中的 BCE 实体属性与接口契约
"""
from typing import Optional, List, Any
from pydantic import BaseModel, Field
from datetime import date, time, datetime

# ----------------- 通用响应模型 -----------------
class ApiResponse(BaseModel):
    success: bool = True
    message: str = "操作成功"
    data: Optional[Any] = None

# ----------------- 场馆 (Venue) -----------------
class VenueBase(BaseModel):
    name: str = Field(..., max_length=100, description="场馆名称")
    address: str = Field(..., max_length=255, description="详细地址")
    description: Optional[str] = Field(None, description="场馆设施与停车布展指引")

class VenueCreate(VenueBase):
    pass

class VenueUpdate(BaseModel):
    name: Optional[str] = Field(None, max_length=100)
    address: Optional[str] = Field(None, max_length=255)
    description: Optional[str] = None

# ----------------- 展会活动 (Event) -----------------
class EventBase(BaseModel):
    name: str = Field(..., max_length=100, description="展会名称")
    event_type: str = Field(..., description="7大展会场景枚举类型")
    start_date: date = Field(..., description="展会开幕日期")
    end_date: date = Field(..., description="展会闭幕日期")
    description: Optional[str] = Field(None, description="展会概况与客流特征")
    venue_id: int = Field(..., description="承办场馆编号")
    status: str = Field("Planned", description="展会状态: Planned/Scheduled/InProgress/Closed/Reconciling/Reconciled/Archived")

class EventCreate(EventBase):
    pass

class EventUpdate(BaseModel):
    name: Optional[str] = None
    event_type: Optional[str] = None
    start_date: Optional[date] = None
    end_date: Optional[date] = None
    description: Optional[str] = None
    venue_id: Optional[int] = None
    status: Optional[str] = None

# ----------------- 展位 (Booth) -----------------
class BoothBase(BaseModel):
    location: str = Field(..., max_length=50, description="物理展位编号，如 Row S / S11")
    event_id: int = Field(..., description="所属展会编号")

class BoothCreate(BoothBase):
    pass

class BoothUpdate(BaseModel):
    location: Optional[str] = None
    event_id: Optional[int] = None

# ----------------- 商品档案 (Product) -----------------
class ProductBase(BaseModel):
    name: str = Field(..., max_length=100, description="商品品名及型号")
    description: Optional[str] = Field(None, description="商品规格与卖点描述")
    wholesale_cost: float = Field(..., gt=0, description="批发采购成本 (必须 > 0)")
    min_selling_price: float = Field(..., gt=0, description="最低允许售价保护红线 (必须 > 成本)")

class ProductCreate(ProductBase):
    pass

class ProductUpdate(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
    wholesale_cost: Optional[float] = None
    min_selling_price: Optional[float] = None

# ----------------- 销售顾问档案 (Salesperson) -----------------
class SalespersonBase(BaseModel):
    first_name: str = Field(..., max_length=50, description="名")
    last_name: str = Field(..., max_length=50, description="姓")
    phone: Optional[str] = Field(None, max_length=20, description="联系电话")
    address: Optional[str] = Field(None, max_length=255, description="住址")
    commission_rate: float = Field(0.10, ge=0.0, le=1.0, description="核准提成率 (0.00 ~ 1.00)")

class SalespersonCreate(SalespersonBase):
    pass

class SalespersonUpdate(BaseModel):
    first_name: Optional[str] = None
    last_name: Optional[str] = None
    phone: Optional[str] = None
    address: Optional[str] = None
    commission_rate: Optional[float] = None

# ----------------- 工作班次排班 (Shift) -----------------
class ShiftBase(BaseModel):
    shift_date: date = Field(..., description="排班日期")
    start_time: str = Field(..., description="开始时间，如 10:00:00")
    end_time: str = Field(..., description="结束时间，如 15:00:00")
    salesperson_id: int = Field(..., description="指派销售人员编号")
    booth_id: int = Field(..., description="指派展位编号")
    status: str = Field("Assigned", description="班次状态: Assigned/Active/Closed/Audited")

class ShiftCreate(ShiftBase):
    pass

class ShiftUpdate(BaseModel):
    shift_date: Optional[date] = None
    start_time: Optional[str] = None
    end_time: Optional[str] = None
    salesperson_id: Optional[int] = None
    booth_id: Optional[int] = None
    status: Optional[str] = None

# ----------------- 销售开单与验价 (Sale) -----------------
class PriceValidateRequest(BaseModel):
    product_id: int = Field(..., description="商品编号")
    proposed_price: float = Field(..., description="现场拟定成交单价")

class PriceValidateResponse(BaseModel):
    valid: bool
    product_id: int
    product_name: str
    proposed_price: float
    min_selling_price: float
    wholesale_cost: float
    message: str

class SaleCreate(BaseModel):
    shift_id: int = Field(..., description="所属班次编号")
    product_id: int = Field(..., description="成交商品编号")
    quantity: int = Field(1, ge=1, le=999, description="售出件数 (1~999)")
    actual_selling_price: float = Field(..., gt=0, description="实际成交单价 (不得低于最低限价)")
    sale_time: Optional[datetime] = Field(None, description="成交发生时间戳 (可选，默认系统当前时间)")

# ----------------- 展后核算结算 (Reconciliation) -----------------
class EventReconcileRequest(BaseModel):
    operator: str = Field("Mitchell Fox", description="对账操作责任人")
    remarks: Optional[str] = Field(None, description="核算备注说明")
