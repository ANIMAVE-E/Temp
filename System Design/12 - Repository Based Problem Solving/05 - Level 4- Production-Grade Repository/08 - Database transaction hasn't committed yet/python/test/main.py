import asyncio
from repositories.reservation_repository import ReservationRepository
from repositories.event_bus import EventBus
from services.shipping_consumer import ShippingConsumer
from services.reservation_service import ReservationService


def setup():
    reservation_repository = ReservationRepository()
    event_bus = EventBus()
    shipping_consumer = ShippingConsumer(reservation_repository)
    event_bus.subscribe(lambda reservation_id: shipping_consumer.handle_event(reservation_id))
    reservation_service = ReservationService(reservation_repository, event_bus)
    return reservation_repository, shipping_consumer, reservation_service


async def case_p1():
    reservation_repository, shipping_consumer, reservation_service = setup()
    await reservation_service.reserve_stock('res1', 'SKU-1')
    return reservation_repository.get_sku('res1') == 'SKU-1'


async def case_f1():
    reservation_repository, shipping_consumer, reservation_service = setup()
    await reservation_service.reserve_stock('res1', 'SKU-1')
    return shipping_consumer.get_result('res1') == 'SKU-1'


async def case_f2():
    reservation_repository, shipping_consumer, reservation_service = setup()
    await reservation_service.reserve_stock('res2', 'SKU-2')
    return shipping_consumer.get_result('res2') == 'SKU-2'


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
