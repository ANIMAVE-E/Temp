class JobRepository:
    def __init__(self):
        self.locks = {}

    def is_locked(self, job_id):
        return self.locks.get(job_id, False)

    def set_locked(self, job_id, locked):
        self.locks[job_id] = locked
