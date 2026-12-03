from repositories.seat_repository import SeatRepository
from repositories.wallet_repository import WalletRepository
from services.seat_service import SeatService
from services.checkout_service import CheckoutService


def run_case(balance, cost, seat_ids, expected_result, expected_availability):
    seat_repo = SeatRepository()
    wallet = WalletRepository(balance)
    seat_service = SeatService(seat_repo)
    checkout = CheckoutService(seat_service, wallet)
    result = checkout.checkout(seat_ids, cost)
    if result != expected_result:
        return False
    for seat_id, expected in expected_availability.items():
        if seat_repo.is_available(seat_id) != expected:
            return False
    return True


cases = [
    ('P1', 100, 100, ['s1', 's2'], 'SUCCESS', {'s1': False, 's2': False}),
    ('F1', 50, 100, ['s1', 's2'], 'PAYMENT_FAILED', {'s1': True, 's2': True}),
    ('F2', 30, 100, ['s3', 's4'], 'PAYMENT_FAILED', {'s3': True, 's4': True}),
]
passed = 0
for case_id, balance, cost, seat_ids, expected_result, expected_availability in cases:
    ok = run_case(balance, cost, seat_ids, expected_result, expected_availability)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
