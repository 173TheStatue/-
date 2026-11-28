# -*- coding: utf-8 -*-
"""
Foxcore Retail 展会零售管理系统 - 主应用入口 (FastAPI Application)
组装双登录身份认证中间件、静态资源、客户/管理双门户路由与全局异常处理
"""
import sys
from pathlib import Path
from fastapi import FastAPI, Request
from fastapi.staticfiles import StaticFiles
from fastapi.responses import JSONResponse
from fastapi.middleware.cors import CORSMiddleware
from starlette.middleware.sessions import SessionMiddleware

# 将项目根目录置于 Python 搜索路径前列
ROOT_DIR = Path(__file__).resolve().parent.parent
if str(ROOT_DIR) not in sys.path:
    sys.path.insert(0, str(ROOT_DIR))

from config import settings
from db import execute_one
from app.routers import (
    auth,
    customer_pages,
    pages,
    api_master,
    api_shift,
    api_sale,
    api_reconcile,
    api_analytics
)

app = FastAPI(
    title=settings.APP_TITLE,
    version=settings.APP_VERSION,
    description="《Foxcore Retail 数据库管理系统》双登录门户体系：管理人员后台 + 客户选购商城",
    docs_url="/docs",
    redoc_url="/redoc"
)

# 启用 Session 中间件支持双登录态会话保持
app.add_middleware(
    SessionMiddleware,
    secret_key=settings.SECRET_KEY,
    session_cookie="foxcore_session_id",
    max_age=86400 * 7  # 7天免登
)

# 允许跨域 (CORS) 便于云端部署与移动端小程序/Web前端调试接入
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 挂载静态文件目录
STATIC_DIR = Path(__file__).resolve().parent / "static"
app.mount("/static", StaticFiles(directory=str(STATIC_DIR)), name="static")

# 1. 挂载统一身份认证路由 (管理/客户登录、注销、注册、门户导航)
app.include_router(auth.router)

# 2. 挂载客户专属商城门户路由 (/customer/...)
app.include_router(customer_pages.router)

# 3. 挂载管理人员后台控制台路由 (/dashboard, /events, /pos, ...)
app.include_router(pages.router)

# 4. 挂载 RESTful API 路由
app.include_router(api_master.router)
app.include_router(api_shift.router)
app.include_router(api_sale.router)
app.include_router(api_reconcile.router)
app.include_router(api_analytics.router)

# 健康探测与数据库连通性端点
@app.get("/api/health", tags=["系统运维 (DevOps)"])
def health_check():
    """容器与云端健康检查探针 (Liveness / Readiness Probe)"""
    try:
        db_check = execute_one("SELECT @@VERSION AS sql_version, DB_NAME() AS db_name")
        return {
            "status": "healthy",
            "system": "Foxcore Retail Management System",
            "version": settings.APP_VERSION,
            "portals": {
                "admin": "http://localhost:8000/admin/login",
                "customer": "http://localhost:8000/customer"
            },
            "database": {
                "connected": True,
                "db_name": db_check.get("db_name") if db_check else None,
                "sql_version": (db_check.get("sql_version") or "").split("\n")[0]
            }
        }
    except Exception as e:
        return JSONResponse(
            status_code=503,
            content={
                "status": "unhealthy",
                "database": {
                    "connected": False,
                    "error": str(e)
                }
            }
        )

# 全局业务异常捕获
@app.exception_handler(RuntimeError)
async def runtime_exception_handler(request: Request, exc: RuntimeError):
    return JSONResponse(
        status_code=400,
        content={"success": False, "message": str(exc), "data": None}
    )

@app.exception_handler(ValueError)
async def value_exception_handler(request: Request, exc: ValueError):
    return JSONResponse(
        status_code=400,
        content={"success": False, "message": str(exc), "data": None}
    )
