import asyncio
from repositories.slot_repository import SlotRepository
from repositories.booking_repository import BookingRepository
from services.booking_service import BookingService


async def attempt(svc, slot_id, user_id):
    try:
        return await svc.book_slot(slot_id, user_id)
    except Exception:
        return None


async def run_case(slot_ids, requests, expected_successes):
    slot_repo = SlotRepository()
    for s in slot_ids:
        slot_repo.add_slot(s)
    svc = BookingService(slot_repo, BookingRepository())
    results = await asyncio.gather(*[attempt(svc, r['slotId'], r['userId']) for r in requests])
    successes = len([r for r in results if r is not None])
    return successes == expected_successes


async def main():
    cases = [
        ('P1', ['S0'], [{'slotId': 'S0', 'userId': 'u1'}], 1),
        ('F1', ['S1'], [{'slotId': 'S1', 'userId': 'u1'}, {'slotId': 'S1', 'userId': 'u2'}, {'slotId': 'S1', 'userId': 'u3'}], 1),
        ('F2', ['S2', 'S3'], [{'slotId': 'S2', 'userId': 'u1'}, {'slotId': 'S2', 'userId': 'u2'}, {'slotId': 'S3', 'userId': 'u3'}, {'slotId': 'S3', 'userId': 'u4'}], 2),
    ]
    passed = 0
    for case_id, slot_ids, requests, expected in cases:
        ok = await run_case(slot_ids, requests, expected)
        if ok:
            passed += 1
        print(('PASS' if ok else 'FAIL') + ' ' + case_id)
    print(f'RESULT {passed}/{len(cases)}')

asyncio.run(main())
