from repositories.item_repository import ItemRepository
from services.item_service import ItemService
from models.item import create_item


def run_case(requests, expected_ids):
    repo = ItemRepository()
    by_completion = sorted(requests, key=lambda r: r['delayMs'])
    for r in by_completion:
        repo.save(create_item(r['id'], f"name-{r['id']}"))
    svc = ItemService(repo)
    result = [i['id'] for i in svc.list_items_sorted_by_id()]
    return result == expected_ids


cases = [
    ('P1', [{'id': 'a', 'delayMs': 10}, {'id': 'b', 'delayMs': 20}, {'id': 'c', 'delayMs': 30}], ['a', 'b', 'c']),
    ('F1', [{'id': 'c', 'delayMs': 5}, {'id': 'a', 'delayMs': 15}, {'id': 'b', 'delayMs': 25}], ['a', 'b', 'c']),
    ('F2', [{'id': 'z', 'delayMs': 5}, {'id': 'x', 'delayMs': 10}, {'id': 'y', 'delayMs': 15}, {'id': 'a', 'delayMs': 20}], ['a', 'x', 'y', 'z']),
]
passed = 0
for case_id, requests, expected_ids in cases:
    ok = run_case(requests, expected_ids)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
