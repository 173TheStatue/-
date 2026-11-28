# -*- coding: utf-8 -*-
"""
Foxcore Retail 排班调度服务模块 (Shift Scheduling Service - UC06)
实现人员-展位-时间区间绑定、时空互斥检测 (BR-02) 与展会周期边界校验 (BR-07)
"""
from typing import Dict, List, Optional, Any
from datetime import date, datetime
from db import execute_query, execute_one, execute_non_query
from app.models import ShiftCreate, ShiftUpdate
from app.services.master_service import BoothService, SalespersonService, EventService

VALID_SHIFT_STATUSES = ['Assigned', 'Active', 'Closed', 'Audited']

class ShiftService:
    @staticmethod
    def list_all(
        event_id: Optional[int] = None,
        salesperson_id: Optional[int] = None,
        shift_date: Optional[date] = None,
        status: Optional[str] = None
    ) -> List[Dict[str, Any]]:
        conditions = ["1=1"]
        params = []
        if event_id:
            conditions.append("e.event_id = %s")
            params.append(event_id)
        if salesperson_id:
            conditions.append("sh.salesperson_id = %s")
            params.append(salesperson_id)
        if shift_date:
            conditions.append("sh.shift_date = %s")
            params.append(shift_date)
        if status:
            conditions.append("sh.status = %s")
            params.append(status)

        sql = f"""
        SELECT sh.shift_id, sh.shift_date, sh.start_time, sh.end_time, sh.status,
               sh.salesperson_id, (sp.first_name + ' ' + sp.last_name) AS salesperson_name,
               sp.phone AS salesperson_phone, sp.commission_rate,
               sh.booth_id, b.location AS booth_location,
               e.event_id, e.name AS event_name, e.event_type,
               (SELECT COUNT(*) FROM sale sa WHERE sa.shift_id = sh.shift_id) AS sale_count,
               (SELECT ISNULL(SUM(sa.quantity * sa.actual_selling_price), 0.0) FROM sale sa WHERE sa.shift_id = sh.shift_id) AS total_sales_amount
        FROM shift sh
        JOIN salesperson sp ON sh.salesperson_id = sp.salesperson_id
        JOIN booth b ON sh.booth_id = b.booth_id
        JOIN event e ON b.event_id = e.event_id
        WHERE {' AND '.join(conditions)}
        ORDER BY sh.shift_date DESC, sh.start_time DESC, sh.shift_id DESC;
        """
        return execute_query(sql, tuple(params) if params else None)

    @staticmethod
    def get_by_id(shift_id: int) -> Optional[Dict[str, Any]]:
        sql = """
        SELECT sh.shift_id, sh.shift_date, sh.start_time, sh.end_time, sh.status,
               sh.salesperson_id, (sp.first_name + ' ' + sp.last_name) AS salesperson_name,
               sp.phone AS salesperson_phone, sp.commission_rate,
               sh.booth_id, b.location AS booth_location,
               e.event_id, e.name AS event_name, e.event_type, e.status AS event_status
        FROM shift sh
        JOIN salesperson sp ON sh.salesperson_id = sp.salesperson_id
        JOIN booth b ON sh.booth_id = b.booth_id
        JOIN event e ON b.event_id = e.event_id
        WHERE sh.shift_id = %s;
        """
        return execute_one(sql, (shift_id,))

    @staticmethod
    def check_conflict(
        salesperson_id: int,
        shift_date: date,
        start_time: str,
        end_time: str,
        exclude_shift_id: Optional[int] = None
    ) -> Optional[Dict[str, Any]]:
        """
        BR-02 排班时空互斥检测:
        检测该销售顾问在同一日期是否存在时段重叠的其他班次
        重叠判定公理: 新班次开始时间 < 现有班次结束时间 AND 新班次结束时间 > 现有班次开始时间
        """
        sql = """
        SELECT sh.shift_id, sh.shift_date, sh.start_time, sh.end_time,
               b.location AS booth_location, e.name AS event_name
        FROM shift sh
        JOIN booth b ON sh.booth_id = b.booth_id
        JOIN event e ON b.event_id = e.event_id
        WHERE sh.salesperson_id = %s
          AND sh.shift_date = %s
          AND sh.start_time < %s
          AND sh.end_time > %s
        """
        params = [salesperson_id, shift_date, end_time, start_time]
        if exclude_shift_id:
            sql += " AND sh.shift_id <> %s"
            params.append(exclude_shift_id)

        return execute_one(sql, tuple(params))

    @staticmethod
    def dispatch_shift(dto: ShiftCreate) -> int:
        # 1. 验证销售人员存在
        sp = SalespersonService.get_by_id(dto.salesperson_id)
        if not sp:
            raise ValueError(f"指定的销售顾问编号 {dto.salesperson_id} 不存在")

        # 2. 验证展位及其归属展会 (BR-03)
        booth = BoothService.get_by_id(dto.booth_id)
        if not booth:
            raise ValueError(f"指定的展位编号 {dto.booth_id} 不存在")
        
        # 3. 验证时间合法性
        if str(dto.end_time) <= str(dto.start_time):
            raise ValueError("班次结束时间必须晚于开始时间")

        # 4. 验证排班日期是否落在所属展会周期内 (BR-07)
        # booth dict contains start_date and end_date from event
        ev_start = booth['start_date']
        ev_end = booth['end_date']
        # Convert to string or date for comparison
        sh_date_str = str(dto.shift_date)
        if str(ev_start) > sh_date_str or sh_date_str > str(ev_end):
            raise ValueError(
                f"BR-07 违规：排班日期 ({sh_date_str}) 超出所属展会举办周期 [{ev_start} ~ {ev_end}]"
            )

        # 5. 执行时空冲突检测 (BR-02)
        conflict = ShiftService.check_conflict(
            salesperson_id=dto.salesperson_id,
            shift_date=dto.shift_date,
            start_time=str(dto.start_time),
            end_time=str(dto.end_time)
        )
        if conflict:
            rep_name = f"{sp['first_name']} {sp['last_name']}"
            raise ValueError(
                f"BR-02 排班时空冲突：销售顾问 {rep_name} 在此时间段已派驻至 "
                f"[{conflict['event_name']} / 展位: {conflict['booth_location']} / {conflict['start_time']}~{conflict['end_time']}]，禁止重复排班！"
            )

        # 6. 持久化存储
        sql = """
        INSERT INTO shift (shift_date, start_time, end_time, salesperson_id, booth_id, status)
        VALUES (%s, %s, %s, %s, %s, %s)
        """
        return execute_non_query(
            sql,
            (dto.shift_date, str(dto.start_time), str(dto.end_time), dto.salesperson_id, dto.booth_id, dto.status or "Assigned"),
            return_identity=True
        )

    @staticmethod
    def update_shift(shift_id: int, dto: ShiftUpdate) -> bool:
        curr = ShiftService.get_by_id(shift_id)
        if not curr:
            raise ValueError(f"班次编号 {shift_id} 不存在")
        if curr['status'] == 'Audited':
            raise ValueError("该班次已被财务审计锁定 (Audited)，禁止修改任何排班信息")

        new_date = dto.shift_date or curr['shift_date']
        new_start = str(dto.start_time) if dto.start_time is not None else str(curr['start_time'])
        new_end = str(dto.end_time) if dto.end_time is not None else str(curr['end_time'])
        new_rep = dto.salesperson_id if dto.salesperson_id is not None else curr['salesperson_id']
        new_booth = dto.booth_id if dto.booth_id is not None else curr['booth_id']

        if new_end <= new_start:
            raise ValueError("班次结束时间必须晚于开始时间")

        # 校验时空冲突
        conflict = ShiftService.check_conflict(
            salesperson_id=new_rep,
            shift_date=new_date,
            start_time=new_start,
            end_time=new_end,
            exclude_shift_id=shift_id
        )
        if conflict:
            raise ValueError("BR-02 排班时空冲突：该销售顾问在该时段存在重叠班次，修改被拒绝")

        updates = []
        params = []
        if dto.shift_date is not None:
            updates.append("shift_date = %s")
            params.append(dto.shift_date)
        if dto.start_time is not None:
            updates.append("start_time = %s")
            params.append(str(dto.start_time))
        if dto.end_time is not None:
            updates.append("end_time = %s")
            params.append(str(dto.end_time))
        if dto.salesperson_id is not None:
            updates.append("salesperson_id = %s")
            params.append(dto.salesperson_id)
        if dto.booth_id is not None:
            updates.append("booth_id = %s")
            params.append(dto.booth_id)
        if dto.status is not None:
            if dto.status not in VALID_SHIFT_STATUSES:
                raise ValueError(f"班次状态必须为: {', '.join(VALID_SHIFT_STATUSES)}")
            updates.append("status = %s")
            params.append(dto.status)

        if not updates:
            return False
        params.append(shift_id)
        return execute_non_query(f"UPDATE shift SET {', '.join(updates)} WHERE shift_id = %s", tuple(params)) > 0

    @staticmethod
    def update_status(shift_id: int, new_status: str) -> bool:
        if new_status not in VALID_SHIFT_STATUSES:
            raise ValueError(f"班次状态必须为: {', '.join(VALID_SHIFT_STATUSES)}")
        curr = ShiftService.get_by_id(shift_id)
        if not curr:
            raise ValueError(f"班次编号 {shift_id} 不存在")
        if curr['status'] == 'Audited':
            raise ValueError("该班次已被审计锁定，禁止逆向修改状态")

        return execute_non_query("UPDATE shift SET status = %s WHERE shift_id = %s", (new_status, shift_id)) > 0

    @staticmethod
    def delete(shift_id: int) -> bool:
        curr = ShiftService.get_by_id(shift_id)
        if not curr:
            raise ValueError(f"班次编号 {shift_id} 不存在")
        if curr['status'] == 'Audited':
            raise ValueError("已锁定的班次绝对禁止删除")
        sales_cnt = execute_one("SELECT COUNT(*) AS cnt FROM sale WHERE shift_id = %s", (shift_id,))
        if sales_cnt and sales_cnt['cnt'] > 0:
            raise ValueError("该班次下已产生销售流水，禁止物理删除")
        return execute_non_query("DELETE FROM shift WHERE shift_id = %s", (shift_id,)) > 0
