# -*- coding: utf-8 -*-
"""
Foxcore Retail 主数据管理服务模块 (Master Data Service)
实现场馆、展会、物理展位、商品档案与销售顾问档案的业务生命周期管理
严格保证参照完整性与业务领域不变式 (BR-05, BR-06)
"""
from typing import Dict, List, Optional, Any
from db import execute_query, execute_one, execute_non_query
from app.models import (
    VenueCreate, VenueUpdate,
    EventCreate, EventUpdate,
    BoothCreate, BoothUpdate,
    ProductCreate, ProductUpdate,
    SalespersonCreate, SalespersonUpdate
)

VALID_EVENT_TYPES = [
    'Trade Show', 'Rib Fest', 'Waterfront Festival',
    'Music Festival', 'Beer Festival', 'Sporting Event', 'Street Festival'
]

# =========================================================================
# 1. 场馆信息服务 (Venue)
# =========================================================================
class VenueService:
    @staticmethod
    def list_all() -> List[Dict[str, Any]]:
        sql = """
        SELECT v.venue_id, v.name, v.address, v.description,
               COUNT(e.event_id) AS event_count
        FROM venue v
        LEFT JOIN event e ON v.venue_id = e.venue_id
        GROUP BY v.venue_id, v.name, v.address, v.description
        ORDER BY v.venue_id ASC;
        """
        return execute_query(sql)

    @staticmethod
    def get_by_id(venue_id: int) -> Optional[Dict[str, Any]]:
        return execute_one("SELECT * FROM venue WHERE venue_id = %s", (venue_id,))

    @staticmethod
    def create(dto: VenueCreate) -> int:
        # 查重
        existing = execute_one("SELECT venue_id FROM venue WHERE name = %s", (dto.name.strip(),))
        if existing:
            raise ValueError(f"场馆名称 '{dto.name}' 已存在，禁止重复创建")
        
        sql = "INSERT INTO venue (name, address, description) VALUES (%s, %s, %s)"
        return execute_non_query(sql, (dto.name.strip(), dto.address.strip(), dto.description), return_identity=True)

    @staticmethod
    def update(venue_id: int, dto: VenueUpdate) -> bool:
        v = VenueService.get_by_id(venue_id)
        if not v:
            raise ValueError(f"场馆编号 {venue_id} 不存在")
        
        updates = []
        params = []
        if dto.name is not None:
            updates.append("name = %s")
            params.append(dto.name.strip())
        if dto.address is not None:
            updates.append("address = %s")
            params.append(dto.address.strip())
        if dto.description is not None:
            updates.append("description = %s")
            params.append(dto.description)
            
        if not updates:
            return False
            
        params.append(venue_id)
        sql = f"UPDATE venue SET {', '.join(updates)} WHERE venue_id = %s"
        return execute_non_query(sql, tuple(params)) > 0

    @staticmethod
    def delete(venue_id: int) -> bool:
        # 检查是否关联展会
        ref_count = execute_one("SELECT COUNT(*) AS cnt FROM event WHERE venue_id = %s", (venue_id,))
        if ref_count and ref_count['cnt'] > 0:
            raise ValueError("该场馆已承办展会活动，受数据完整性约束保护，禁止物理删除")
        return execute_non_query("DELETE FROM venue WHERE venue_id = %s", (venue_id,)) > 0


