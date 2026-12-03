class JobRepository:
    def __init__(self):
        self.locks = {}

    def get_lock(self, job_id):
        return self.locks.get(job_id)

    def set_lock(self, job_id, owner_id, expires_at):
        self.locks[job_id] = {'owner_id': owner_id, 'expires_at': expires_at}

    def clear_lock(self, job_id):
        self.locks.pop(job_id, None)
