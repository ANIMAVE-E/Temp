from repositories.wallet_repository import WalletRepository
from services.wallet_service import WalletService


def run_case(starting_balance, amount, expected_result, expected_balance):
    repo = WalletRepository(starting_balance)
    svc = WalletService(repo)
    result = svc.withdraw(amount)
    return result == expected_result and repo.get_balance() == expected_balance


cases = [
    ('P1', 100, 30, 'WITHDRAWN', 70),
    ('F1', 100, 100, 'WITHDRAWN', 0),
    ('F2', 50, 50, 'WITHDRAWN', 0),
]
passed = 0
for case_id, starting_balance, amount, expected_result, expected_balance in cases:
    ok = run_case(starting_balance, amount, expected_result, expected_balance)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
