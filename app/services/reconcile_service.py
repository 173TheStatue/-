# -*- coding: utf-8 -*-
"""
Foxcore Retail 展后财务核算与佣金对账服务模块 (Reconciliation Service - UC08)
依托高效 SQL 视图实现一键销售与提成聚合、班次状态财务锁定与结算凭证固化
实现将运营主管 Mitchell 的展后核算耗时从 3.5 小时降至 15 分钟以内的核心愿景
"""
from typing import Dict, List, Optional, Any
from db import execute_query, execute_one, execute_non_query
from app.services.master_service import EventService

class ReconcileService:
    @staticmethod
    def get_events_settlement_overview() -> List[Dict[str, Any]]:
        """获取所有展会的结算核算状态与业绩总览"""
        sql = """
        SELECT e.event_id, e.name AS event_name, e.event_type, e.status,
               e.start_date, e.end_date, v.name AS venue_name,
               ves.booth_count, ves.shift_count, ves.total_qty,
               ves.total_revenue, ves.total_cost, ves.gross_profit, ves.gross_margin_pct,
               (SELECT COUNT(*) FROM shift sh JOIN booth b ON sh.booth_id = b.booth_id WHERE b.event_id = e.event_id AND sh.status <> 'Audited') AS pending_shifts_count
        FROM event e
        JOIN venue v ON e.venue_id = v.venue_id
        LEFT JOIN v_event_summary ves ON e.event_id = ves.event_id
        ORDER BY e.start_date DESC, e.event_id DESC;
        """
        return execute_query(sql)

    @staticmethod
    def calculate_event_settlement(event_id: int) -> Dict[str, Any]:
        """
        UC08 步骤 5 & 6: 聚合单场展会销售事实与各销售顾问应发佣金
        """
        event = EventService.get_by_id(event_id)
        if not event:
            raise ValueError(f"展会编号 {event_id} 不存在")

        # 1. 展会全局业绩概要 (from v_event_summary)
        summary = execute_one("SELECT * FROM v_event_summary WHERE event_id = %s", (event_id,))
        if not summary:
            summary = {
                "event_id": event_id,
                "event_name": event['name'],
                "event_type": event['event_type'],
                "status": event['status'],
                "start_date": event['start_date'],
                "end_date": event['end_date'],
                "venue_name": event['venue_name'],
                "booth_count": 0,
                "shift_count": 0,
                "total_qty": 0,
                "total_revenue": 0.0,
                "total_cost": 0.0,
                "gross_profit": 0.0,
                "gross_margin_pct": 0.0
            }

        # 2. 销售顾问佣金核算明细 (from v_commission)
        commissions = execute_query(
            "SELECT * FROM v_commission WHERE event_id = %s ORDER BY sales_total DESC, salesperson_id ASC",
            (event_id,)
        )

        total_commission_payable = sum(c.get('commission', 0.0) for c in commissions)

        # 3. 班次出勤与状态统计
        shifts_sql = """
        SELECT sh.shift_id, sh.shift_date, sh.start_time, sh.end_time, sh.status,
               (sp.first_name + ' ' + sp.last_name) AS salesperson_name,
               b.location AS booth_location,
               COUNT(sa.sale_id) AS sale_count,
               ISNULL(SUM(sa.quantity * sa.actual_selling_price), 0.0) AS sales_total
        FROM shift sh
        JOIN booth b ON sh.booth_id = b.booth_id
        JOIN salesperson sp ON sh.salesperson_id = sp.salesperson_id
        LEFT JOIN sale sa ON sh.shift_id = sa.shift_id
        WHERE b.event_id = %s
        GROUP BY sh.shift_id, sh.shift_date, sh.start_time, sh.end_time, sh.status,
                 sp.first_name, sp.last_name, b.location
        ORDER BY sh.shift_date ASC, sh.start_time ASC;
        """
        shifts = execute_query(shifts_sql, (event_id,))

        can_lock = all(s['status'] in ('Closed', 'Audited') for s in shifts) if shifts else False

        return {
            "event": event,
            "summary": summary,
            "commissions": commissions,
            "shifts": shifts,
            "metrics": {
                "total_commission_payable": round(total_commission_payable, 2),
                "net_profit_after_commission": round(float(summary.get('gross_profit', 0.0)) - total_commission_payable, 2),
                "total_salespersons_count": len(commissions),
                "can_lock": can_lock
            }
        }

    @staticmethod
    def audit_and_lock_event(event_id: int, operator: str = "Mitchell Fox") -> Dict[str, Any]:
        """
        UC08 步骤 8 & 9: 确认结算并锁定 (Audit & Lock)
        将目标展会状态置为 'Reconciled'，并将关联的所有 Shift 状态置为 'Audited'
        固化数据，禁止后续录单与变更
        """
        event = EventService.get_by_id(event_id)
        if not event:
            raise ValueError(f"展会编号 {event_id} 不存在")

        # 1. 批量锁定所有关联班次为 Audited
        lock_shifts_sql = """
        UPDATE sh
        SET sh.status = 'Audited'
        FROM shift sh
        JOIN booth b ON sh.booth_id = b.booth_id
        WHERE b.event_id = %s;
        """
        affected_shifts = execute_non_query(lock_shifts_sql, (event_id,))

        # 2. 更新展会状态为 Reconciled
        lock_event_sql = "UPDATE event SET status = 'Reconciled' WHERE event_id = %s"
        execute_non_query(lock_event_sql, (event_id,))

        return {
            "success": True,
            "event_id": event_id,
            "event_name": event['name'],
            "operator": operator,
            "locked_shifts_count": affected_shifts,
            "new_event_status": "Reconciled",
            "message": f"展会 '{event['name']}' 已成功完成财务对账与审计锁定！共锁定 {affected_shifts} 个班次流水。"
        }
