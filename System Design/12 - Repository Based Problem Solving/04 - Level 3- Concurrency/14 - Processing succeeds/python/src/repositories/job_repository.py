class JobRepository:
    def __init__(self):
        self.jobs = {}
        self.total_credited = 0

    def create_job(self, job_id, status):
        self.jobs[job_id] = status

    def get_status(self, job_id):
        return self.jobs.get(job_id)

    def set_status(self, job_id, status):
        self.jobs[job_id] = status

    def get_total_credited(self):
        return self.total_credited

    def set_total_credited(self, amount):
        self.total_credited = amount
