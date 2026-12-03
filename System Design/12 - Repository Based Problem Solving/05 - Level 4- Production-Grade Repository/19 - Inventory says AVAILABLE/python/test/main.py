from repositories.inventory_repository import InventoryRepository
from services.inventory_service import InventoryService


def case_p1():
    repo = InventoryRepository()
    repo.set_stock('sku1', 10)
    svc = InventoryService(repo)
    result = svc.reserve_stock('order1', 'sku1', 10)
    return result == 'RESERVED'


def case_f1():
    repo = InventoryRepository()
    repo.set_stock('sku1', 10)
    svc = InventoryService(repo)
    svc.reserve_stock('order1', 'sku1', 10)
    return repo.get_stock('sku1') == 0


def case_f2():
    repo = InventoryRepository()
    repo.set_stock('sku2', 5)
    svc = InventoryService(repo)
    first = svc.reserve_stock('order1', 'sku2', 5)
    second = svc.reserve_stock('order2', 'sku2', 5)
    return first == 'RESERVED' and second == 'INSUFFICIENT_STOCK'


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
