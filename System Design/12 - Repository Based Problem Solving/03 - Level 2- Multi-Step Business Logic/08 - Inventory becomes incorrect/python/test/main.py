from repositories.inventory_repository import InventoryRepository
from services.order_service import OrderService


def run_case(script, expected):
    inventory = InventoryRepository()
    order_service = OrderService(inventory)
    order_ids = {}
    for op in script:
        if op['op'] == 'SET':
            inventory.set_stock(op['product'], op['qty'])
        if op['op'] == 'CREATE':
            order_ids[op['label']] = order_service.create_order(op['product'], op['qty'])
        if op['op'] == 'CANCEL':
            order_service.cancel_order(order_ids[op['label']])
    actual = inventory.get_stock(expected['product'])
    return actual == expected['qty']


cases = [
    ('P1', [{'op':'SET','product':'A','qty':100},{'op':'CREATE','label':1,'product':'A','qty':30},{'op':'CREATE','label':2,'product':'A','qty':20}], {'product':'A','qty':50}),
    ('F1', [{'op':'SET','product':'A','qty':100},{'op':'CREATE','label':1,'product':'A','qty':30},{'op':'CREATE','label':2,'product':'A','qty':20},{'op':'CANCEL','label':1}], {'product':'A','qty':80}),
    ('F2', [{'op':'SET','product':'C','qty':200},{'op':'CREATE','label':1,'product':'C','qty':50},{'op':'CANCEL','label':1},{'op':'CREATE','label':2,'product':'C','qty':30}], {'product':'C','qty':170}),
]
passed = 0
for case_id, script, expected in cases:
    ok = run_case(script, expected)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
