from repositories.room_repository import RoomRepository
from services.booking_service import BookingService


def run_case(pre_reserved, request_rooms, expected_result, expected_availability):
    repo = RoomRepository()
    for r in pre_reserved:
        repo.reserve(r)
    svc = BookingService(repo)
    result = svc.book_rooms(request_rooms)
    if result != expected_result:
        return False
    for room_id, expected in expected_availability.items():
        if repo.is_available(room_id) != expected:
            return False
    return True


cases = [
    ('P1', [], ['r1', 'r2', 'r3'], 'RESERVED', {'r1': False, 'r2': False, 'r3': False}),
    ('F1', ['r3'], ['r1', 'r2', 'r3'], 'FAILED', {'r1': True, 'r2': True, 'r3': False}),
    ('F2', ['r4'], ['r1', 'r2', 'r3', 'r4'], 'FAILED', {'r1': True, 'r2': True, 'r3': True, 'r4': False}),
]
passed = 0
for case_id, pre_reserved, request_rooms, expected_result, expected_availability in cases:
    ok = run_case(pre_reserved, request_rooms, expected_result, expected_availability)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