# =========================================================================
# 2. 展会活动服务 (Event)
# =========================================================================
class EventService:
    @staticmethod
    def list_all(status: Optional[str] = None, event_type: Optional[str] = None) -> List[Dict[str, Any]]:
        conditions = ["1=1"]
        params = []
        if status:
            conditions.append("e.status = %s")
            params.append(status)
        if event_type:
            conditions.append("e.event_type = %s")
            params.append(event_type)
            
        sql = f"""
        SELECT e.event_id, e.name, e.event_type, e.start_date, e.end_date,
               e.description, e.venue_id, e.status,
               v.name AS venue_name,
               (SELECT COUNT(*) FROM booth b WHERE b.event_id = e.event_id) AS booth_count,
               (SELECT COUNT(sh.shift_id) FROM booth bo JOIN shift sh ON bo.booth_id = sh.booth_id WHERE bo.event_id = e.event_id) AS shift_count
        FROM event e
        JOIN venue v ON e.venue_id = v.venue_id
        WHERE {' AND '.join(conditions)}
        ORDER BY e.start_date DESC, e.event_id DESC;
        """
        return execute_query(sql, tuple(params) if params else None)

    @staticmethod
    def get_by_id(event_id: int) -> Optional[Dict[str, Any]]:
        sql = """
        SELECT e.*, v.name AS venue_name
        FROM event e
        JOIN venue v ON e.venue_id = v.venue_id
        WHERE e.event_id = %s;
        """
        return execute_one(sql, (event_id,))

    @staticmethod
    def create(dto: EventCreate) -> int:
        if dto.event_type not in VALID_EVENT_TYPES:
            raise ValueError(f"展会类型必须为 7 大标准枚举之一: {', '.join(VALID_EVENT_TYPES)}")
        if dto.end_date < dto.start_date:
            raise ValueError("展会结束日期不得早于开幕日期")
        venue = VenueService.get_by_id(dto.venue_id)
        if not venue:
            raise ValueError(f"指定的场馆编号 {dto.venue_id} 不存在")

        sql = """
        INSERT INTO event (name, event_type, start_date, end_date, description, venue_id, status)
        VALUES (%s, %s, %s, %s, %s, %s, %s)
        """
        return execute_non_query(
            sql,
            (dto.name.strip(), dto.event_type, dto.start_date, dto.end_date, dto.description, dto.venue_id, dto.status),
            return_identity=True
        )

    @staticmethod
    def update(event_id: int, dto: EventUpdate) -> bool:
        curr = EventService.get_by_id(event_id)
        if not curr:
            raise ValueError(f"展会编号 {event_id} 不存在")
        
        updates = []
        params = []
        if dto.name is not None:
            updates.append("name = %s")
            params.append(dto.name.strip())
        if dto.event_type is not None:
            if dto.event_type not in VALID_EVENT_TYPES:
                raise ValueError("展会类型必须在 7 大标准枚举范围内")
            updates.append("event_type = %s")
            params.append(dto.event_type)
        if dto.start_date is not None:
            updates.append("start_date = %s")
            params.append(dto.start_date)
        if dto.end_date is not None:
            updates.append("end_date = %s")
            params.append(dto.end_date)
        if dto.description is not None:
            updates.append("description = %s")
            params.append(dto.description)
        if dto.venue_id is not None:
            updates.append("venue_id = %s")
            params.append(dto.venue_id)
        if dto.status is not None:
            updates.append("status = %s")
            params.append(dto.status)
            
        if not updates:
            return False
            
        params.append(event_id)
        sql = f"UPDATE event SET {', '.join(updates)} WHERE event_id = %s"
        return execute_non_query(sql, tuple(params)) > 0

    @staticmethod
    def delete(event_id: int) -> bool:
        # 检查是否有关联展位或排班
        b_cnt = execute_one("SELECT COUNT(*) AS cnt FROM booth WHERE event_id = %s", (event_id,))
        if b_cnt and b_cnt['cnt'] > 0:
            raise ValueError("该展会下已配置物理展位，禁止删除")
        return execute_non_query("DELETE FROM event WHERE event_id = %s", (event_id,)) > 0


