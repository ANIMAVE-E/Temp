class WorkerService:
    def __init__(self, job_repository):
        self.job_repository = job_repository

    def claim_job(self, job_id, worker_id, current_time, lock_duration_ticks):
        lock = self.job_repository.get_lock(job_id)
        if lock is not None and lock['expires_at'] > current_time:
            return False
        self.job_repository.set_lock(job_id, worker_id, current_time + lock_duration_ticks)
        return True

    # BUG: release_lock() clears the job's lock unconditionally, without
    # checking that the caller is actually the worker who currently holds
    # it. A worker whose earlier claim attempt failed (because someone
    # else already had the job) can still call release_lock() and rip the
    # lock out from under whoever actually owns it, letting a third
    # worker start processing the same job while the real owner is still
    # working.
    def release_lock(self, job_id, worker_id):
        self.job_repository.clear_lock(job_id)
        return True
