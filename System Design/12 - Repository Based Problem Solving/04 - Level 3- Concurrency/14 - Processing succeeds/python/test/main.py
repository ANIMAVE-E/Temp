from repositories.job_repository import JobRepository
from services.job_service import JobService


def case_p1():
    repo = JobRepository()
    repo.create_job('job1', 'PENDING')
    svc = JobService(repo)
    result = svc.process_job('job1', 10)
    return result == 'PROCESSED' and repo.get_total_credited() == 10


def case_f1():
    repo = JobRepository()
    repo.create_job('job1', 'PENDING')
    repo.create_job('job2', 'PENDING')
    svc = JobService(repo)
    svc.process_job('job1', 10)
    svc.process_job('job2', 15)
    return repo.get_total_credited() == 25


def case_f2():
    repo = JobRepository()
    repo.create_job('job1', 'PENDING')
    repo.create_job('job2', 'PENDING')
    repo.create_job('job3', 'PENDING')
    svc = JobService(repo)
    svc.process_job('job1', 5)
    svc.process_job('job2', 10)
    svc.process_job('job3', 15)
    return repo.get_total_credited() == 30


cases = [('P1', case_p1), ('F1', case_f1), ('F2', case_f2)]
passed = 0
for case_id, fn in cases:
    ok = fn()
    if ok:
        passed += 1
    print(('PASS' if ok else 'FAIL') + ' ' + case_id)
print(f'RESULT {passed}/{len(cases)}')
