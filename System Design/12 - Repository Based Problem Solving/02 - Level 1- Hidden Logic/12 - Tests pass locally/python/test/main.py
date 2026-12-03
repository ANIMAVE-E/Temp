from repositories.item_repository import ItemRepository
from services.item_service import ItemService
from models.item import create_item


def run_case(insert_order, expected_ids):
    repo = ItemRepository()
    for item_id in insert_order:
        repo.save(create_item(item_id, f'name-{item_id}'))
    svc = ItemService(repo)
    result = [i['id'] for i in svc.list_items_sorted_by_id()]
    return result == expected_ids


cases = [
    ('P1', ['a', 'b', 'c'], ['a', 'b', 'c']),
    ('F1', ['c', 'a', 'b'], ['a', 'b', 'c']),
    ('F2', ['z', 'x', 'y', 'a'], ['a', 'x', 'y', 'z']),
]
passed = 0
for case_id, insert_order, expected_ids in cases:
    ok = run_case(insert_order, expected_ids)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
