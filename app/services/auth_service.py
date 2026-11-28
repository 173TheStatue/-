# -*- coding: utf-8 -*-
"""
Foxcore Retail 双身份认证与用户账户服务模块 (Authentication & User Service)
同时支持：
1. 管理人员认证体系 (sys_user): 运营主管、商务高管与展位组长
2. 客户/消费者认证体系 (customer): 客户注册、登录、个人中心与订单追溯
"""
import hashlib
from typing import Dict, List, Optional, Any
from db import execute_query, execute_one, execute_non_query

DEFAULT_SALT = "foxcore_salt_2026"

def hash_password(password: str, salt: str = DEFAULT_SALT) -> str:
    """生成带盐 SHA-256 密码散列"""
    return hashlib.sha256(f"{salt}{password}".encode("utf-8")).hexdigest()

def verify_password(plain_password: str, password_hash: str, salt: str = DEFAULT_SALT) -> bool:
    """校验密码"""
    return hash_password(plain_password, salt) == password_hash

# =========================================================================
# 1. 管理人员身份服务 (Management Staff / Admin)
# =========================================================================
class AdminAuthService:
    @staticmethod
    def authenticate(username: str, password: str) -> Optional[Dict[str, Any]]:
        """管理人员登录核验"""
        sql = "SELECT user_id, username, password_hash, full_name, role, phone, email, is_active FROM sys_user WHERE username = %s"
        user = execute_one(sql, (username.strip(),))
        if not user:
            return None
        if not user.get("is_active"):
            raise ValueError("该管理人员账号已被停用，请联系超级管理员")
        if not verify_password(password, user["password_hash"]):
            return None

        # 剔除散列值返回安全字典
        user_info = dict(user)
        user_info.pop("password_hash", None)
        return user_info

    @staticmethod
    def get_by_id(user_id: int) -> Optional[Dict[str, Any]]:
        sql = "SELECT user_id, username, full_name, role, phone, email, is_active, created_at FROM sys_user WHERE user_id = %s"
        return execute_one(sql, (user_id,))

    @staticmethod
    def list_all() -> List[Dict[str, Any]]:
        sql = "SELECT user_id, username, full_name, role, phone, email, is_active, created_at FROM sys_user ORDER BY user_id ASC"
        return execute_query(sql)

    @staticmethod
    def create_user(username: str, password: str, full_name: str, role: str = "Admin", phone: str = "", email: str = "") -> int:
        dup = execute_one("SELECT user_id FROM sys_user WHERE username = %s", (username.strip(),))
        if dup:
            raise ValueError(f"管理用户名 '{username}' 已存在")
        pwd_hash = hash_password(password)
        sql = """
        INSERT INTO sys_user (username, password_hash, full_name, role, phone, email)
        VALUES (%s, %s, %s, %s, %s, %s)
        """
        return execute_non_query(sql, (username.strip(), pwd_hash, full_name.strip(), role, phone, email), return_identity=True)


# =========================================================================
# 2. 客户身份服务 (Customer / Client)
# =========================================================================
class CustomerAuthService:
    @staticmethod
    def authenticate(username: str, password: str) -> Optional[Dict[str, Any]]:
        """客户登录核验"""
        sql = "SELECT customer_id, username, password_hash, full_name, phone, email, address, is_active FROM customer WHERE username = %s"
        cust = execute_one(sql, (username.strip(),))
        if not cust:
            return None
        if not cust.get("is_active"):
            raise ValueError("该客户账户已停用")
        if not verify_password(password, cust["password_hash"]):
            return None

        cust_info = dict(cust)
        cust_info.pop("password_hash", None)
        return cust_info

    @staticmethod
    def register(username: str, password: str, full_name: str, phone: str, email: str = "", address: str = "") -> int:
        """客户自助注册"""
        username = username.strip()
        if len(username) < 3:
            raise ValueError("用户名长度至少为 3 个字符")
        if len(password) < 6:
            raise ValueError("登录密码长度至少为 6 个字符")
        if not phone.strip():
            raise ValueError("联系电话为必填项，用于展会现场自提核销与通知")

        dup = execute_one("SELECT customer_id FROM customer WHERE username = %s", (username,))
        if dup:
            raise ValueError(f"用户名 '{username}' 已被注册，请更换其他用户名")

        pwd_hash = hash_password(password)
        sql = """
        INSERT INTO customer (username, password_hash, full_name, phone, email, address)
        VALUES (%s, %s, %s, %s, %s, %s)
        """
        return execute_non_query(
            sql,
            (username, pwd_hash, full_name.strip(), phone.strip(), email.strip(), address.strip()),
            return_identity=True
        )

    @staticmethod
    def get_by_id(customer_id: int) -> Optional[Dict[str, Any]]:
        sql = "SELECT customer_id, username, full_name, phone, email, address, is_active, created_at FROM customer WHERE customer_id = %s"
        return execute_one(sql, (customer_id,))

    @staticmethod
    def update_profile(customer_id: int, full_name: str, phone: str, email: str, address: str) -> bool:
        sql = """
        UPDATE customer
        SET full_name = %s, phone = %s, email = %s, address = %s
        WHERE customer_id = %s
        """
        return execute_non_query(sql, (full_name.strip(), phone.strip(), email.strip(), address.strip(), customer_id)) > 0

    @staticmethod
    def list_all() -> List[Dict[str, Any]]:
        sql = """
        SELECT c.customer_id, c.username, c.full_name, c.phone, c.email, c.address, c.created_at,
               COUNT(s.sale_id) AS total_orders,
               ISNULL(SUM(s.quantity * s.actual_selling_price), 0.0) AS total_spend
        FROM customer c
        LEFT JOIN sale s ON c.customer_id = s.customer_id
        GROUP BY c.customer_id, c.username, c.full_name, c.phone, c.email, c.address, c.created_at
        ORDER BY c.customer_id DESC
        """
        return execute_query(sql)
