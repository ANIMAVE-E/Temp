from repositories.seat_repository import SeatRepository
from services.reservation_service import ReservationService


def run_case(pre_reserved, request_seats, expected_result, expected_availability):
    repo = SeatRepository()
    for s in pre_reserved:
        repo.reserve(s)
    svc = ReservationService(repo)
    result = svc.reserve_seats(request_seats)
    if result != expected_result:
        return False
    for seat_id, expected in expected_availability.items():
        if repo.is_available(seat_id) != expected:
            return False
    return True


cases = [
    ('P1', [], ['s1', 's2', 's3'], 'RESERVED', {'s1': False, 's2': False, 's3': False}),
    ('F1', ['s2'], ['s1', 's2', 's3'], 'FAILED', {'s1': True, 's2': False, 's3': True}),
    ('F2', ['s2', 's4'], ['s1', 's2', 's3', 's4'], 'FAILED', {'s1': True, 's2': False, 's3': True, 's4': False}),
]
passed = 0
for case_id, pre_reserved, request_seats, expected_result, expected_availability in cases:
    ok = run_case(pre_reserved, request_seats, expected_result, expected_availability)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
