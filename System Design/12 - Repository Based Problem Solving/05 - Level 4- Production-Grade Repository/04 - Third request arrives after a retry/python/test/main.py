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
    first = svc.handle_webhook('order1', 100)
    second_retry = svc.handle_webhook('order1', 100)
    third_retry = svc.handle_webhook('order1', 100)
    return (
        first == 'UPDATED'
        and second_retry == 'ALREADY_PROCESSED'
        and third_retry == 'ALREADY_PROCESSED'
        and repo.get_total_revenue() == 100
    )


def case_f2():
    repo = OrderRepository()
    repo.create_order('order2', 'PENDING')
    svc = WebhookService(repo)
    first = svc.handle_webhook('order2', 300)
    second_retry = svc.handle_webhook('order2', 300)
    third_retry = svc.handle_webhook('order2', 300)
    return (
        first == 'UPDATED'
        and second_retry == 'ALREADY_PROCESSED'
        and third_retry == 'ALREADY_PROCESSED'
        and repo.get_total_revenue() == 300
    )


cases = [('P1', case_p1), ('F1', case_f1), ('F2', case_f2)]
passed = 0
for case_id, fn in cases:
    ok = fn()
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
