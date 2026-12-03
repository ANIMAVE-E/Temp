from repositories.job_repository import JobRepository
from services.worker_service import WorkerService


def case_p1():
    repo = JobRepository()
    svc = WorkerService(repo)
    claimed_a = svc.claim_job('job1', 'workerA', 0, 100)
    released = svc.release_lock('job1', 'workerA')
    claimed_b = svc.claim_job('job1', 'workerB', 1, 100)
    return claimed_a is True and released is True and claimed_b is True


def case_f1():
    repo = JobRepository()
    svc = WorkerService(repo)
    svc.claim_job('job1', 'workerA', 0, 100)
    svc.claim_job('job1', 'workerB', 1, 100)
    svc.release_lock('job1', 'workerB')
    claimed_c = svc.claim_job('job1', 'workerC', 2, 100)
    return claimed_c is False


def case_f2():
    repo = JobRepository()
    svc = WorkerService(repo)
    svc.claim_job('job2', 'workerX', 0, 50)
    svc.claim_job('job2', 'workerY', 1, 50)
    svc.release_lock('job2', 'workerY')
    claimed_z = svc.claim_job('job2', 'workerZ', 2, 50)
    return claimed_z is False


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
