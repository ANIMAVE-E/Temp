class WorkerService:
    def __init__(self, job_repository):
        self.job_repository = job_repository

    # BUG: claim_job() treats the mere presence of a lock record as proof
    # the job is still locked, without checking whether that lock's expiry
    # has already passed. Once a worker locks a job and never releases it
    # (crashes, network partition, whatever), the lock record never goes
    # away, so every future claim attempt is rejected forever, even though
    # the lock itself expired long ago.
    def claim_job(self, job_id, current_time, lock_duration_ticks):
        expiry = self.job_repository.get_lock_expiry(job_id)
        if expiry is not None:
            return False
        self.job_repository.set_lock(job_id, current_time + lock_duration_ticks)
        return True
