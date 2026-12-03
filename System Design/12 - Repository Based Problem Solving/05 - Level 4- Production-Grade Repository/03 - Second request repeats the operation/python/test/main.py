import asyncio
from repositories.idempotency_key_store import IdempotencyKeyStore
from services.payment_service import PaymentService


async def run_case(calls, expected_total):
    svc = PaymentService(IdempotencyKeyStore())
    await asyncio.gather(*[svc.process_payment(c['orderId'], c['amount'], c['key']) for c in calls])
    return svc.total_charged == expected_total


async def main():
    cases = [
        ('P1', [{'orderId': 1, 'amount': 50, 'key': 'k1'}], 50),
        ('F1', [{'orderId': 1, 'amount': 50, 'key': 'k1'}, {'orderId': 1, 'amount': 50, 'key': 'k1'}, {'orderId': 1, 'amount': 50, 'key': 'k1'}], 50),
        ('F2', [{'orderId': 2, 'amount': 30, 'key': 'kA'}, {'orderId': 2, 'amount': 30, 'key': 'kA'}, {'orderId': 3, 'amount': 20, 'key': 'kB'}, {'orderId': 3, 'amount': 20, 'key': 'kB'}], 50),
    ]
    passed = 0
    for case_id, calls, expected in cases:
        ok = await run_case(calls, expected)
        if ok:
            passed += 1
        print(('PASS' if ok else 'FAIL') + ' ' + case_id)
    print(f'RESULT {passed}/{len(cases)}')

asyncio.run(main())
