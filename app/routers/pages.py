# -*- coding: utf-8 -*-
"""
Foxcore Retail Web 前端页面渲染路由模块
基于 Jinja2 模板引擎提供完整、直观、高可用的人机交互控制台
严格执行管理人员身份会话权限拦截，保护后台业务操作安全
"""
import json
from pathlib import Path
from typing import Optional
from fastapi import APIRouter, Request, Query
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.templating import Jinja2Templates

from app.services.master_service import (
    VenueService, EventService, BoothService, ProductService, SalespersonService, VALID_EVENT_TYPES
)
from app.services.shift_service import ShiftService
from app.services.sale_service import SaleService
from app.services.reconcile_service import ReconcileService
from app.services.analytics_service import AnalyticsService
from app.services.auth_service import CustomerAuthService

BASE_DIR = Path(__file__).resolve().parent.parent
templates = Jinja2Templates(directory=str(BASE_DIR / "templates"))

router = APIRouter(tags=["Web 控制台页面"])

def get_current_admin(request: Request) -> Optional[dict]:
    """获取当前登录的管理人员会话，若未登录则返回 None"""
    return request.session.get("admin_user")

def require_admin(request: Request, allowed_roles: Optional[list] = None):
    """管理权限守卫，未登录则抛出重定向；角色不符时拦截并返回友好 403 页面"""
    admin = get_current_admin(request)
    if not admin:
        return RedirectResponse(url=f"/admin/login?next={request.url.path}", status_code=302)
    if allowed_roles and admin.get("role") not in allowed_roles:
        return templates.TemplateResponse(
            request=request,
            name="error_403.html",
            context={
                "admin_user": admin,
                "active_page": "dashboard",
                "message": f"权限受限：当前登录角色 [{admin.get('role')} - {admin.get('full_name')}] 暂未开通该模块的访问权限。该模块仅对 {', '.join(allowed_roles)} 开放。",
                "back_url": "/dashboard"
            },
            status_code=403
        )
    return None

# 0. 首页入口：智能分流到双门户选择页或相应控制台
@router.get("/", response_class=HTMLResponse)
def root_index(request: Request):
    admin = get_current_admin(request)
    if admin:
        return page_dashboard(request)
    customer = request.session.get("customer_user")
    if customer:
        return RedirectResponse(url="/customer", status_code=302)
    # 默认重定向至双门户选择页
    return RedirectResponse(url="/portal", status_code=302)

# 1. 运营驾驶舱 (需管理人员登录)
@router.get("/dashboard", response_class=HTMLResponse)
def page_dashboard(request: Request):
    guard = require_admin(request)
    if guard: return guard

    admin = get_current_admin(request)
    kpis = AnalyticsService.get_dashboard_kpis()
    events = EventService.list_all()
    recent_sales = SaleService.list_sales(limit=10)
    return templates.TemplateResponse(
        request=request,
        name="index.html",
        context={
            "admin_user": admin,
            "active_page": "dashboard",
            "kpis": kpis,
            "events": events,
            "recent_sales": recent_sales
        }
    )

# 2. 承办场馆
@router.get("/venues", response_class=HTMLResponse)
def page_venues(request: Request):
    guard = require_admin(request, allowed_roles=["Admin", "Manager"])
    if guard: return guard

    admin = get_current_admin(request)
    venues = VenueService.list_all()
    return templates.TemplateResponse(
        request=request,
        name="venues.html",
        context={
            "admin_user": admin,
            "active_page": "venues",
            "venues": venues
        }
    )

# 3. 展会活动
@router.get("/events", response_class=HTMLResponse)
def page_events(request: Request):
    guard = require_admin(request)
    if guard: return guard

    admin = get_current_admin(request)
    events = EventService.list_all()
    venues = VenueService.list_all()
    return templates.TemplateResponse(
        request=request,
        name="events.html",
        context={
            "admin_user": admin,
            "active_page": "events",
            "events": events,
            "venues": venues
        }
    )

# 4. 物理展位
@router.get("/booths", response_class=HTMLResponse)
def page_booths(request: Request, event_id: Optional[int] = None):
    guard = require_admin(request, allowed_roles=["Admin", "Manager"])
    if guard: return guard

    admin = get_current_admin(request)
    booths = BoothService.list_all(event_id=event_id)
    events = EventService.list_all()
    return templates.TemplateResponse(
        request=request,
        name="booths.html",
        context={
            "admin_user": admin,
            "active_page": "booths",
            "booths": booths,
            "events": events,
            "selected_event_id": event_id
        }
    )

# 5. 商品档案与限价字典
@router.get("/products", response_class=HTMLResponse)
def page_products(request: Request):
    guard = require_admin(request)
    if guard: return guard

    admin = get_current_admin(request)
    products = ProductService.list_all()
    return templates.TemplateResponse(
        request=request,
        name="products.html",
        context={
            "admin_user": admin,
            "active_page": "products",
            "products": products
        }
    )

