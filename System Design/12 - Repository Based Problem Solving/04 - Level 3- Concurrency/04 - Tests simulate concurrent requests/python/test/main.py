import asyncio
from repositories.ticket_repository import TicketRepository
from services.ticket_service import TicketService


async def case_p1():
    repo = TicketRepository(5)
    svc = TicketService(repo)
    results = await asyncio.gather(svc.buy_ticket(), svc.buy_ticket(), svc.buy_ticket())
    final_count = await repo.get_available_ticket_count()
    return all(r == 'RESERVED' for r in results) and final_count == 2


async def case_f1():
    repo = TicketRepository(2)
    svc = TicketService(repo)
    results = await asyncio.gather(svc.buy_ticket(), svc.buy_ticket(), svc.buy_ticket())
    final_count = await repo.get_available_ticket_count()
    reserved_count = sum(1 for r in results if r == 'RESERVED')
    sold_out_count = sum(1 for r in results if r == 'SOLD_OUT')
    return reserved_count == 2 and sold_out_count == 1 and final_count == 0


async def case_f2():
    repo = TicketRepository(2)
    svc = TicketService(repo)
    results = await asyncio.gather(svc.buy_ticket(), svc.buy_ticket(), svc.buy_ticket())
    final_count = await repo.get_available_ticket_count()
    reserved_count = sum(1 for r in results if r == 'RESERVED')
    sold_out_count = sum(1 for r in results if r == 'SOLD_OUT')
    return reserved_count == 2 and sold_out_count == 1 and final_count == 0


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
