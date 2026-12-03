from services.order_service import OrderService


def run_case(items, expected_summary):
    svc = OrderService()
    objs = [{'productId': pid, 'quantity': qty} for pid, qty in items]
    result = svc.get_order_summary(objs)
    expected = [{'productId': pid, 'totalQuantity': qty} for pid, qty in expected_summary]
    return result == expected


cases = [
    ('P1', [('w', 2), ('x', 1)], [('w', 2), ('x', 1)]),
    ('F1', [('w', 2), ('w', 3)], [('w', 5)]),
    ('F2', [('w', 1), ('x', 2), ('w', 4)], [('w', 5), ('x', 2)]),
]
passed = 0
for case_id, items, expected_summary in cases:
    ok = run_case(items, expected_summary)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
