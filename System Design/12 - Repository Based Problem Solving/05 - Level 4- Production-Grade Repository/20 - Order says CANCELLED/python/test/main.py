from repositories.order_repository import OrderRepository
from services.order_service import OrderService


def case_p1():
    repo = OrderRepository()
    svc = OrderService(repo)
    status = svc.finalize_order('order1', False, False)
    return status == 'CANCELLED' and repo.get_order_status('order1') == 'CANCELLED'


def case_f1():
    repo = OrderRepository()
    svc = OrderService(repo)
    status = svc.finalize_order('order2', True, True)
    return status == 'CONFIRMED' and repo.get_order_status('order2') == 'CONFIRMED'


def case_f2():
    repo = OrderRepository()
    svc = OrderService(repo)
    status = svc.finalize_order('order3', True, True)
    return status == 'CONFIRMED' and repo.get_order_status('order3') == 'CONFIRMED'


cases = [
    ('P1', case_p1),
    ('F1', case_f1),
    ('F2', case_f2),
]
passed = 0
for cid, fn in cases:
    ok = fn()
    if ok:
        passed += 1
    print(f"{'PASS' if ok else 'FAIL'} {cid}")
print(f"RESULT {passed}/{len(cases)}")
