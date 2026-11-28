# -*- coding: utf-8 -*-
"""
Foxcore Retail 统一登录认证控制器 (Auth Router)
包含：
1. 管理人员登录与注销 (/admin/login, /admin/logout)
2. 客户注册、登录与注销 (/customer/login, /customer/register, /customer/logout)
3. 双门户身份选择总入口 (/portal)
"""
from pathlib import Path
from typing import Optional
from fastapi import APIRouter, Request, Form, Response
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.templating import Jinja2Templates

from app.services.auth_service import AdminAuthService, CustomerAuthService

BASE_DIR = Path(__file__).resolve().parent.parent
templates = Jinja2Templates(directory=str(BASE_DIR / "templates"))

router = APIRouter(tags=["身份认证与双登录系统"])

# ----------------- 0. 双门户快速选择页 -----------------
@router.get("/portal", response_class=HTMLResponse)
def portal_choice(request: Request):
    admin_user = request.session.get("admin_user")
    customer_user = request.session.get("customer_user")
    return templates.TemplateResponse(
        request=request,
        name="portal.html",
        context={
            "admin_user": admin_user,
            "customer_user": customer_user
        }
    )

# ----------------- 1. 管理人员登录系统 -----------------
@router.get("/admin/login", response_class=HTMLResponse)
def admin_login_page(request: Request, next: Optional[str] = None):
    # 若已登录管理端，直接跳转后台
    if request.session.get("admin_user"):
        return RedirectResponse(url=next or "/", status_code=302)
    return templates.TemplateResponse(
        request=request,
        name="login_admin.html",
        context={
            "next": next or "/",
            "error": None
        }
    )

@router.post("/admin/login", response_class=HTMLResponse)
def admin_login_submit(
    request: Request,
    username: str = Form(...),
    password: str = Form(...),
    next: Optional[str] = Form("/")
):
    try:
        user = AdminAuthService.authenticate(username, password)
        if not user:
            return templates.TemplateResponse(
                request=request,
                name="login_admin.html",
                context={
                    "next": next or "/",
                    "error": "用户名或密码错误，请核对后重试",
                    "username": username
                }
            )
        # 写入 Session
        request.session["admin_user"] = user
        return RedirectResponse(url=next or "/", status_code=302)
    except Exception as e:
        return templates.TemplateResponse(
            request=request,
            name="login_admin.html",
            context={
                "next": next or "/",
                "error": str(e),
                "username": username
            }
        )

@router.get("/admin/logout")
def admin_logout(request: Request):
    request.session.pop("admin_user", None)
    return RedirectResponse(url="/admin/login", status_code=302)

# ----------------- 2. 客户注册与登录系统 -----------------
@router.get("/customer/login", response_class=HTMLResponse)
def customer_login_page(request: Request, next: Optional[str] = None):
    if request.session.get("customer_user"):
        return RedirectResponse(url=next or "/customer", status_code=302)
    return templates.TemplateResponse(
        request=request,
        name="login_customer.html",
        context={
            "next": next or "/customer",
            "error": None
        }
    )

@router.post("/customer/login", response_class=HTMLResponse)
def customer_login_submit(
    request: Request,
    username: str = Form(...),
    password: str = Form(...),
    next: Optional[str] = Form("/customer")
):
    try:
        cust = CustomerAuthService.authenticate(username, password)
        if not cust:
            return templates.TemplateResponse(
                request=request,
                name="login_customer.html",
                context={
                    "next": next or "/customer",
                    "error": "客户用户名或登录密码错误",
                    "username": username
                }
            )
        request.session["customer_user"] = cust
        return RedirectResponse(url=next or "/customer", status_code=302)
    except Exception as e:
        return templates.TemplateResponse(
            request=request,
            name="login_customer.html",
            context={
                "next": next or "/customer",
                "error": str(e),
                "username": username
            }
        )

@router.get("/customer/register", response_class=HTMLResponse)
def customer_register_page(request: Request):
    return templates.TemplateResponse(
        request=request,
        name="register_customer.html",
        context={"error": None}
    )

@router.post("/customer/register", response_class=HTMLResponse)
def customer_register_submit(
    request: Request,
    username: str = Form(...),
    password: str = Form(...),
    full_name: str = Form(...),
    phone: str = Form(...),
    email: Optional[str] = Form(""),
    address: Optional[str] = Form("")
):
    try:
        cid = CustomerAuthService.register(
            username=username,
            password=password,
            full_name=full_name,
            phone=phone,
            email=email or "",
            address=address or ""
        )
        # 注册成功自动登录并进入商城
        cust = CustomerAuthService.get_by_id(cid)
        request.session["customer_user"] = cust
        return RedirectResponse(url="/customer", status_code=302)
    except Exception as e:
        return templates.TemplateResponse(
            request=request,
            name="register_customer.html",
            context={
                "error": str(e),
                "username": username,
                "full_name": full_name,
                "phone": phone,
                "email": email,
                "address": address
            }
        )

@router.get("/customer/logout")
def customer_logout(request: Request):
    request.session.pop("customer_user", None)
    return RedirectResponse(url="/customer/login", status_code=302)
