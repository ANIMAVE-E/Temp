import asyncio
from repositories.seat_repository import SeatRepository
from services.seat_service import SeatService


async def case_p1():
    repo = SeatRepository()
    svc = SeatService(repo)
    r1, r2 = await asyncio.gather(svc.reserve_seat('s0a'), svc.reserve_seat('s0b'))
    return r1 == 'RESERVED' and r2 == 'RESERVED'


async def case_f1():
    repo = SeatRepository()
    svc = SeatService(repo)
    r1, r2 = await asyncio.gather(svc.reserve_seat('s1'), svc.reserve_seat('s1'))
    return sorted([r1, r2]) == ['RESERVED', 'UNAVAILABLE']


async def case_f2():
    repo = SeatRepository()
    svc = SeatService(repo)
    r1, r2 = await asyncio.gather(svc.reserve_seat('s2'), svc.reserve_seat('s2'))
    return sorted([r1, r2]) == ['RESERVED', 'UNAVAILABLE']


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
