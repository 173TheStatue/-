# =============================================================================
# Foxcore Retail 展会零售管理系统 - 云端生产级 Dockerfile
# 适用于阿里云 ECS / 腾讯云 CVM / AWS EC2 / Azure 容器实例等各类云服务器
# =============================================================================

FROM python:3.11-slim

# 设置工作目录与环境变量
WORKDIR /app
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    DEBIAN_FRONTEND=noninteractive

# 安装编译依赖与 FreeTDS 驱动 (pymssql 访问 Microsoft SQL Server 核心依赖)
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    g++ \
    freetds-dev \
    freetds-bin \
    libc6-dev \
    curl \
    && rm -rf /var/lib/apt/lists/*

# 复制依赖配置并安装
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# 复制全量源代码与资产
COPY . .

# 暴露 Web 端口
EXPOSE 8000

# 容器健康检查
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD curl -f http://localhost:8000/api/health || exit 1

# 启动服务
CMD ["python", "run.py"]
