from repositories.ticket_repository import TicketRepository
from services.reservation_service import ReservationService


def run_case(pre_reserved, request_tickets, expected_result, expected_availability):
    repo = TicketRepository()
    for t in pre_reserved:
        repo.reserve(t)
    svc = ReservationService(repo)
    result = svc.reserve_tickets(request_tickets)
    if result != expected_result:
        return False
    for ticket_id, expected in expected_availability.items():
        if repo.is_available(ticket_id) != expected:
            return False
    return True


cases = [
    ('P1', [], ['t1', 't2', 't3'], 'RESERVED', {'t1': False, 't2': False, 't3': False}),
    ('F1', ['t3'], ['t1', 't2', 't3'], 'FAILED', {'t1': True, 't2': True, 't3': False}),
    ('F2', ['t4'], ['t1', 't2', 't3', 't4'], 'FAILED', {'t1': True, 't2': True, 't3': True, 't4': False}),
]
passed = 0
for case_id, pre_reserved, request_tickets, expected_result, expected_availability in cases:
    ok = run_case(pre_reserved, request_tickets, expected_result, expected_availability)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
