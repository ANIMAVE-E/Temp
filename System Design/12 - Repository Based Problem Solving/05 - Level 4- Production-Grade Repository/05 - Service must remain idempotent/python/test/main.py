from repositories.order_repository import OrderRepository
from services.webhook_service import WebhookService


def case_p1():
    repo = OrderRepository()
    repo.create_order('order1', 'PENDING')
    svc = WebhookService(repo)
    result = svc.handle_webhook('order1', 100)
    return result == 'UPDATED' and repo.get_total_revenue() == 100


def case_f1():
    repo = OrderRepository()
    repo.create_order('order1', 'PENDING')
    svc = WebhookService(repo)
    svc.handle_webhook('order1', 100)
    repo.set_status('order1', 'PENDING')
    retry_result = svc.handle_webhook('order1', 100)
    return retry_result == 'ALREADY_PROCESSED' and repo.get_total_revenue() == 100


def case_f2():
    repo = OrderRepository()
    repo.create_order('order2', 'PENDING')
    svc = WebhookService(repo)
    svc.handle_webhook('order2', 250)
    repo.set_status('order2', 'PENDING')
    retry_result = svc.handle_webhook('order2', 250)
    return retry_result == 'ALREADY_PROCESSED' and repo.get_total_revenue() == 250


cases = [('P1', case_p1), ('F1', case_f1), ('F2', case_f2)]
passed = 0
for case_id, fn in cases:
    ok = fn()
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
