# -*- coding: utf-8 -*-
"""
Foxcore Retail 展会零售管理系统 - 本地与服务器快速启动脚本
运行方式: python run.py
"""
import sys
import os

if hasattr(sys.stdout, 'reconfigure'):
    try:
        sys.stdout.reconfigure(encoding='utf-8')
    except Exception:
        pass

import uvicorn
from config import settings

def main():
    print("=" * 72)
    print("  🦊 Foxcore Retail 展会零售与销售追踪系统 (v3.1)")
    print("  基于 Python (FastAPI + pymssql) + Microsoft SQL Server 架构")
    print("=" * 72)
    print(f"  ● 数据库服务: {settings.DB_SERVER}:{settings.DB_PORT} (库: {settings.DB_NAME})")
    print(f"  ● Web 服务端点: http://localhost:{settings.APP_PORT}")
    print(f"  ● OpenAPI 接口文档: http://localhost:{settings.APP_PORT}/docs")
    print(f"  ● 现场开单 POS 入口: http://localhost:{settings.APP_PORT}/pos")
    print(f"  ● 展后核算结算入口: http://localhost:{settings.APP_PORT}/settlement")
    print("=" * 72)
    print("正在启动 ASGI Web 服务器，按 Ctrl+C 停止服务...\n")

    uvicorn.run(
        "app.main:app",
        host=settings.APP_HOST,
        port=settings.APP_PORT,
        reload=settings.DEBUG,
        log_level="info"
    )

if __name__ == "__main__":
    main()
