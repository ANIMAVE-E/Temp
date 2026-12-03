class JobService:
    def __init__(self, job_repository):
        self.job_repository = job_repository
        self.cached_total = job_repository.get_total_credited()

    def process_job(self, job_id, credit_amount):
        self.job_repository.set_total_credited(self.cached_total + credit_amount)
        self.job_repository.set_status(job_id, 'COMPLETED')
        return 'PROCESSED'
