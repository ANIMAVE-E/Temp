from repositories.product_repository import ProductRepository
from services.product_service import ProductService


def case_p1():
    repo = ProductRepository()
    repo.write_to_database('p1', 100)
    svc = ProductService(repo)
    token = svc.start_read('p1')
    value = svc.commit_read(token)
    return value == 100 and svc.get_price('p1') == 100


def case_f1():
    repo = ProductRepository()
    repo.write_to_database('p1', 100)
    svc = ProductService(repo)
    token = svc.start_read('p1')
    svc.update_price('p1', 150)
    svc.commit_read(token)
    final_price = svc.get_price('p1')
    return final_price == 150


def case_f2():
    repo = ProductRepository()
    repo.write_to_database('p2', 200)
    svc = ProductService(repo)
    token = svc.start_read('p2')
    svc.update_price('p2', 999)
    svc.commit_read(token)
    final_price = svc.get_price('p2')
    return final_price == 999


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
