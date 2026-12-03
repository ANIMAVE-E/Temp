from repositories.job_repository import JobRepository
from services.worker_service import WorkerService


def case_p1():
    repo = JobRepository()
    svc = WorkerService(repo)
    claimed = svc.claim_job('job1', 0, 10)
    return claimed is True


def case_f1():
    repo = JobRepository()
    svc = WorkerService(repo)
    svc.claim_job('job1', 0, 5)
    claimed = svc.claim_job('job1', 10, 5)
    return claimed is True


def case_f2():
    repo = JobRepository()
    svc = WorkerService(repo)
    svc.claim_job('job2', 0, 3)
    claimed = svc.claim_job('job2', 100, 3)
    return claimed is True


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
