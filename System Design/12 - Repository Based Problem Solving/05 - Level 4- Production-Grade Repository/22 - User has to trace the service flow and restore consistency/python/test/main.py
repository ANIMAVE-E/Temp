from repositories.payment_repository import PaymentRepository
from repositories.inventory_repository import InventoryRepository
from repositories.order_repository import OrderRepository
from repositories.event_repository import EventRepository
from services.payment_service import PaymentService
from services.inventory_service import InventoryService
from services.order_service import OrderService
from services.event_service import EventService
from services.order_processor import OrderProcessor


def build_processor():
    inventory_repository = InventoryRepository()
    payment_service = PaymentService(PaymentRepository())
    inventory_service = InventoryService(inventory_repository)
    order_service = OrderService(OrderRepository())
    event_service = EventService(EventRepository())
    processor = OrderProcessor(payment_service, inventory_service, order_service, event_service)
    return inventory_repository, processor


def case_p1():
    inventory_repository, processor = build_processor()
    inventory_repository.set_stock('sku1', 10)
    result = processor.process_order('order1', 'sku1', 5, 100, True)
    return result['payment_status'] == 'SUCCESS' and result['inventory_status'] == 'RESERVED'


def case_f1():
    inventory_repository, processor = build_processor()
    inventory_repository.set_stock('sku1', 10)
    result = processor.process_order('order1', 'sku1', 5, 100, True)
    return result['order_status'] == 'CONFIRMED' and result['event_type'] == 'COMPLETED'


def case_f2():
    inventory_repository, processor = build_processor()
    inventory_repository.set_stock('sku2', 5)
    first = processor.process_order('order1', 'sku2', 5, 100, True)
    second = processor.process_order('order2', 'sku2', 5, 100, True)
    return first['inventory_status'] == 'RESERVED' and second['inventory_status'] == 'INSUFFICIENT_STOCK'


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
