from repositories.payment_repository import PaymentRepository
from services.payment_service import PaymentService


def case_p1():
    repo = PaymentRepository()
    svc = PaymentService(repo)
    result = svc.process_payment('order1', 100, True)
    return result == 'SUCCESS' and repo.get_payment_status('order1') == 'SUCCESS'


def case_f1():
    repo = PaymentRepository()
    svc = PaymentService(repo)
    result = svc.process_payment('order2', 100, False)
    return result == 'FAILED' and repo.get_payment_status('order2') == 'FAILED'


def case_f2():
    repo = PaymentRepository()
    svc = PaymentService(repo)
    result = svc.process_payment('order3', 0, True)
    return result == 'FAILED' and repo.get_payment_status('order3') == 'FAILED'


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
