# -*- coding: utf-8 -*-
"""
Foxcore Retail 现场销售开单与流水查验 RESTful API 路由模块 (UC07 & UC09)
"""
from typing import Optional
from fastapi import APIRouter, HTTPException, Query
from app.models import ApiResponse, SaleCreate, PriceValidateRequest, PriceValidateResponse
from app.services.sale_service import SaleService

router = APIRouter(prefix="/api/sales", tags=["现场销售开单 (Sale Transactions)"])

@router.post("/validate-price", response_model=ApiResponse)
def validate_price(req: PriceValidateRequest):
    """
    事前价格拦截校验接口 (BR-01)
    """
    res = SaleService.pre_validate_price(req.product_id, req.proposed_price)
    return ApiResponse(
        success=res.valid,
        message=res.message,
        data=res.model_dump()
    )

@router.post("", response_model=ApiResponse)
def create_sale(dto: SaleCreate):
    """
    现场销售出单落盘接口 (UC07)
    """
    try:
        receipt = SaleService.create_sale(dto)
        return ApiResponse(
            message=f"出单成功！销售流水号 #{receipt['sale_id']}",
            data=receipt
        )
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except RuntimeError as e:
        # SQL Server 触发器抛出的错误 (如 BR-01)
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("", response_model=ApiResponse)
def list_sales(
    shift_id: Optional[int] = None,
    event_id: Optional[int] = None,
    limit: int = Query(100, ge=1, le=1000)
):
    try:
        data = SaleService.list_sales(shift_id=shift_id, event_id=event_id, limit=limit)
        return ApiResponse(data=data)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/shift/{shift_id}/ledger", response_model=ApiResponse)
def get_shift_sales_ledger(shift_id: int):
    """
    UC09 销售顾问班次个人流水查验接口
    """
    try:
        data = SaleService.get_shift_personal_ledger(shift_id)
        return ApiResponse(data=data)
    except ValueError as e:
        raise HTTPException(status_code=404, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