# =========================================================================
# 3. 物理展位服务 (Booth)
# =========================================================================
class BoothService:
    @staticmethod
    def list_all(event_id: Optional[int] = None) -> List[Dict[str, Any]]:
        sql = """
        SELECT b.booth_id, b.location, b.event_id,
               e.name AS event_name, e.status AS event_status,
               COUNT(sh.shift_id) AS shift_count
        FROM booth b
        JOIN event e ON b.event_id = e.event_id
        LEFT JOIN shift sh ON b.booth_id = sh.booth_id
        """
        params = []
        if event_id:
            sql += " WHERE b.event_id = %s"
            params.append(event_id)
        sql += " GROUP BY b.booth_id, b.location, b.event_id, e.name, e.status ORDER BY b.event_id, b.location"
        return execute_query(sql, tuple(params) if params else None)

    @staticmethod
    def get_by_id(booth_id: int) -> Optional[Dict[str, Any]]:
        sql = """
        SELECT b.*, e.name AS event_name, e.start_date, e.end_date
        FROM booth b
        JOIN event e ON b.event_id = e.event_id
        WHERE b.booth_id = %s
        """
        return execute_one(sql, (booth_id,))

    @staticmethod
    def create(dto: BoothCreate) -> int:
        ev = EventService.get_by_id(dto.event_id)
        if not ev:
            raise ValueError(f"关联展会编号 {dto.event_id} 不存在")
        
        # 校验同展会下展位编号唯一
        dup = execute_one("SELECT booth_id FROM booth WHERE event_id = %s AND location = %s", (dto.event_id, dto.location.strip()))
        if dup:
            raise ValueError(f"该展会下已存在编号为 '{dto.location}' 的展位")

        sql = "INSERT INTO booth (location, event_id) VALUES (%s, %s)"
        return execute_non_query(sql, (dto.location.strip(), dto.event_id), return_identity=True)

    @staticmethod
    def update(booth_id: int, dto: BoothUpdate) -> bool:
        curr = BoothService.get_by_id(booth_id)
        if not curr:
            raise ValueError(f"展位编号 {booth_id} 不存在")
        
        updates = []
        params = []
        if dto.location is not None:
            updates.append("location = %s")
            params.append(dto.location.strip())
        if dto.event_id is not None:
            updates.append("event_id = %s")
            params.append(dto.event_id)
            
        if not updates:
            return False
        params.append(booth_id)
        return execute_non_query(f"UPDATE booth SET {', '.join(updates)} WHERE booth_id = %s", tuple(params)) > 0

    @staticmethod
    def delete(booth_id: int) -> bool:
        sh_cnt = execute_one("SELECT COUNT(*) AS cnt FROM shift WHERE booth_id = %s", (booth_id,))
        if sh_cnt and sh_cnt['cnt'] > 0:
            raise ValueError("该展位已编排工作班次，禁止物理删除")
        return execute_non_query("DELETE FROM booth WHERE booth_id = %s", (booth_id,)) > 0


# =========================================================================
# 4. 商品档案服务 (Product)
# =========================================================================
class ProductService:
    @staticmethod
    def list_all() -> List[Dict[str, Any]]:
        sql = """
        SELECT p.product_id, p.name, p.description, p.wholesale_cost, p.min_selling_price,
               ROUND(p.min_selling_price - p.wholesale_cost, 2) AS min_profit_margin,
               (SELECT COUNT(*) FROM sale s WHERE s.product_id = p.product_id) AS total_sales_records
        FROM product p
        ORDER BY p.product_id ASC;
        """
        return execute_query(sql)

    @staticmethod
    def get_by_id(product_id: int) -> Optional[Dict[str, Any]]:
        return execute_one("SELECT * FROM product WHERE product_id = %s", (product_id,))

    @staticmethod
    def create(dto: ProductCreate) -> int:
        # BR-06: 采购价格梯度规则: wholesale_cost < min_selling_price
        if dto.wholesale_cost <= 0:
            raise ValueError("批发采购成本必须大于 0.00")
        if dto.min_selling_price <= dto.wholesale_cost:
            raise ValueError(f"价格违背 BR-06：最低限价 ({dto.min_selling_price}) 必须严格高于批发采购成本 ({dto.wholesale_cost})")

        dup = execute_one("SELECT product_id FROM product WHERE name = %s", (dto.name.strip(),))
        if dup:
            raise ValueError(f"商品品名 '{dto.name}' 已存在，禁止重名")

        sql = """
        INSERT INTO product (name, description, wholesale_cost, min_selling_price)
        VALUES (%s, %s, %s, %s)
        """
        return execute_non_query(
            sql,
            (dto.name.strip(), dto.description, dto.wholesale_cost, dto.min_selling_price),
            return_identity=True
        )

    @staticmethod
    def update(product_id: int, dto: ProductUpdate) -> bool:
        curr = ProductService.get_by_id(product_id)
        if not curr:
            raise ValueError(f"商品编号 {product_id} 不存在")

        new_cost = dto.wholesale_cost if dto.wholesale_cost is not None else curr['wholesale_cost']
        new_price = dto.min_selling_price if dto.min_selling_price is not None else curr['min_selling_price']

        if new_cost <= 0:
            raise ValueError("批发采购成本必须大于 0.00")
        if new_price <= new_cost:
            raise ValueError(f"价格违背 BR-06：最低限价 ({new_price}) 必须严格高于批发采购成本 ({new_cost})")

        updates = []
        params = []
        if dto.name is not None:
            updates.append("name = %s")
            params.append(dto.name.strip())
        if dto.description is not None:
            updates.append("description = %s")
            params.append(dto.description)
        if dto.wholesale_cost is not None:
            updates.append("wholesale_cost = %s")
            params.append(dto.wholesale_cost)
        if dto.min_selling_price is not None:
            updates.append("min_selling_price = %s")
            params.append(dto.min_selling_price)

        if not updates:
            return False
        params.append(product_id)
        return execute_non_query(f"UPDATE product SET {', '.join(updates)} WHERE product_id = %s", tuple(params)) > 0

    @staticmethod
    def delete(product_id: int) -> bool:
        ref_count = execute_one("SELECT COUNT(*) AS cnt FROM sale WHERE product_id = %s", (product_id,))
        if ref_count and ref_count['cnt'] > 0:
            raise ValueError("该商品已产生历史销售流水，受审计与参照完整性保护，禁止物理删除")
        return execute_non_query("DELETE FROM product WHERE product_id = %s", (product_id,)) > 0


