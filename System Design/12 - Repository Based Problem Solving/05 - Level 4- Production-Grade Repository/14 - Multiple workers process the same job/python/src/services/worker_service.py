class WorkerService:
    def __init__(self, job_repository):
        self.job_repository = job_repository

    # A worker's claim attempt: check whether the job is already locked,
    # then (separately) commit to locking it. Split into two steps to
    # represent the gap between a worker's "is this free?" check and its
    # "okay, I'm taking it" write actually landing.
    def start_claim(self, job_id):
        return {'job_id': job_id, 'was_locked_at_check': self.job_repository.is_locked(job_id)}

    # BUG: commit_claim() trusts the check that happened back in
    # start_claim() and never re-checks the lock right before claiming. If
    # another worker's claim landed in between, both workers still believe
    # they got the job.
    def commit_claim(self, token):
        self.job_repository.set_locked(token['job_id'], True)
        return not token['was_locked_at_check']
