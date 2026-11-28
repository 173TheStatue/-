# -*- coding: utf-8 -*-
"""
Foxcore Retail 数据库持久化访问与连接管理模块
基于 pymssql 实现对 Microsoft SQL Server 2019+ 的健壮访问
支持事务管理、行字典映射、数据类型序列化及触发器业务异常精确解析
"""
import decimal
import datetime
import re
from typing import Any, Dict, List, Optional, Tuple, Union
from contextlib import contextmanager
import pymssql
from config import settings

def get_db_connection() -> pymssql.Connection:
    """获取与 SQL Server 的物理连接"""
    return pymssql.connect(
        server=settings.DB_SERVER,
        port=settings.DB_PORT,
        user=settings.DB_USER,
        password=settings.DB_PASSWORD,
        database=settings.DB_NAME,
        charset=settings.DB_CHARSET,
        autocommit=False
    )

def parse_db_exception(exc: Exception) -> str:
    """
    精确解析 pymssql / SQL Server 异常
    捕获 RAISERROR 触发的业务规则错误 (如 BR-01, BR-02, BR-07)，剔除无用驱动堆栈
    """
    msg = str(exc)
    # 如果是元组形式 (err_code, byte_msg)
    if hasattr(exc, 'args') and len(exc.args) >= 2:
        second_arg = exc.args[1]
        if isinstance(second_arg, bytes):
            try:
                msg = second_arg.decode('utf-8', errors='ignore')
            except Exception:
                try:
                    msg = second_arg.decode('gbk', errors='ignore')
                except Exception:
                    msg = str(second_arg)
        else:
            msg = str(second_arg)

    # 提取业务规则错误提示，去除 DB-Lib 驱动冗余
    if "DB-Lib error" in msg:
        msg = msg.split("DB-Lib error")[0].strip()
    
    # 清理多余空行与提示前缀
    msg = re.sub(r'[\r\n]+', ' ', msg).strip()
    return msg if msg else "数据库操作失败，请检查输入数据合规性"

def serialize_row(row: Dict[str, Any]) -> Dict[str, Any]:
    """将 SQL Server 查询结果转换为可 JSON 序列化的 Python 原生类型"""
    if not row:
        return {}
    res = {}
    for k, v in row.items():
        if isinstance(v, decimal.Decimal):
            res[k] = float(v)
        elif isinstance(v, (datetime.date, datetime.datetime, datetime.time)):
            res[k] = v.isoformat()
        else:
            res[k] = v
    return res

@contextmanager
def get_db_cursor(as_dict: bool = True):
    """游标上下文管理器，提供自动连接关闭与异常回滚"""
    conn = None
    try:
        conn = get_db_connection()
        cursor = conn.cursor(as_dict=as_dict)
        yield cursor, conn
    except pymssql.Error as e:
        if conn:
            try:
                conn.rollback()
            except Exception:
                pass
        clean_msg = parse_db_exception(e)
        raise RuntimeError(clean_msg) from e
    except Exception as e:
        if conn:
            try:
                conn.rollback()
            except Exception:
                pass
        raise e
    finally:
        if conn:
            try:
                conn.close()
            except Exception:
                pass

def execute_query(sql: str, params: Optional[Union[tuple, list, dict]] = None, as_dict: bool = True) -> List[Dict[str, Any]]:
    """执行 SELECT 查询，返回字典列表"""
    with get_db_cursor(as_dict=as_dict) as (cur, conn):
        cur.execute(sql, params or ())
        rows = cur.fetchall()
        if as_dict:
            return [serialize_row(r) for r in rows]
        return rows

def execute_one(sql: str, params: Optional[Union[tuple, list, dict]] = None, as_dict: bool = True) -> Optional[Dict[str, Any]]:
    """执行 SELECT 查询，返回单行字典或 None"""
    with get_db_cursor(as_dict=as_dict) as (cur, conn):
        cur.execute(sql, params or ())
        row = cur.fetchone()
        if not row:
            return None
        return serialize_row(row) if as_dict else row

def execute_non_query(sql: str, params: Optional[Union[tuple, list, dict]] = None, return_identity: bool = False) -> int:
    """
    执行 INSERT, UPDATE, DELETE 语句
    如果 return_identity=True，则返回生成的自增主键 SCOPE_IDENTITY()
    """
    with get_db_cursor(as_dict=False) as (cur, conn):
        cur.execute(sql, params or ())
        identity_val = None
        if return_identity:
            cur.execute("SELECT SCOPE_IDENTITY();")
            row = cur.fetchone()
            if row and row[0] is not None:
                identity_val = int(row[0])
        conn.commit()
        return identity_val if return_identity else cur.rowcount