# =========================================================================
# 5. 销售顾问人员服务 (Salesperson)
# =========================================================================
class SalespersonService:
    @staticmethod
    def list_all() -> List[Dict[str, Any]]:
        sql = """
        SELECT sp.salesperson_id, sp.first_name, sp.last_name,
               (sp.first_name + ' ' + sp.last_name) AS full_name,
               sp.phone, sp.address, sp.commission_rate,
               ROUND(sp.commission_rate * 100, 2) AS commission_pct,
               COUNT(DISTINCT sh.shift_id) AS shift_count
        FROM salesperson sp
        LEFT JOIN shift sh ON sp.salesperson_id = sh.salesperson_id
        GROUP BY sp.salesperson_id, sp.first_name, sp.last_name, sp.phone, sp.address, sp.commission_rate
        ORDER BY sp.salesperson_id ASC;
        """
        return execute_query(sql)

    @staticmethod
    def get_by_id(salesperson_id: int) -> Optional[Dict[str, Any]]:
        return execute_one("SELECT * FROM salesperson WHERE salesperson_id = %s", (salesperson_id,))

    @staticmethod
    def create(dto: SalespersonCreate) -> int:
        if not (0.0 <= dto.commission_rate <= 1.0):
            raise ValueError("核准提成率必须介于 0.00 与 1.00 之间")

        sql = """
        INSERT INTO salesperson (first_name, last_name, phone, address, commission_rate)
        VALUES (%s, %s, %s, %s, %s)
        """
        return execute_non_query(
            sql,
            (dto.first_name.strip(), dto.last_name.strip(), dto.phone, dto.address, dto.commission_rate),
            return_identity=True
        )

    @staticmethod
    def update(salesperson_id: int, dto: SalespersonUpdate) -> bool:
        curr = SalespersonService.get_by_id(salesperson_id)
        if not curr:
            raise ValueError(f"销售顾问编号 {salesperson_id} 不存在")

        updates = []
        params = []
        if dto.first_name is not None:
            updates.append("first_name = %s")
            params.append(dto.first_name.strip())
        if dto.last_name is not None:
            updates.append("last_name = %s")
            params.append(dto.last_name.strip())
        if dto.phone is not None:
            updates.append("phone = %s")
            params.append(dto.phone.strip())
        if dto.address is not None:
            updates.append("address = %s")
            params.append(dto.address.strip())
        if dto.commission_rate is not None:
            if not (0.0 <= dto.commission_rate <= 1.0):
                raise ValueError("核准提成率必须介于 0.00 与 1.00 之间")
            updates.append("commission_rate = %s")
            params.append(dto.commission_rate)

        if not updates:
            return False
        params.append(salesperson_id)
        return execute_non_query(f"UPDATE salesperson SET {', '.join(updates)} WHERE salesperson_id = %s", tuple(params)) > 0

    @staticmethod
    def delete(salesperson_id: int) -> bool:
        sh_cnt = execute_one("SELECT COUNT(*) AS cnt FROM shift WHERE salesperson_id = %s", (salesperson_id,))
        if sh_cnt and sh_cnt['cnt'] > 0:
            raise ValueError("该销售顾问已被指派工作班次，受审计追溯保护，禁止删除")
        return execute_non_query("DELETE FROM salesperson WHERE salesperson_id = %s", (salesperson_id,)) > 0