# 6. 销售顾问团队
@router.get("/salespersons", response_class=HTMLResponse)
def page_salespersons(request: Request):
    guard = require_admin(request, allowed_roles=["Admin", "Manager"])
    if guard: return guard

    admin = get_current_admin(request)
    salespersons = SalespersonService.list_all()
    return templates.TemplateResponse(
        request=request,
        name="salespersons.html",
        context={
            "admin_user": admin,
            "active_page": "salespersons",
            "salespersons": salespersons
        }
    )

# 6.2 注册客户管理
@router.get("/customers", response_class=HTMLResponse)
def page_customers(request: Request):
    guard = require_admin(request, allowed_roles=["Admin", "Manager"])
    if guard: return guard

    admin = get_current_admin(request)
    customers = CustomerAuthService.list_all()
    return templates.TemplateResponse(
        request=request,
        name="customers.html",
        context={
            "admin_user": admin,
            "active_page": "customers",
            "customers": customers
        }
    )

# 7. 排班调度
@router.get("/shifts", response_class=HTMLResponse)
def page_shifts(
    request: Request,
    event_id: Optional[int] = None,
    salesperson_id: Optional[int] = None
):
    guard = require_admin(request)
    if guard: return guard

    admin = get_current_admin(request)
    shifts = ShiftService.list_all(event_id=event_id, salesperson_id=salesperson_id)
    events = EventService.list_all()
    salespersons = SalespersonService.list_all()
    booths = BoothService.list_all()
    return templates.TemplateResponse(
        request=request,
        name="shifts.html",
        context={
            "admin_user": admin,
            "active_page": "shifts",
            "shifts": shifts,
            "events": events,
            "salespersons": salespersons,
            "booths_json": json.dumps(booths)
        }
    )

# 8. 现场极速开单 POS
@router.get("/pos", response_class=HTMLResponse)
def page_pos(request: Request):
    guard = require_admin(request, allowed_roles=["Admin", "Staff"])
    if guard: return guard

    admin = get_current_admin(request)
    all_shifts = ShiftService.list_all()
    active_shifts = [s for s in all_shifts if s['status'] in ('Assigned', 'Active')]
    products = ProductService.list_all()
    return templates.TemplateResponse(
        request=request,
        name="pos.html",
        context={
            "admin_user": admin,
            "active_page": "pos",
            "shifts": active_shifts,
            "products": products
        }
    )

# 9. 班次个人流水查验
@router.get("/ledger", response_class=HTMLResponse)
def page_ledger(request: Request, shift_id: Optional[int] = None):
    guard = require_admin(request, allowed_roles=["Admin", "Staff"])
    if guard: return guard

    admin = get_current_admin(request)
    all_shifts = ShiftService.list_all()
    selected_id = shift_id or (all_shifts[0]['shift_id'] if all_shifts else None)
    ledger = None
    if selected_id:
        try:
            ledger = SaleService.get_shift_personal_ledger(selected_id)
        except Exception:
            ledger = None

    return templates.TemplateResponse(
        request=request,
        name="ledger.html",
        context={
            "admin_user": admin,
            "active_page": "ledger",
            "shifts": all_shifts,
            "selected_shift_id": selected_id,
            "ledger": ledger
        }
    )

# 10. 展后核算与审计锁定
@router.get("/settlement", response_class=HTMLResponse)
def page_settlement(request: Request, event_id: Optional[int] = None):
    guard = require_admin(request, allowed_roles=["Admin", "Manager"])
    if guard: return guard

    admin = get_current_admin(request)
    events = EventService.list_all()
    selected_id = event_id or (events[0]['event_id'] if events else None)
    detail = None
    if selected_id:
        try:
            detail = ReconcileService.calculate_event_settlement(selected_id)
        except Exception:
            detail = None

    return templates.TemplateResponse(
        request=request,
        name="settlement.html",
        context={
            "admin_user": admin,
            "active_page": "settlement",
            "events": events,
            "selected_event_id": selected_id,
            "detail": detail
        }
    )

# 11. 7 大场景商品交叉多维分析
@router.get("/analytics", response_class=HTMLResponse)
def page_analytics(request: Request):
    guard = require_admin(request, allowed_roles=["Admin", "Manager"])
    if guard: return guard

    admin = get_current_admin(request)
    matrix_data = AnalyticsService.get_cross_tab_matrix()
    
    # 按场景销售总额降序排列，使宏观效能排行 (Performance Leaderboard) 具备真实排行意义
    sorted_scenes = sorted(
        VALID_EVENT_TYPES,
        key=lambda t: matrix_data.get('scene_summary', {}).get(t, {}).get('revenue', 0.0),
        reverse=True
    )

    return templates.TemplateResponse(
        request=request,
        name="analytics.html",
        context={
            "admin_user": admin,
            "active_page": "analytics",
            "event_types": VALID_EVENT_TYPES,
            "sorted_event_types": sorted_scenes,
            "matrix_data": matrix_data
        }
    )
