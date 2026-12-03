from repositories.payment_repository import PaymentRepository
from services.payment_service import PaymentService


def case_p1():
    repo = PaymentRepository()
    repo.create_payment('p1')
    svc = PaymentService(repo)
    result = svc.authorize('p1')
    return result == 'AUTHORIZED' and repo.get_state('p1') == 'AUTHORIZED'


def case_f1():
    repo = PaymentRepository()
    repo.create_payment('p1')
    svc = PaymentService(repo)
    svc.authorize('p1')
    svc.capture('p1')
    return repo.get_state('p1') == 'CAPTURED'


def case_f2():
    repo = PaymentRepository()
    repo.create_payment('p1')
    svc = PaymentService(repo)
    svc.authorize('p1')
    svc.capture('p1')
    refund_result = svc.refund('p1')
    return refund_result == 'REFUNDED' and repo.get_state('p1') == 'REFUNDED'


cases = [('P1', case_p1), ('F1', case_f1), ('F2', case_f2)]
passed = 0
for case_id, fn in cases:
    ok = fn()
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
