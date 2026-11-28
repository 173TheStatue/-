# -*- coding: utf-8 -*-
"""
Foxcore Retail 主数据管理 RESTful API 路由模块
提供场馆、展会、展位、商品档案与销售顾问档案的标准化端点
"""
from typing import Optional
from fastapi import APIRouter, HTTPException, Query
from app.models import (
    ApiResponse,
    VenueCreate, VenueUpdate,
    EventCreate, EventUpdate,
    BoothCreate, BoothUpdate,
    ProductCreate, ProductUpdate,
    SalespersonCreate, SalespersonUpdate
)
from app.services.master_service import (
    VenueService, EventService, BoothService, ProductService, SalespersonService
)

router = APIRouter(prefix="/api/master", tags=["主数据管理 (Master Data)"])

# ----------------- 场馆 (Venue) -----------------
@router.get("/venues", response_model=ApiResponse)
def list_venues():
    try:
        data = VenueService.list_all()
        return ApiResponse(data=data)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/venues/{venue_id}", response_model=ApiResponse)
def get_venue(venue_id: int):
    data = VenueService.get_by_id(venue_id)
    if not data:
        raise HTTPException(status_code=404, detail="场馆未找到")
    return ApiResponse(data=data)

@router.post("/venues", response_model=ApiResponse)
def create_venue(dto: VenueCreate):
    try:
        vid = VenueService.create(dto)
        return ApiResponse(message="场馆创建成功", data={"venue_id": vid})
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.put("/venues/{venue_id}", response_model=ApiResponse)
def update_venue(venue_id: int, dto: VenueUpdate):
    try:
        ok = VenueService.update(venue_id, dto)
        return ApiResponse(message="场馆更新成功" if ok else "无变更内容")
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.delete("/venues/{venue_id}", response_model=ApiResponse)
def delete_venue(venue_id: int):
    try:
        ok = VenueService.delete(venue_id)
        return ApiResponse(message="场馆删除成功" if ok else "删除未生效")
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ----------------- 展会活动 (Event) -----------------
@router.get("/events", response_model=ApiResponse)
def list_events(status: Optional[str] = None, event_type: Optional[str] = None):
    try:
        data = EventService.list_all(status=status, event_type=event_type)
        return ApiResponse(data=data)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/events/{event_id}", response_model=ApiResponse)
def get_event(event_id: int):
    data = EventService.get_by_id(event_id)
    if not data:
        raise HTTPException(status_code=404, detail="展会未找到")
    return ApiResponse(data=data)

@router.post("/events", response_model=ApiResponse)
def create_event(dto: EventCreate):
    try:
        eid = EventService.create(dto)
        return ApiResponse(message="展会创建成功", data={"event_id": eid})
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.put("/events/{event_id}", response_model=ApiResponse)
def update_event(event_id: int, dto: EventUpdate):
    try:
        ok = EventService.update(event_id, dto)
        return ApiResponse(message="展会更新成功" if ok else "无变更内容")
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.delete("/events/{event_id}", response_model=ApiResponse)
def delete_event(event_id: int):
    try:
        ok = EventService.delete(event_id)
        return ApiResponse(message="展会删除成功" if ok else "删除未生效")
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ----------------- 展位 (Booth) -----------------
@router.get("/booths", response_model=ApiResponse)
def list_booths(event_id: Optional[int] = None):
    try:
        data = BoothService.list_all(event_id=event_id)
        return ApiResponse(data=data)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/booths/{booth_id}", response_model=ApiResponse)
def get_booth(booth_id: int):
    data = BoothService.get_by_id(booth_id)
    if not data:
        raise HTTPException(status_code=404, detail="展位未找到")
    return ApiResponse(data=data)

@router.post("/booths", response_model=ApiResponse)
def create_booth(dto: BoothCreate):
    try:
        bid = BoothService.create(dto)
        return ApiResponse(message="展位创建成功", data={"booth_id": bid})
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.put("/booths/{booth_id}", response_model=ApiResponse)
def update_booth(booth_id: int, dto: BoothUpdate):
    try:
        ok = BoothService.update(booth_id, dto)
        return ApiResponse(message="展位更新成功" if ok else "无变更内容")
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.delete("/booths/{booth_id}", response_model=ApiResponse)
def delete_booth(booth_id: int):
    try:
        ok = BoothService.delete(booth_id)
        return ApiResponse(message="展位删除成功" if ok else "删除未生效")
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ----------------- 商品档案 (Product) -----------------
@router.get("/products", response_model=ApiResponse)
def list_products():
    try:
        data = ProductService.list_all()
        return ApiResponse(data=data)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/products/{product_id}", response_model=ApiResponse)
def get_product(product_id: int):
    data = ProductService.get_by_id(product_id)
    if not data:
        raise HTTPException(status_code=404, detail="商品未找到")
    return ApiResponse(data=data)

@router.post("/products", response_model=ApiResponse)
def create_product(dto: ProductCreate):
    try:
        pid = ProductService.create(dto)
        return ApiResponse(message="商品档案创建成功", data={"product_id": pid})
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.put("/products/{product_id}", response_model=ApiResponse)
def update_product(product_id: int, dto: ProductUpdate):
    try:
        ok = ProductService.update(product_id, dto)
        return ApiResponse(message="商品档案更新成功" if ok else "无变更内容")
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.delete("/products/{product_id}", response_model=ApiResponse)
def delete_product(product_id: int):
    try:
        ok = ProductService.delete(product_id)
        return ApiResponse(message="商品删除成功" if ok else "删除未生效")
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# ----------------- 销售顾问 (Salesperson) -----------------
@router.get("/salespersons", response_model=ApiResponse)
def list_salespersons():
    try:
        data = SalespersonService.list_all()
        return ApiResponse(data=data)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/salespersons/{salesperson_id}", response_model=ApiResponse)
def get_salesperson(salesperson_id: int):
    data = SalespersonService.get_by_id(salesperson_id)
    if not data:
        raise HTTPException(status_code=404, detail="销售顾问未找到")
    return ApiResponse(data=data)

@router.post("/salespersons", response_model=ApiResponse)
def create_salesperson(dto: SalespersonCreate):
    try:
        sp_id = SalespersonService.create(dto)
        return ApiResponse(message="销售顾问档案创建成功", data={"salesperson_id": sp_id})
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.put("/salespersons/{salesperson_id}", response_model=ApiResponse)
def update_salesperson(salesperson_id: int, dto: SalespersonUpdate):
    try:
        ok = SalespersonService.update(salesperson_id, dto)
        return ApiResponse(message="销售顾问档案更新成功" if ok else "无变更内容")
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.delete("/salespersons/{salesperson_id}", response_model=ApiResponse)
def delete_salesperson(salesperson_id: int):
    try:
        ok = SalespersonService.delete(salesperson_id)
        return ApiResponse(message="销售顾问删除成功" if ok else "删除未生效")
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
