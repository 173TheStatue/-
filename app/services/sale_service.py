# -*- coding: utf-8 -*-
"""
Foxcore Retail 现场销售开单与流水服务模块 (Sale Transaction Service - UC07 & UC09)
实现事前价格红线刚性拦截 (BR-01)、现场交易落盘与销售顾问班次个人账目透明查验 (UC09)
"""
from typing import Dict, List, Optional, Any
from datetime import datetime
from db import execute_query, execute_one, execute_non_query
from app.models import SaleCreate, PriceValidateResponse
from app.services.master_service import ProductService
from app.services.shift_service import ShiftService

class SaleService:
    @staticmethod
    def pre_validate_price(product_id: int, proposed_price: float) -> PriceValidateResponse:
        """
        事前价格拦截校验接口 (BR-01):
        销售顾问在与顾客口头达成议价意向后、正式收银出单前调用此接口核验底线
        """
        prod = ProductService.get_by_id(product_id)
        if not prod:
            return PriceValidateResponse(
                valid=False,
                product_id=product_id,
                product_name="未知商品",
                proposed_price=proposed_price,
                min_selling_price=0.0,
                wholesale_cost=0.0,
                message=f"商品编号 {product_id} 不存在"
            )

        min_price = float(prod['min_selling_price'])
        cost = float(prod['wholesale_cost'])
        prod_name = prod['name']

        if proposed_price < min_price:
            return PriceValidateResponse(
                valid=False,
                product_id=product_id,
                product_name=prod_name,
                proposed_price=proposed_price,
                min_selling_price=min_price,
                wholesale_cost=cost,
                message=f"【价格违规拦截】议定单价 ${proposed_price:.2f} 低于该商品最低允许限价 ${min_price:.2f}！严禁以此价格成单销售。"
            )
        else:
            profit = proposed_price - cost
            return PriceValidateResponse(
                valid=True,
                product_id=product_id,
                product_name=prod_name,
                proposed_price=proposed_price,
                min_selling_price=min_price,
                wholesale_cost=cost,
                message=f"【价格校验合规】议定单价 ${proposed_price:.2f} 符合限价保护红线 (最低限价 ${min_price:.2f})，单件预计毛利 ${profit:.2f}。"
            )

    @staticmethod
    def create_sale(dto: SaleCreate) -> Dict[str, Any]:
        """
        提交销售交易并落盘 (UC07):
        严格校验班次状态与商品最低限价，执行数据库事务持久化
        """
        # 1. 验证班次状态
        shift = ShiftService.get_by_id(dto.shift_id)
        if not shift:
            raise ValueError(f"指定的班次编号 {dto.shift_id} 不存在")
        if shift['status'] in ('Closed', 'Audited'):
            raise ValueError(f"当前班次处于 '{shift['status']}' 状态，已被锁定，禁止录入新销售流水")

        # 2. 验证商品与限价 (BR-01)
        prod = ProductService.get_by_id(dto.product_id)
        if not prod:
            raise ValueError(f"指定的商品编号 {dto.product_id} 不存在")

        min_price = float(prod['min_selling_price'])
        if dto.actual_selling_price < min_price:
            raise ValueError(
                f"BR-01 价格红线违规：实际成交单价 (${dto.actual_selling_price:.2f}) 低于商品最低售价 (${min_price:.2f})，交易被系统拦截！"
            )

        if not (1 <= dto.quantity <= 999):
            raise ValueError("销售件数必须为 1 至 999 之间的正整数")

        # 3. 记录成交时间与系统录入时间
        tx_time = dto.sale_time if dto.sale_time else datetime.now()

        # 4. 执行持久化
        sql = """
        INSERT INTO sale (quantity, actual_selling_price, sale_time, shift_id, product_id)
        VALUES (%s, %s, %s, %s, %s)
        """
        sale_id = execute_non_query(
            sql,
            (dto.quantity, dto.actual_selling_price, tx_time, dto.shift_id, dto.product_id),
            return_identity=True
        )

        subtotal = round(dto.quantity * dto.actual_selling_price, 2)
        comm_rate = float(shift.get('commission_rate', 0.10))
        est_commission = round(subtotal * comm_rate, 2)

        return {
            "sale_id": sale_id,
            "shift_id": dto.shift_id,
            "product_id": dto.product_id,
            "product_name": prod['name'],
            "quantity": dto.quantity,
            "actual_selling_price": dto.actual_selling_price,
            "subtotal": subtotal,
            "estimated_commission": est_commission,
            "sale_time": tx_time.isoformat() if hasattr(tx_time, 'isoformat') else str(tx_time),
            "salesperson_name": shift['salesperson_name'],
            "booth_location": shift['booth_location'],
            "event_name": shift['event_name']
        }

    @staticmethod
    def list_sales(shift_id: Optional[int] = None, event_id: Optional[int] = None, limit: int = 100) -> List[Dict[str, Any]]:
        conditions = ["1=1"]
        params = []
        if shift_id:
            conditions.append("s.shift_id = %s")
            params.append(shift_id)
        if event_id:
            conditions.append("e.event_id = %s")
            params.append(event_id)

        sql = f"""
        SELECT TOP ({limit})
            s.sale_id, s.quantity, s.actual_selling_price, s.sale_time,
            ROUND(s.quantity * s.actual_selling_price, 2) AS subtotal,
            ROUND(s.quantity * (s.actual_selling_price - p.wholesale_cost), 2) AS gross_profit,
            p.product_id, p.name AS product_name, p.wholesale_cost, p.min_selling_price,
            sh.shift_id, sh.shift_date, sh.status AS shift_status,
            (sp.first_name + ' ' + sp.last_name) AS salesperson_name,
            sp.commission_rate,
            b.location AS booth_location,
            e.event_id, e.name AS event_name
        FROM sale s
        JOIN product p ON s.product_id = p.product_id
        JOIN shift sh ON s.shift_id = sh.shift_id
        JOIN salesperson sp ON sh.salesperson_id = sp.salesperson_id
        JOIN booth b ON sh.booth_id = b.booth_id
        JOIN event e ON b.event_id = e.event_id
        WHERE {' AND '.join(conditions)}
        ORDER BY s.sale_time DESC, s.sale_id DESC;
        """
        return execute_query(sql, tuple(params) if params else None)

    @staticmethod
    def get_shift_personal_ledger(shift_id: int) -> Dict[str, Any]:
        """
        UC09: 查询班次销售流水与预估提成
        供一线销售顾问实时核验本人出勤班次的成交记录、件数、金额与应得提成
        """
        shift = ShiftService.get_by_id(shift_id)
        if not shift:
            raise ValueError(f"班次编号 {shift_id} 不存在")

        sales_sql = """
        SELECT s.sale_id, s.quantity, s.actual_selling_price, s.sale_time,
               ROUND(s.quantity * s.actual_selling_price, 2) AS subtotal,
               ROUND(s.quantity * (s.actual_selling_price - p.wholesale_cost), 2) AS gross_profit,
               p.name AS product_name, p.min_selling_price
        FROM sale s
        JOIN product p ON s.product_id = p.product_id
        WHERE s.shift_id = %s
        ORDER BY s.sale_time DESC, s.sale_id DESC;
        """
        records = execute_query(sales_sql, (shift_id,))

        total_qty = sum(r['quantity'] for r in records)
        sales_total = sum(r['subtotal'] for r in records)
        comm_rate = float(shift['commission_rate'])
        est_commission = round(sales_total * comm_rate, 2)

        return {
            "shift": shift,
            "records": records,
            "summary": {
                "sale_count": len(records),
                "total_qty": total_qty,
                "sales_total": round(sales_total, 2),
                "commission_rate": comm_rate,
                "commission_pct": round(comm_rate * 100, 2),
                "estimated_commission": est_commission
            }
        }
