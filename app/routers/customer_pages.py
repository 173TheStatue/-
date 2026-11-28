# -*- coding: utf-8 -*-
"""
Foxcore Retail 客户专属商城与展位导览页面控制器 (Customer Portal)
为普通消费者与展会观众提供：
1. 快闪巡回展会与展位导览浏览
2. 创意商品目录浏览与在线选购
3. 购物车与现场自提极速结算
4. 客户个人订单与电子出单小票查验
5. 个人资料维护
"""
import json
from pathlib import Path
from typing import Optional
from fastapi import APIRouter, Request, Form
from fastapi.responses import HTMLResponse, RedirectResponse, JSONResponse
from fastapi.templating import Jinja2Templates

from app.services.customer_service import CustomerService
from app.services.auth_service import CustomerAuthService

BASE_DIR = Path(__file__).resolve().parent.parent
templates = Jinja2Templates(directory=str(BASE_DIR / "templates"))

router = APIRouter(prefix="/customer", tags=["客户专属门户页面"])

def require_customer(request: Request):
    """辅助方法：校验客户登录态"""
    cust = request.session.get("customer_user")
    return cust

# 1. 客户门户主页
@router.get("", response_class=HTMLResponse)
@router.get("/", response_class=HTMLResponse)
def customer_home(request: Request):
    cust = request.session.get("customer_user")
    events = CustomerService.get_public_events()
    products = CustomerService.get_public_products()
    return templates.TemplateResponse(
        request=request,
        name="customer/home.html",
        context={
            "customer_user": cust,
            "events": events[:4],
            "products": products[:6]
        }
    )

# 2. 展会活动与展位导览
@router.get("/events", response_class=HTMLResponse)
def customer_events(request: Request):
    cust = request.session.get("customer_user")
    events = CustomerService.get_public_events()
    return templates.TemplateResponse(
        request=request,
        name="customer/events.html",
        context={
            "customer_user": cust,
            "events": events
        }
    )

# 3. 创意在售商品目录
@router.get("/products", response_class=HTMLResponse)
def customer_products(request: Request):
    cust = request.session.get("customer_user")
    products = CustomerService.get_public_products()
    return templates.TemplateResponse(
        request=request,
        name="customer/products.html",
        context={
            "customer_user": cust,
            "products": products
        }
    )

# 4. 客户购物车
@router.get("/cart", response_class=HTMLResponse)
def customer_cart(request: Request):
    cust = request.session.get("customer_user")
    events = CustomerService.get_public_events()
    return templates.TemplateResponse(
        request=request,
        name="customer/cart.html",
        context={
            "customer_user": cust,
            "events": events
        }
    )

# 5. 客户下单结算 API (POST)
@router.post("/checkout")
async def customer_checkout(request: Request):
    cust = request.session.get("customer_user")
    if not cust:
        return JSONResponse(status_code=401, content={"success": False, "message": "请先登录客户账号再进行结算"})

    try:
        data = await request.json()
        items = data.get("items", [])
        booth_id = data.get("booth_id")
        if not items:
            return JSONResponse(status_code=400, content={"success": False, "message": "购物车内无商品"})

        receipt = CustomerService.place_order(
            customer_id=cust["customer_id"],
            items=items,
            booth_id=int(booth_id) if booth_id else None
        )
        return JSONResponse(content={"success": True, "message": "下单成功！已生成电子自提小票凭证", "data": receipt})
    except Exception as e:
        return JSONResponse(status_code=400, content={"success": False, "message": str(e)})

# 6. 我的订单与电子小票历史
@router.get("/orders", response_class=HTMLResponse)
def customer_orders(request: Request):
    cust = request.session.get("customer_user")
    if not cust:
        return RedirectResponse(url="/customer/login?next=/customer/orders", status_code=302)

    orders = CustomerService.get_customer_orders(cust["customer_id"])
    return templates.TemplateResponse(
        request=request,
        name="customer/orders.html",
        context={
            "customer_user": cust,
            "orders": orders
        }
    )

# 7. 客户个人中心
@router.get("/profile", response_class=HTMLResponse)
def customer_profile(request: Request):
    cust = request.session.get("customer_user")
    if not cust:
        return RedirectResponse(url="/customer/login?next=/customer/profile", status_code=302)

    fresh_cust = CustomerAuthService.get_by_id(cust["customer_id"])
    return templates.TemplateResponse(
        request=request,
        name="customer/profile.html",
        context={
            "customer_user": fresh_cust,
            "message": None,
            "error": None
        }
    )

@router.post("/profile", response_class=HTMLResponse)
def customer_profile_update(
    request: Request,
    full_name: str = Form(...),
    phone: str = Form(...),
    email: Optional[str] = Form(""),
    address: Optional[str] = Form("")
):
    cust = request.session.get("customer_user")
    if not cust:
        return RedirectResponse(url="/customer/login", status_code=302)

    try:
        CustomerAuthService.update_profile(
            customer_id=cust["customer_id"],
            full_name=full_name,
            phone=phone,
            email=email or "",
            address=address or ""
        )
        fresh_cust = CustomerAuthService.get_by_id(cust["customer_id"])
        request.session["customer_user"] = fresh_cust
        return templates.TemplateResponse(
            request=request,
            name="customer/profile.html",
            context={
                "customer_user": fresh_cust,
                "message": "个人资料更新成功！",
                "error": None
            }
        )
    except Exception as e:
        return templates.TemplateResponse(
            request=request,
            name="customer/profile.html",
            context={
                "customer_user": cust,
                "message": None,
                "error": str(e)
            }
        )
