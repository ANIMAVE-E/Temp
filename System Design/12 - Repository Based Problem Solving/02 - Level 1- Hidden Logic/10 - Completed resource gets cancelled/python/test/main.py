from repositories.order_repository import OrderRepository
from services.order_service import OrderService
from models.order import create_order


def run_case(orders, order_id, expected):
    repo = OrderRepository()
    for o in orders:
        repo.save(create_order(o['id'], o['status']))
    svc = OrderService(repo)
    result = svc.cancel_order(order_id)
    return result == expected


cases = [
    ('P1', [{'id':'o1','status':'PENDING'}], 'o1', 'CANCELLED'),
    ('F1', [{'id':'o1','status':'COMPLETED'}], 'o1', 'INVALID_STATE'),
    ('F2', [], 'o1', 'NOT_FOUND'),
]
passed = 0
for case_id, orders, order_id, expected in cases:
    ok = run_case(orders, order_id, expected)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
