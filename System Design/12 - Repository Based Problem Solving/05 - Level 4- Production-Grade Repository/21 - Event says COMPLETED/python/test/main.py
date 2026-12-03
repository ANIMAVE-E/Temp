from repositories.event_repository import EventRepository
from services.event_service import EventService


def case_p1():
    repo = EventRepository()
    svc = EventService(repo)
    result = svc.notify_order_completion('order1', 'CONFIRMED')
    return result == 'COMPLETED' and repo.get_last_event('order1') == 'COMPLETED'


def case_f1():
    repo = EventRepository()
    svc = EventService(repo)
    result = svc.notify_order_completion('order2', 'CANCELLED')
    return result == 'CANCELLED' and repo.get_last_event('order2') == 'CANCELLED'


def case_f2():
    repo = EventRepository()
    svc = EventService(repo)
    result = svc.notify_order_completion('order3', 'CANCELLED')
    return result == 'CANCELLED' and repo.get_last_event('order3') == 'CANCELLED'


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
