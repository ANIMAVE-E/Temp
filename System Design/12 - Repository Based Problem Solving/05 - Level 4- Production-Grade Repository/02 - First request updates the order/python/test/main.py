from repositories.order_repository import OrderRepository
from services.webhook_service import WebhookService


def case_p1():
    repo = OrderRepository()
    repo.create_order('order1', 'Alice')
    svc = WebhookService(repo)
    svc.handle_webhook('order1', 100)
    order = repo.get_order('order1')
    return order['status'] == 'PAID' and order['amountPaid'] == 100


def case_f1():
    repo = OrderRepository()
    repo.create_order('order1', 'Alice')
    svc = WebhookService(repo)
    svc.handle_webhook('order1', 100)
    order = repo.get_order('order1')
    return order['status'] == 'PAID' and order['amountPaid'] == 100 and order.get('customerName') == 'Alice'


def case_f2():
    repo = OrderRepository()
    repo.create_order('order2', 'Bob')
    svc = WebhookService(repo)
    svc.handle_webhook('order2', 250)
    order = repo.get_order('order2')
    return order['status'] == 'PAID' and order['amountPaid'] == 250 and order.get('customerName') == 'Bob'


cases = [('P1', case_p1), ('F1', case_f1), ('F2', case_f2)]
passed = 0
for case_id, fn in cases:
    ok = fn()
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
