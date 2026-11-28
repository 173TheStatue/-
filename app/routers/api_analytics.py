# -*- coding: utf-8 -*-
"""
Foxcore Retail 经营多维分析与智能决策 RESTful API 路由模块 (UC10)
"""
from typing import Optional
from fastapi import APIRouter, HTTPException, Query
from app.models import ApiResponse
from app.services.analytics_service import AnalyticsService

router = APIRouter(prefix="/api/analytics", tags=["多维决策分析 (BI Analytics)"])

@router.get("/kpis", response_model=ApiResponse)
def get_kpis():
    """获取管理驾驶舱核心量化指标"""
    try:
        data = AnalyticsService.get_dashboard_kpis()
        return ApiResponse(data=data)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/category-performance", response_model=ApiResponse)
def get_category_performance(
    event_type: Optional[str] = None,
    product_id: Optional[int] = None
):
    """
    UC10: 7 大展会场景 × 商品品类交叉效能明细
    """
    try:
        data = AnalyticsService.get_category_performance(event_type=event_type, product_id=product_id)
        return ApiResponse(data=data)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/cross-matrix", response_model=ApiResponse)
def get_cross_matrix():
    """
    UC10: 场景 × 商品品类全景透视立方体矩阵
    """
    try:
        data = AnalyticsService.get_cross_tab_matrix()
        return ApiResponse(data=data)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
