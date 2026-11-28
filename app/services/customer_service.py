# -*- coding: utf-8 -*-
"""
Foxcore Retail 客户专属门户业务服务模块 (Customer Portal Service)
提供面向普通顾客/消费者的：
1. 巡回展会与展位导览浏览
2. 创意商品目录与官方零售指导价查阅 (安全屏蔽内部批发成本)
3. 在线选购下单 / 现场自提预约
4. 客户个人订单与电子流水收据查验
"""
from typing import Dict, List, Optional, Any
from datetime import datetime
from db import execute_query, execute_one, execute_non_query
from app.services.master_service import ProductService

class CustomerService:
    @staticmethod
    def get_public_events() -> List[Dict[str, Any]]:
        """获取面向公众开放与近期的展会活动清单"""
        sql = """
        SELECT e.event_id, e.name AS event_name, e.event_type, e.start_date, e.end_date,
               e.description AS event_description, e.status,
               v.name AS venue_name, v.address AS venue_address, v.description AS venue_parking_guide,
               (SELECT COUNT(*) FROM booth b WHERE b.event_id = e.event_id) AS booth_count
        FROM event e
        JOIN venue v ON e.venue_id = v.venue_id
        ORDER BY 
            CASE 
                WHEN e.status IN ('InProgress', 'Scheduled') THEN 1 
                WHEN e.status = 'Planned' THEN 2 
                ELSE 3 
            END,
            e.start_date ASC;
        """
        events = execute_query(sql)
        status_map = {
            'scheduled': '即将举办',
            'planned': '筹备中',
            'active': '正在举办',
            'inprogress': '正在举办',
            'closed': '已闭幕',
            'reconciled': '已结束',
            'archived': '已结束',
            'audited': '已结束',
        }
        # 为每个展会附加物理展位点位与客户语义字段
        for ev in events:
            eid = ev['event_id']
            ev['booths'] = execute_query("SELECT booth_id, location FROM booth WHERE event_id = %s", (eid,))
            raw_status = (ev.get('status') or '').lower()
            ev['customer_status'] = status_map.get(raw_status, '已结束')
            # 净化内部流程运营文案（消除后台审计对账泄露至客户商城的问题）
            desc = ev.get('event_description') or ''
            if '对账' in desc or '合伙人' in desc or '核算' in desc:
                ev['event_description'] = '大型户外巡回快闪展销节，活动已圆满闭幕，期待下一届与您相聚！'
        return events

    @staticmethod
    def get_public_products() -> List[Dict[str, Any]]:
        """
        获取面向客户在售商品清单
        严格执行信息安全隔离：屏蔽后台批发成本 (wholesale_cost)，仅向客户展示建议零售价
        """
        sql = """
        SELECT product_id, name, description, min_selling_price AS retail_price,
               ROUND(min_selling_price * 1.25, 2) AS original_tag_price
        FROM product
        ORDER BY product_id ASC;
        """
        return execute_query(sql)

    @staticmethod
    def place_order(
        customer_id: int,
        items: List[Dict[str, Any]],
        booth_id: Optional[int] = None
    ) -> Dict[str, Any]:
        """
        客户选购结算下单：
        1. 寻找匹配的生效班次 (优先匹配客户选定展位的生效班次)
        2. 遍历结算每一项单品，插入 sale 表并记录 customer_id
        3. 输出结构化电子核销凭据
        """
        if not items:
            raise ValueError("购物车不能为空")

        # 确定归属班次
        shift_id = None
        if booth_id:
            shift_row = execute_one(
                "SELECT TOP 1 shift_id FROM shift WHERE booth_id = %s AND status IN ('Active', 'Assigned') ORDER BY shift_date DESC",
                (booth_id,)
            )
            if shift_row:
                shift_id = shift_row["shift_id"]

        if not shift_id:
            # 默认归属系统当前最新的有效班次
            fallback = execute_one("SELECT TOP 1 shift_id FROM shift WHERE status IN ('Active', 'Assigned') ORDER BY shift_id DESC")
            if not fallback:
                fallback = execute_one("SELECT TOP 1 shift_id FROM shift ORDER BY shift_id DESC")
            shift_id = fallback["shift_id"] if fallback else 1

        created_sales = []
        total_order_amount = 0.0
        now = datetime.now()

        for item in items:
            pid = int(item["product_id"])
            qty = int(item.get("quantity", 1))
            if qty < 1:
                qty = 1

            prod = ProductService.get_by_id(pid)
            if not prod:
                continue

            price = float(prod["min_selling_price"])
            subtotal = round(price * qty, 2)
            total_order_amount += subtotal

            sql = """
            INSERT INTO sale (quantity, actual_selling_price, sale_time, shift_id, product_id, customer_id)
            VALUES (%s, %s, %s, %s, %s, %s)
            """
            sale_id = execute_non_query(
                sql,
                (qty, price, now, shift_id, pid, customer_id),
                return_identity=True
            )

            created_sales.append({
                "sale_id": sale_id,
                "product_id": pid,
                "product_name": prod["name"],
                "quantity": qty,
                "price": price,
                "subtotal": subtotal
            })

        return {
            "order_time": now.strftime("%Y-%m-%d %H:%M:%S"),
            "customer_id": customer_id,
            "shift_id": shift_id,
            "items": created_sales,
            "total_amount": round(total_order_amount, 2),
            "pickup_code": f"FOX-{now.strftime('%m%d')}-{customer_id:04d}"
        }

    @staticmethod
    def get_customer_orders(customer_id: int) -> List[Dict[str, Any]]:
        """获取特定客户的历史购买流水与电子订单小票"""
        sql = """
        SELECT s.sale_id, s.quantity, s.actual_selling_price, s.sale_time,
               ROUND(s.quantity * s.actual_selling_price, 2) AS subtotal,
               p.product_id, p.name AS product_name, p.description AS product_desc,
               e.event_id, e.name AS event_name, e.event_type,
               b.location AS booth_location,
               v.name AS venue_name, v.address AS venue_address,
               (sp.first_name + ' ' + sp.last_name) AS salesperson_name
        FROM sale s
        JOIN product p ON s.product_id = p.product_id
        JOIN shift sh ON s.shift_id = sh.shift_id
        JOIN booth b ON sh.booth_id = b.booth_id
        JOIN event e ON b.event_id = e.event_id
        JOIN venue v ON e.venue_id = v.venue_id
        JOIN salesperson sp ON sh.salesperson_id = sp.salesperson_id
        WHERE s.customer_id = %s
        ORDER BY s.sale_time DESC, s.sale_id DESC;
        """
        return execute_query(sql, (customer_id,))
