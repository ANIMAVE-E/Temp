class JobService:
    def __init__(self, job_repository):
        self.job_repository = job_repository

    def process_job(self, job_id, credit_amount):
        if self.job_repository.get_status(job_id) == 'COMPLETED':
            return 'ALREADY_PROCESSED'
        self.job_repository.credit_account(job_id, credit_amount)
        self.job_repository.set_status(job_id, 'COMPLETED')
        return 'PROCESSED'
