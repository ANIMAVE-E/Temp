import asyncio
from repositories.event_repository import EventRepository
from services.booking_service import BookingService


async def case_p1():
    repo = EventRepository(2)
    svc = BookingService(repo)
    r1, r2 = await asyncio.gather(svc.book_seat(), svc.book_seat())
    final_count = await repo.get_available_seat_count()
    return r1 == 'RESERVED' and r2 == 'RESERVED' and final_count == 0


async def case_f1():
    repo = EventRepository(1)
    svc = BookingService(repo)
    r1, r2 = await asyncio.gather(svc.book_seat(), svc.book_seat())
    final_count = await repo.get_available_seat_count()
    return sorted([r1, r2]) == ['RESERVED', 'SOLD_OUT'] and final_count == 0


async def case_f2():
    repo = EventRepository(1)
    svc = BookingService(repo)
    r1, r2 = await asyncio.gather(svc.book_seat(), svc.book_seat())
    final_count = await repo.get_available_seat_count()
    return sorted([r1, r2]) == ['RESERVED', 'SOLD_OUT'] and final_count == 0


async def main():
    cases = [('P1', case_p1), ('F1', case_f1), ('F2', case_f2)]
    passed = 0
    for case_id, fn in cases:
        ok = await fn()
        if ok:
            passed += 1
        print(('PASS' if ok else 'FAIL') + ' ' + case_id)
    print(f'RESULT {passed}/{len(cases)}')


asyncio.run(main())
