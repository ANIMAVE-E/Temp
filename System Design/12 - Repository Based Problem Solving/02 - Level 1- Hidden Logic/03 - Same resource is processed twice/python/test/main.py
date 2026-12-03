from repositories.idempotency_key_store import IdempotencyKeyStore
from services.payment_service import PaymentService


def run_case(calls, expected_total):
    svc = PaymentService(IdempotencyKeyStore())
    for c in calls:
        svc.process_payment(c['orderId'], c['amount'], c['key'])
    return svc.total_charged == expected_total


cases = [
    ('P1', [{'orderId':1,'amount':50,'key':'k1'}], 50),
    ('F1', [{'orderId':1,'amount':50,'key':'k1'}, {'orderId':1,'amount':50,'key':'k1'}], 50),
    ('F2', [{'orderId':2,'amount':30,'key':'k2'}, {'orderId':2,'amount':30,'key':'k2'}, {'orderId':3,'amount':20,'key':'k3'}], 50),
]
passed = 0
for case_id, calls, expected in cases:
    ok = run_case(calls, expected)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
