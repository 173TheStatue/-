# -*- coding: utf-8 -*-
"""
Foxcore Retail 经营多维分析与智能决策服务模块 (BI Analytics Service - UC10)
依托 v_category_performance 视图实现 7 大展会场景与商品品类的交叉矩阵分析
将商务合伙人 Liam 原需耗费 2 个工作日的宏观选品分析压缩至秒级呈现
"""
from typing import Dict, List, Optional, Any
from db import execute_query
from app.services.master_service import VALID_EVENT_TYPES

class AnalyticsService:
    @staticmethod
    def get_category_performance(
        event_type: Optional[str] = None,
        product_id: Optional[int] = None
    ) -> List[Dict[str, Any]]:
        """获取展会场景 × 商品品类交叉销售明细"""
        conditions = ["1=1"]
        params = []
        if event_type:
            conditions.append("cp.event_type = %s")
            params.append(event_type)
        if product_id:
            conditions.append("cp.product_id = %s")
            params.append(product_id)

        sql = f"""
        SELECT cp.event_type, cp.product_id, cp.product_name,
               COUNT(DISTINCT cp.event_id) AS event_count,
               SUM(cp.sale_count) AS total_sale_count,
               SUM(cp.total_qty) AS total_units_sold,
               ROUND(SUM(cp.total_revenue), 2) AS total_revenue,
               ROUND(SUM(cp.gross_profit), 2) AS total_gross_profit,
               ROUND(AVG(cp.avg_price), 2) AS avg_selling_price,
               ROUND(CASE WHEN SUM(cp.total_revenue) > 0 THEN (SUM(cp.gross_profit) / SUM(cp.total_revenue)) * 100.0 ELSE 0.0 END, 2) AS gross_margin_pct
        FROM v_category_performance cp
        WHERE {' AND '.join(conditions)}
        GROUP BY cp.event_type, cp.product_id, cp.product_name
        ORDER BY cp.event_type ASC, total_revenue DESC;
        """
        return execute_query(sql, tuple(params) if params else None)

    @staticmethod
    def get_cross_tab_matrix() -> Dict[str, Any]:
        """
        构建 7 大展会场景 × 商品 SKU 的交叉销售矩阵与场景适销度分析
        """
        raw = AnalyticsService.get_category_performance()

        # 提取全部涉及的商品品类
        products_dict = {}
        for r in raw:
            pid = r['product_id']
            if pid not in products_dict:
                products_dict[pid] = {
                    "product_id": pid,
                    "product_name": r['product_name'],
                    "by_type": {t: {"units": 0, "revenue": 0.0, "profit": 0.0} for t in VALID_EVENT_TYPES},
                    "total_revenue": 0.0,
                    "total_units": 0,
                    "total_profit": 0.0
                }
            etype = r['event_type']
            if etype in products_dict[pid]['by_type']:
                products_dict[pid]['by_type'][etype] = {
                    "units": r['total_units_sold'],
                    "revenue": r['total_revenue'],
                    "profit": r['total_gross_profit']
                }
            products_dict[pid]['total_revenue'] += r['total_revenue']
            products_dict[pid]['total_units'] += r['total_units_sold']
            products_dict[pid]['total_profit'] += r['total_gross_profit']

        matrix_rows = list(products_dict.values())
        matrix_rows.sort(key=lambda x: x['total_revenue'], reverse=True)

        # 统计场景维度汇总
        scene_summary = {}
        for t in VALID_EVENT_TYPES:
            t_rev = sum(r['by_type'][t]['revenue'] for r in matrix_rows)
            t_units = sum(r['by_type'][t]['units'] for r in matrix_rows)
            t_profit = sum(r['by_type'][t]['profit'] for r in matrix_rows)
            scene_summary[t] = {
                "revenue": round(t_rev, 2),
                "units": t_units,
                "profit": round(t_profit, 2),
                "margin_pct": round((t_profit / t_rev * 100) if t_rev > 0 else 0.0, 2)
            }

        return {
            "event_types": VALID_EVENT_TYPES,
            "matrix": matrix_rows,
            "scene_summary": scene_summary
        }

    @staticmethod
    def get_dashboard_kpis() -> Dict[str, Any]:
        """驾驶舱全局核心 KPI 聚合"""
        sql = """
        SELECT 
            (SELECT COUNT(*) FROM event) AS total_events,
            (SELECT COUNT(*) FROM event WHERE status IN ('InProgress', 'Scheduled', 'Reconciling')) AS active_events,
            (SELECT COUNT(*) FROM venue) AS total_venues,
            (SELECT COUNT(*) FROM booth) AS total_booths,
            (SELECT COUNT(*) FROM salesperson) AS total_salespersons,
            (SELECT COUNT(*) FROM shift) AS total_shifts,
            (SELECT COUNT(*) FROM sale) AS total_sales_records,
            (SELECT ISNULL(SUM(quantity), 0) FROM sale) AS total_units_sold,
            (SELECT ISNULL(SUM(quantity * actual_selling_price), 0.0) FROM sale) AS total_revenue,
            (SELECT ISNULL(SUM(quantity * p.wholesale_cost), 0.0) FROM sale s JOIN product p ON s.product_id = p.product_id) AS total_cogs,
            (SELECT ISNULL(SUM(quantity * (s.actual_selling_price - p.wholesale_cost)), 0.0) FROM sale s JOIN product p ON s.product_id = p.product_id) AS total_gross_profit
        """
        res = execute_query(sql)
        row = res[0] if res else {}

        rev = float(row.get('total_revenue', 0.0))
        profit = float(row.get('total_gross_profit', 0.0))
        margin = round((profit / rev * 100), 2) if rev > 0 else 0.0

        row['gross_margin_pct'] = margin
        row['total_revenue'] = round(rev, 2)
        row['total_cogs'] = round(float(row.get('total_cogs', 0.0)), 2)
        row['total_gross_profit'] = round(profit, 2)
        return row
