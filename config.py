# -*- coding: utf-8 -*-
"""
Foxcore Retail 展会零售管理系统 - 系统配置模块
支持从本地 .env 文件或云端环境变量无缝加载配置
"""
import os
from pathlib import Path
from dotenv import load_dotenv

# 加载 .env 配置文件
BASE_DIR = Path(__file__).resolve().parent
load_dotenv(BASE_DIR / ".env")

class Settings:
    # 数据库连接配置 (SQL Server)
    DB_SERVER: str = os.getenv("DB_SERVER", "localhost")
    DB_PORT: int = int(os.getenv("DB_PORT", "1433"))
    DB_NAME: str = os.getenv("DB_NAME", "FoxcoreDB")
    DB_USER: str = os.getenv("DB_USER", "foxcore")
    DB_PASSWORD: str = os.getenv("DB_PASSWORD", "Foxcore_Password_2026!")
    DB_CHARSET: str = os.getenv("DB_CHARSET", "UTF-8")
    
    # Web 服务配置
    APP_HOST: str = os.getenv("APP_HOST", "0.0.0.0")
    APP_PORT: int = int(os.getenv("APP_PORT", "8000"))
    APP_TITLE: str = "Foxcore Retail 展会零售管理系统"
    APP_VERSION: str = "3.1.0"
    DEBUG: bool = os.getenv("DEBUG", "True").lower() in ("true", "1", "yes")
    SECRET_KEY: str = os.getenv("SECRET_KEY", "foxcore_retail_super_secret_session_key_2026")

settings = Settings()
