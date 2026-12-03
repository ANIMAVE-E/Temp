from repositories.wallet_repository import WalletRepository
from services.wallet_service import WalletService


def case_p1():
    repo = WalletRepository(100)
    svc = WalletService(repo)
    result = svc.withdraw(30)
    return result == 'WITHDRAWN' and repo.get_balance() == 70


def case_f1():
    repo = WalletRepository(100)
    svc = WalletService(repo)
    svc.withdraw(30)
    svc.withdraw(20)
    return repo.get_balance() == 50


def case_f2():
    repo = WalletRepository(100)
    svc = WalletService(repo)
    svc.withdraw(10)
    svc.withdraw(20)
    svc.withdraw(30)
    return repo.get_balance() == 40


cases = [('P1', case_p1), ('F1', case_f1), ('F2', case_f2)]
passed = 0
for case_id, fn in cases:
    ok = fn()
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
