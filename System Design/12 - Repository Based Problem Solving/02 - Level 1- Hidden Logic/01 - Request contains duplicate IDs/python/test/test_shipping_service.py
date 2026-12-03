from repositories.order_repository import OrderRepository
from services.shipping_service import ShippingService
from models.order import create_order


def run_case(order_ids, existing_ids, expected_counts):
    repo = OrderRepository()
    for oid in existing_ids:
        repo.add_order(create_order(oid))
    svc = ShippingService(repo)
    svc.mark_shipped(order_ids)
    return all(repo.find_by_id(oid)['shipmentCount'] == expected_counts[oid] for oid in existing_ids)


cases = [
    ('P1', ['A', 'B'], ['A', 'B'], {'A': 1, 'B': 1}),
    ('F1', ['A', 'A', 'B'], ['A', 'B'], {'A': 1, 'B': 1}),
    ('F2', ['A', 'A', 'A'], ['A'], {'A': 1}),
]
passed = 0
for case_id, order_ids, existing_ids, expected in cases:
    ok = run_case(order_ids, existing_ids, expected)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
