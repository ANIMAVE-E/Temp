class JobRepository:
    def __init__(self):
        self.jobs = {}
        self.total_credited = 0
        self.credited_job_ids = set()

    def create_job(self, job_id, status):
        self.jobs[job_id] = status

    def get_status(self, job_id):
        return self.jobs.get(job_id)

    def set_status(self, job_id, status):
        self.jobs[job_id] = status

    def credit_account(self, job_id, amount):
        self.total_credited += amount
        self.credited_job_ids.add(job_id)

    def has_been_credited(self, job_id):
        return job_id in self.credited_job_ids

    def get_total_credited(self):
        return self.total_credited
