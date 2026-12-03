import asyncio
from repositories.inventory_repository import InventoryRepository
from services.order_service import OrderService


async def case_p1():
    repo = InventoryRepository(10)
    svc = OrderService(repo)
    results = await asyncio.gather(*(svc.place_order(1) for _ in range(5)))
    final_stock = await repo.get_stock()
    return all(r == 'RESERVED' for r in results) and final_stock == 5


async def case_f1():
    repo = InventoryRepository(2)
    svc = OrderService(repo)
    results = await asyncio.gather(*(svc.place_order(1) for _ in range(5)))
    final_stock = await repo.get_stock()
    reserved_count = sum(1 for r in results if r == 'RESERVED')
    insufficient_count = sum(1 for r in results if r == 'INSUFFICIENT_STOCK')
    return reserved_count == 2 and insufficient_count == 3 and final_stock == 0


async def case_f2():
    repo = InventoryRepository(3)
    svc = OrderService(repo)
    results = await asyncio.gather(*(svc.place_order(1) for _ in range(5)))
    final_stock = await repo.get_stock()
    reserved_count = sum(1 for r in results if r == 'RESERVED')
    insufficient_count = sum(1 for r in results if r == 'INSUFFICIENT_STOCK')
    return reserved_count == 3 and insufficient_count == 2 and final_stock == 0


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
