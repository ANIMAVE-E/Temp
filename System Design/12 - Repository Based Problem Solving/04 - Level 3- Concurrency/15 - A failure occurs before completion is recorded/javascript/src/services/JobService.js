// BUG: checks the job's STATUS field to decide whether it's already
// been processed. The status field is updated in a separate write from
// the credit itself, if a worker crashes (or the write is lost) after
// crediting the account but before the status update commits, the job
// is left looking PENDING again even though it was already credited.
// A retry then sees "not completed" and credits the account a second
// time, because status alone isn't a reliable record of whether the
// side effect already happened.
class JobService {
  constructor(jobRepository) {
    this.jobRepository = jobRepository;
  }

  processJob(jobId, creditAmount) {
    if (this.jobRepository.getStatus(jobId) === 'COMPLETED') return 'ALREADY_PROCESSED';
    this.jobRepository.creditAccount(jobId, creditAmount);
    this.jobRepository.setStatus(jobId, 'COMPLETED');
    return 'PROCESSED';
  }
}
module.exports = { JobService };
