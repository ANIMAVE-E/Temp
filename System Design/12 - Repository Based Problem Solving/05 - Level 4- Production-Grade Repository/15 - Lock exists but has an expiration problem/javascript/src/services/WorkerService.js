class WorkerService {
  constructor(jobRepository) {
    this.jobRepository = jobRepository;
  }

  // BUG: claimJob() treats the mere presence of a lock record as proof
  // the job is still locked, without checking whether that lock's
  // expiry has already passed. Once a worker locks a job and never
  // releases it (crashes, network partition, whatever), the lock record
  // never goes away, so every future claim attempt is rejected forever,
  // even though the lock itself expired long ago.
  claimJob(jobId, currentTime, lockDurationTicks) {
    const expiry = this.jobRepository.getLockExpiry(jobId);
    if (expiry !== null) {
      return false;
    }
    this.jobRepository.setLock(jobId, currentTime + lockDurationTicks);
    return true;
  }
}
module.exports = { WorkerService };
