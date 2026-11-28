# -*- coding: utf-8 -*-
"""
Foxcore Retail 展后财务核算与佣金对账 RESTful API 路由模块 (UC08)
"""
from fastapi import APIRouter, HTTPException
from app.models import ApiResponse, EventReconcileRequest
from app.services.reconcile_service import ReconcileService

router = APIRouter(prefix="/api/reconcile", tags=["展后财务核算 (Reconciliation & Audit)"])

@router.get("/overview", response_model=ApiResponse)
def get_reconciliation_overview():
    """获取所有展会的核算结算概况"""
    try:
        data = ReconcileService.get_events_settlement_overview()
        return ApiResponse(data=data)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/events/{event_id}", response_model=ApiResponse)
def get_event_settlement_detail(event_id: int):
    """
    UC08: 获取单场展会对账详情 (包含销售汇总、毛利、各销售顾问应发佣金与班次列表)
    """
    try:
        data = ReconcileService.calculate_event_settlement(event_id)
        return ApiResponse(data=data)
    except ValueError as e:
        raise HTTPException(status_code=404, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.post("/events/{event_id}/lock", response_model=ApiResponse)
def audit_and_lock_event(event_id: int, req: EventReconcileRequest):
    """
    UC08: 确认对账无误，执行展会与班次审计锁定
    """
    try:
        res = ReconcileService.audit_and_lock_event(event_id, operator=req.operator)
        return ApiResponse(message=res["message"], data=res)
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
