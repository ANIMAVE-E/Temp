from services.pricing_service import PricingService


def run_case(items, expected_total):
    svc = PricingService()
    objs = [{'productId': pid, 'quantity': qty, 'unitPrice': price} for pid, qty, price in items]
    result = svc.calculate_total(objs)
    return abs(result - expected_total) < 1e-9


cases = [
    ('P1', [('w', 5, 10)], 40),
    ('F1', [('w', 3, 10), ('w', 2, 10)], 40),
    ('F2', [('w', 1, 10), ('w', 1, 10), ('w', 1, 10), ('w', 1, 10), ('w', 1, 10)], 40),
]
passed = 0
for case_id, items, expected_total in cases:
    ok = run_case(items, expected_total)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
