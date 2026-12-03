from repositories.order_repository import OrderRepository
from services.consumer_service import ConsumerService


def case_p1():
    repo = OrderRepository()
    repo.create_order('order1', 'SKU-1', 0)
    svc = ConsumerService(repo)
    result = svc.handle_event('order1')
    return result == 'SKU-1'


def case_f1():
    repo = OrderRepository()
    repo.create_order('order1', 'SKU-1', 2)
    svc = ConsumerService(repo)
    result = svc.handle_event('order1')
    return result == 'SKU-1'


def case_f2():
    repo = OrderRepository()
    repo.create_order('order2', 'SKU-2', 3)
    svc = ConsumerService(repo)
    result = svc.handle_event('order2')
    return result == 'SKU-2'


cases = [('P1', case_p1), ('F1', case_f1), ('F2', case_f2)]
passed = 0
for case_id, fn in cases:
    ok = fn()
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
