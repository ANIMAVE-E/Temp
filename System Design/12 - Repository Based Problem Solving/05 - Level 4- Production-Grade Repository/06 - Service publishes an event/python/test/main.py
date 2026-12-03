import asyncio
from repositories.order_repository import OrderRepository
from repositories.event_bus import EventBus
from services.consumer_service import ConsumerService
from services.order_service import OrderService


def setup():
    order_repository = OrderRepository()
    event_bus = EventBus()
    consumer_service = ConsumerService(order_repository)
    event_bus.subscribe(lambda order_id: consumer_service.handle_event(order_id))
    order_service = OrderService(order_repository, event_bus)
    return order_repository, consumer_service, order_service


async def case_p1():
    order_repository, consumer_service, order_service = setup()
    await order_service.create_order('order1')
    return order_repository.record_exists('order1') is True


async def case_f1():
    order_repository, consumer_service, order_service = setup()
    await order_service.create_order('order1')
    return consumer_service.get_result('order1') == 'FOUND'


async def case_f2():
    order_repository, consumer_service, order_service = setup()
    await order_service.create_order('order2')
    return consumer_service.get_result('order2') == 'FOUND'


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
