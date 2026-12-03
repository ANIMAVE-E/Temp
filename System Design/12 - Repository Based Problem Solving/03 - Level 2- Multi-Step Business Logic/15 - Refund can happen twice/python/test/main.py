from repositories.payment_repository import PaymentRepository
from services.payment_service import PaymentService


def case_p1():
    repo = PaymentRepository()
    repo.create_payment('p1', 'CAPTURED', 100)
    svc = PaymentService(repo)
    result = svc.refund('p1')
    return result == 'REFUNDED' and repo.get_wallet_balance() == 100


def case_f1():
    repo = PaymentRepository()
    repo.create_payment('p1', 'CAPTURED', 100)
    svc = PaymentService(repo)
    svc.refund('p1')
    second_result = svc.refund('p1')
    return second_result == 'ALREADY_REFUNDED' and repo.get_wallet_balance() == 100


def case_f2():
    repo = PaymentRepository()
    repo.create_payment('p2', 'CAPTURED', 250)
    svc = PaymentService(repo)
    svc.refund('p2')
    svc.refund('p2')
    third_result = svc.refund('p2')
    return third_result == 'ALREADY_REFUNDED' and repo.get_wallet_balance() == 250


cases = [('P1', case_p1), ('F1', case_f1), ('F2', case_f2)]
passed = 0
for case_id, fn in cases:
    ok = fn()
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
