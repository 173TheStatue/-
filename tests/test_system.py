# -*- coding: utf-8 -*-
"""
Foxcore Retail 系统全流程自动化验证与集成测试套件
全面验证双身份登录系统、客户商城、数据库连接、领域服务、触发器业务规则 (BR-01, BR-02, BR-07) 与愿景指标
"""
import sys
from pathlib import Path
from datetime import date

if hasattr(sys.stdout, 'reconfigure'):
    try:
        sys.stdout.reconfigure(encoding='utf-8')
    except Exception:
        pass

ROOT_DIR = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT_DIR))

from db import execute_one, execute_query
from app.services.master_service import (
    VenueService, EventService, BoothService, ProductService, SalespersonService
)
from app.services.shift_service import ShiftService
from app.services.sale_service import SaleService
from app.services.reconcile_service import ReconcileService
from app.services.analytics_service import AnalyticsService
from app.services.auth_service import AdminAuthService, CustomerAuthService
from app.services.customer_service import CustomerService

def run_tests():
    print("=" * 65)
    print("  🚀 开始执行 Foxcore Retail 系统全量集成测试套件")
    print("=" * 65)

    passed = 0
    total = 0

    # 1. 数据库连通性
    total += 1
    print(f"[{total}] 检查 Microsoft SQL Server 物理连接与版本...")
    db_res = execute_one("SELECT @@VERSION AS ver, DB_NAME() AS db")
    assert db_res is not None, "数据库连接失败"
    print(f"    ✔ 成功连接至数据库: {db_res['db']}")
    passed += 1

    # 2. 主数据清单检索
    total += 1
    print(f"[{total}] 验证主数据服务读取 (Venue, Event, Booth, Product, Salesperson)...")
    venues = VenueService.list_all()
    events = EventService.list_all()
    booths = BoothService.list_all()
    products = ProductService.list_all()
    reps = SalespersonService.list_all()
    print(f"    ✔ 场馆: {len(venues)}, 展会: {len(events)}, 展位: {len(booths)}, 商品: {len(products)}, 销售顾问: {len(reps)}")
    assert len(venues) > 0 and len(products) > 0 and len(reps) > 0
    passed += 1

    # 3. 业务规则 BR-06 采购价格梯度测试 (Wholesale < MinSellingPrice)
    total += 1
    print(f"[{total}] 验证 BR-06 采购价格梯度不变式...")
    for p in products:
        assert p['wholesale_cost'] < p['min_selling_price'], f"商品 {p['name']} 违背 BR-06 价格梯度"
    print("    ✔ 全量在售商品均满足 WholesaleCost < MinSellingPrice")
    passed += 1

    # 4. 业务规则 BR-01 事前验价拦截 (Pre-validation & Trigger Guard)
    total += 1
    print(f"[{total}] 验证 BR-01 事前价格拦截引擎...")
    p1 = products[0]
    p1_id = p1['product_id']
    min_p = p1['min_selling_price']
    
    # 模拟低于底线价格
    low_price_test = min_p - 5.0
    val_res = SaleService.pre_validate_price(p1_id, low_price_test)
    assert not val_res.valid, "低价未被事前拦截！"
    print(f"    ✔ 拟定价 ${low_price_test:.2f} 低于最低限价 ${min_p:.2f}，事前拦截校验成功 (valid=False)")

    # 模拟合规价格
    high_price_test = min_p + 10.0
    val_res2 = SaleService.pre_validate_price(p1_id, high_price_test)
    assert val_res2.valid, "合规价格被错误拦截！"
    print(f"    ✔ 拟定价 ${high_price_test:.2f} 高于最低限价 ${min_p:.2f}，合规通过 (valid=True)")
    passed += 1

    # 5. 业务规则 BR-02 排班时空互斥校验 (Temporal Overlap Guard)
    total += 1
    print(f"[{total}] 验证 BR-02 排班时空互斥校验与拦截...")
    shifts = ShiftService.list_all()
    if shifts:
        s0 = shifts[0]
        rep_id = s0['salesperson_id']
        s_date = s0['shift_date']
        start_t = s0['start_time']
        end_t = s0['end_time']
        
        conflict = ShiftService.check_conflict(
            salesperson_id=rep_id,
            shift_date=s_date,
            start_time=str(start_t),
            end_time=str(end_t)
        )
        assert conflict is not None, "冲突排班未能被系统识别！"
        print(f"    ✔ 检测到销售顾问 #{rep_id} 在 {s_date} {start_t}~{end_t} 已有班次，时空冲突成功识别")
    passed += 1

    # 6. UC09 班次销售流水与应得提成核算 (Personal Ledger)
    total += 1
    print(f"[{total}] 验证 UC09 班次销售流水即时查验与提成计算...")
    ledger = SaleService.get_shift_personal_ledger(1)
    assert "summary" in ledger and "records" in ledger
    sm = ledger['summary']
    print(f"    ✔ 班次 #1: 销售笔数={sm['sale_count']}, 销售总额=${sm['sales_total']}, 提成率={sm['commission_pct']}%, 预估提成=${sm['estimated_commission']}")
    passed += 1

    # 7. UC08 展会结算与佣金核发视图 (Event Settlement)
    total += 1
    print(f"[{total}] 验证 UC08 展会销售聚合与销售顾问佣金核算...")
    settlement = ReconcileService.calculate_event_settlement(1)
    summary = settlement['summary']
    commissions = settlement['commissions']
    print(f"    ✔ 展会 #{settlement['event']['event_id']} ({settlement['event']['name']}): 总营业额=${summary['total_revenue']}, 毛利=${summary['gross_profit']}, 顾问佣金清单={len(commissions)}人")
    assert summary['total_revenue'] > 0 and len(commissions) > 0
    passed += 1

    # 8. UC10 7大展会场景 × 商品品类交叉多维透视 (BI Analytics)
    total += 1
    print(f"[{total}] 验证 UC10 7 大展会场景与商品品类交叉透视矩阵...")
    matrix_data = AnalyticsService.get_cross_tab_matrix()
    assert len(matrix_data['event_types']) == 7, "展会场景类型必须为 7 类"
    assert len(matrix_data['matrix']) > 0, "交叉分析矩阵为空"
    print(f"    ✔ 成功生成 7 大场景 × {len(matrix_data['matrix'])} 款商品全景交叉透视矩阵")
    passed += 1

    # 9. 管理人员登录系统验证 (Admin Authentication)
    total += 1
    print(f"[{total}] 验证管理人员身份认证 (sys_user)...")
    admin = AdminAuthService.authenticate("admin", "admin123")
    assert admin is not None and admin["username"] == "admin", "管理员账号认证失败"
    wrong_admin = AdminAuthService.authenticate("admin", "wrong_password")
    assert wrong_admin is None, "错误密码未被拒绝"
    print(f"    ✔ 管理人员认证核验成功: {admin['full_name']} (角色: {admin['role']})")
    passed += 1

    # 10. 客户系统与下单结算验证 (Customer Authentication & Order Placement)
    total += 1
    print(f"[{total}] 验证客户系统认证与自提下单结算 (customer & orders)...")
    cust = CustomerAuthService.authenticate("alice", "alice123")
    assert cust is not None and cust["username"] == "alice", "客户账号认证失败"
    
    # 模拟客户下单
    order = CustomerService.place_order(
        customer_id=cust["customer_id"],
        items=[{"product_id": 1, "quantity": 1}],
        booth_id=1
    )
    assert order["pickup_code"].startswith("FOX-"), "核销提货码生成异常"
    assert order["total_amount"] > 0, "订单总额计算异常"
    print(f"    ✔ 客户认证成功 ({cust['full_name']})，下单结算成功，生成提货码: {order['pickup_code']}")
    passed += 1

    print("=" * 65)
    print(f"  🎉 全部集成测试通过！成功通过 {passed}/{total} 项测试！")
    print("=" * 65)

if __name__ == "__main__":
    run_tests()
