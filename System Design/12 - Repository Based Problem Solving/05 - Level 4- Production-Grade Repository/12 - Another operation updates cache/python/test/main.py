from repositories.product_repository import ProductRepository
from services.product_service import ProductService


def case_p1():
    repo = ProductRepository()
    repo.write_to_database('p1', 100)
    svc = ProductService(repo)
    discounted = svc.apply_discount('p1', 10)
    price = svc.get_price('p1')
    return discounted == 90 and price == 90


def case_f1():
    repo = ProductRepository()
    repo.write_to_database('p1', 100)
    svc = ProductService(repo)
    svc.apply_discount('p1', 10)
    db_price = repo.read_from_database('p1')
    return db_price == 90


def case_f2():
    repo = ProductRepository()
    repo.write_to_database('p2', 200)
    svc = ProductService(repo)
    svc.apply_discount('p2', 50)
    repo.evict_from_cache('p2')
    price = svc.get_price('p2')
    return price == 100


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
