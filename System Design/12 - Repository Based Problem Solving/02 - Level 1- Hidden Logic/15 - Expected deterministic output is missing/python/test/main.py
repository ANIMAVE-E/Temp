from repositories.item_repository import ItemRepository
from services.item_service import ItemService
from models.item import create_item


def run_case(insert_order, expected_id):
    repo = ItemRepository()
    for item_id in insert_order:
        repo.save(create_item(item_id, f'name-{item_id}'))
    svc = ItemService(repo)
    result = svc.get_item_with_lowest_id()
    return result is not None and result['id'] == expected_id


cases = [
    ('P1', ['a', 'b', 'c'], 'a'),
    ('F1', ['c', 'a', 'b'], 'a'),
    ('F2', ['z', 'x', 'y', 'a'], 'a'),
]
passed = 0
for case_id, insert_order, expected_id in cases:
    ok = run_case(insert_order, expected_id)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
