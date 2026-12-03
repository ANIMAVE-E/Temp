// A job queue worker picks up a job, applies its credit to the user's
// account, and marks it COMPLETED. Two different workers can end up
// picking up the same job (a duplicate delivery from the queue, a
// retry that races the original attempt, etc).
// BUG: processJob() never checks whether the job has already been
// picked up and completed before applying the credit, so if a second
// worker processes the same job, the credit is applied all over again.
class JobService {
  constructor(jobRepository) {
    this.jobRepository = jobRepository;
  }

  processJob(jobId, creditAmount) {
    this.jobRepository.creditAccount(creditAmount);
    this.jobRepository.setStatus(jobId, 'COMPLETED');
    return 'PROCESSED';
  }
}
module.exports = { JobService };
