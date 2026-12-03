from repositories.job_repository import JobRepository
from services.worker_service import WorkerService


def case_p1():
    repo = JobRepository()
    svc = WorkerService(repo)
    svc.claim_job('job1', 0, 5)
    extended = svc.extend_lock('job1', 3, 10)
    return extended is True


def case_f1():
    repo = JobRepository()
    svc = WorkerService(repo)
    svc.claim_job('job1', 0, 5)
    svc.extend_lock('job1', 3, 10)
    claimed = svc.claim_job('job1', 6, 5)
    return claimed is False


def case_f2():
    repo = JobRepository()
    svc = WorkerService(repo)
    svc.claim_job('job2', 0, 3)
    svc.extend_lock('job2', 2, 20)
    claimed = svc.claim_job('job2', 10, 3)
    return claimed is False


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
