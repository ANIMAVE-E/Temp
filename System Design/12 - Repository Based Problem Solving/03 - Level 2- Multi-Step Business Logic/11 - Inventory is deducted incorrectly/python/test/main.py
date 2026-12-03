from repositories.inventory_repository import InventoryRepository
from services.inventory_service import InventoryService


def run_case(initial_stock, items, expected_result, expected_stock):
    repo = InventoryRepository(initial_stock)
    svc = InventoryService(repo)
    objs = [{'productId': pid, 'quantity': qty} for pid, qty in items]
    result = svc.deduct_for_order(objs)
    if result != expected_result:
        return False
    for product_id, expected in expected_stock.items():
        if repo.get_stock(product_id) != expected:
            return False
    return True


cases = [
    ('P1', {'w': 5}, [('w', 3)], 'DEDUCTED', {'w': 2}),
    ('F1', {'w': 5}, [('w', 3), ('w', 3)], 'INSUFFICIENT_STOCK', {'w': 5}),
    ('F2', {'w': 5}, [('w', 2), ('w', 2), ('w', 2)], 'INSUFFICIENT_STOCK', {'w': 5}),
]
passed = 0
for case_id, initial_stock, items, expected_result, expected_stock in cases:
    ok = run_case(initial_stock, items, expected_result, expected_stock)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
