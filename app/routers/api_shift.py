# -*- coding: utf-8 -*-
"""
Foxcore Retail 排班调度 RESTful API 路由模块 (UC06)
"""
from typing import Optional
from datetime import date
from fastapi import APIRouter, HTTPException, Query
from app.models import ApiResponse, ShiftCreate, ShiftUpdate
from app.services.shift_service import ShiftService

router = APIRouter(prefix="/api/shifts", tags=["排班调度管理 (Shift Scheduling)"])

@router.get("", response_model=ApiResponse)
def list_shifts(
    event_id: Optional[int] = None,
    salesperson_id: Optional[int] = None,
    shift_date: Optional[date] = None,
    status: Optional[str] = None
):
    try:
        data = ShiftService.list_all(
            event_id=event_id,
            salesperson_id=salesperson_id,
            shift_date=shift_date,
            status=status
        )
        return ApiResponse(data=data)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/{shift_id}", response_model=ApiResponse)
def get_shift(shift_id: int):
    data = ShiftService.get_by_id(shift_id)
    if not data:
        raise HTTPException(status_code=404, detail="班次未找到")
    return ApiResponse(data=data)

@router.post("", response_model=ApiResponse)
def dispatch_shift(dto: ShiftCreate):
    try:
        sid = ShiftService.dispatch_shift(dto)
        return ApiResponse(message="排班调度成功", data={"shift_id": sid})
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except RuntimeError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.put("/{shift_id}", response_model=ApiResponse)
def update_shift(shift_id: int, dto: ShiftUpdate):
    try:
        ok = ShiftService.update_shift(shift_id, dto)
        return ApiResponse(message="班次更新成功" if ok else "无变更内容")
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except RuntimeError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.patch("/{shift_id}/status", response_model=ApiResponse)
def update_shift_status(shift_id: int, status: str = Query(..., description="目标状态: Assigned/Active/Closed/Audited")):
    try:
        ok = ShiftService.update_status(shift_id, status)
        return ApiResponse(message=f"班次状态已流转为 '{status}'" if ok else "状态变更失败")
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.delete("/{shift_id}", response_model=ApiResponse)
def delete_shift(shift_id: int):
    try:
        ok = ShiftService.delete(shift_id)
        return ApiResponse(message="班次删除成功" if ok else "删除未生效")
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
