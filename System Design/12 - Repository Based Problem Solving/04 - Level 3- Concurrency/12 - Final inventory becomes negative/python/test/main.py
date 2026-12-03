import asyncio
from repositories.inventory_repository import InventoryRepository
from services.order_service import OrderService


async def case_p1():
    repo = InventoryRepository(20)
    svc = OrderService(repo)
    results = await asyncio.gather(*(svc.place_order(3) for _ in range(4)))
    final_stock = await repo.get_stock()
    return all(r == 'RESERVED' for r in results) and final_stock == 8


async def case_f1():
    repo = InventoryRepository(5)
    svc = OrderService(repo)
    results = await asyncio.gather(*(svc.place_order(3) for _ in range(4)))
    final_stock = await repo.get_stock()
    reserved_count = sum(1 for r in results if r == 'RESERVED')
    return final_stock >= 0 and reserved_count == 1 and final_stock == 2


async def case_f2():
    repo = InventoryRepository(8)
    svc = OrderService(repo)
    results = await asyncio.gather(*(svc.place_order(3) for _ in range(4)))
    final_stock = await repo.get_stock()
    reserved_count = sum(1 for r in results if r == 'RESERVED')
    return final_stock >= 0 and reserved_count == 2 and final_stock == 2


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
