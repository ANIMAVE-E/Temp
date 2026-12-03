class JobRepository:
    def __init__(self):
        self.lock_expiry = {}

    def get_lock_expiry(self, job_id):
        return self.lock_expiry.get(job_id)

    def set_lock(self, job_id, expires_at):
        self.lock_expiry[job_id] = expires_at
