from repositories.payment_repository import PaymentRepository
from services.payment_service import PaymentService


def case_p1():
    repo = PaymentRepository()
    repo.create_payment('p1')
    svc = PaymentService(repo)
    svc.authorize('p1')
    result = svc.capture('p1')
    return result == 'CAPTURED' and repo.get_state('p1') == 'CAPTURED'


def case_f1():
    repo = PaymentRepository()
    repo.create_payment('p1')
    svc = PaymentService(repo)
    svc.authorize('p1')
    svc.cancel('p1')
    result = svc.capture('p1')
    return result == 'INVALID_TRANSITION' and repo.get_state('p1') == 'CANCELLED'


def case_f2():
    repo = PaymentRepository()
    repo.create_payment('p2')
    svc = PaymentService(repo)
    svc.authorize('p2')
    svc.cancel('p2')
    result = svc.capture('p2')
    return result == 'INVALID_TRANSITION' and repo.get_state('p2') == 'CANCELLED'


cases = [('P1', case_p1), ('F1', case_f1), ('F2', case_f2)]
passed = 0
for case_id, fn in cases:
    ok = fn()
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
