from repositories.user_repository import UserRepository
from services.registration_service import RegistrationService


def attempt(svc, email, name):
    try:
        return svc.register(email, name)
    except Exception:
        return None


def run_case(attempts, expected_count):
    repo = UserRepository()
    svc = RegistrationService(repo)
    for email, name in attempts:
        attempt(svc, email, name)
    return len(repo.users) == expected_count


cases = [
    ('P1', [('a@x.com', 'A'), ('b@x.com', 'B')], 2),
    ('F1', [('a@x.com', 'A'), ('a@x.com', 'A2')], 1),
    ('F2', [('a@x.com', 'A'), ('b@x.com', 'B'), ('a@x.com', 'A2'), ('a@x.com', 'A3')], 2),
]
passed = 0
for case_id, attempts, expected in cases:
    ok = run_case(attempts, expected)
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
