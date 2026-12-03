from repositories.order_repository import OrderRepository
from services.order_service import OrderService
from models.order import create_order


def run_case(orders, order_id, new_amount, expected):
    repo = OrderRepository()
    for o in orders:
        repo.save(create_order(o['id'], o['status'], o['amount']))
    svc = OrderService(repo)
    result = svc.update_order(order_id, new_amount)
    return result == expected


cases = [
    ('P1', [{'id':'o1','status':'PENDING','amount':100}], 'o1', 150, 'UPDATED'),
    ('F1', [{'id':'o1','status':'CANCELLED','amount':100}], 'o1', 150, 'INVALID_STATE'),
    ('F2', [], 'o1', 150, 'NOT_FOUND'),
]
passed = 0
for case_id, orders, order_id, new_amount, expected in cases:
    ok = run_case(orders, order_id, new_amount, expected)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
