from repositories.job_repository import JobRepository
from services.worker_service import WorkerService


def case_p1():
    repo = JobRepository()
    svc = WorkerService(repo)
    token = svc.start_claim('job1')
    claimed = svc.commit_claim(token)
    return claimed is True


def case_f1():
    repo = JobRepository()
    svc = WorkerService(repo)
    token_a = svc.start_claim('job1')
    token_b = svc.start_claim('job1')
    claimed_a = svc.commit_claim(token_a)
    claimed_b = svc.commit_claim(token_b)
    claim_count = (1 if claimed_a else 0) + (1 if claimed_b else 0)
    return claim_count == 1


def case_f2():
    repo = JobRepository()
    svc = WorkerService(repo)
    token_a = svc.start_claim('job2')
    token_b = svc.start_claim('job2')
    token_c = svc.start_claim('job2')
    claimed_a = svc.commit_claim(token_a)
    claimed_b = svc.commit_claim(token_b)
    claimed_c = svc.commit_claim(token_c)
    claim_count = sum(1 for c in [claimed_a, claimed_b, claimed_c] if c)
    return claim_count == 1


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
