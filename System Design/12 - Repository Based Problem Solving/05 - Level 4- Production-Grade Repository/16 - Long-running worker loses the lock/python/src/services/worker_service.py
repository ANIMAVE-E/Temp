class WorkerService:
    def __init__(self, job_repository):
        self.job_repository = job_repository

    def claim_job(self, job_id, current_time, lock_duration_ticks):
        expiry = self.job_repository.get_lock_expiry(job_id)
        if expiry is not None and expiry > current_time:
            return False
        self.job_repository.set_lock(job_id, current_time + lock_duration_ticks)
        return True

    # BUG: extend_lock() computes the renewed expiry but never writes it
    # back to the repository. A worker that's still processing a
    # long-running job calls this to push its lock further into the
    # future, believes it succeeded, but the stored expiry never actually
    # changes. Once the original, shorter expiry passes, another worker
    # sees the job as free and starts processing it too, even though the
    # first worker is still legitimately working on it.
    def extend_lock(self, job_id, current_time, additional_ticks):
        expiry = self.job_repository.get_lock_expiry(job_id)
        if expiry is None:
            return False
        new_expiry = current_time + additional_ticks
        return True
