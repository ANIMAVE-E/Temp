from repositories.seat_repository import SeatRepository
from services.seat_service import SeatService
from models.seat import create_seat


def run_case(seats, seat_id, user_id, expected):
    repo = SeatRepository()
    for s in seats:
        repo.save(create_seat(s['id'], s['status'], s.get('reservedBy')))
    svc = SeatService(repo)
    result = svc.reserve_seat(seat_id, user_id)
    return result == expected


cases = [
    ('P1', [{'id':'s1','status':'AVAILABLE'}], 's1', 'u1', 'RESERVED'),
    ('F1', [{'id':'s1','status':'RESERVED','reservedBy':'u1'}], 's1', 'u2', 'INVALID_STATE'),
    ('F2', [], 's1', 'u1', 'NOT_FOUND'),
]
passed = 0
for case_id, seats, seat_id, user_id, expected in cases:
    ok = run_case(seats, seat_id, user_id, expected)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
