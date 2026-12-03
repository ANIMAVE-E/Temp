class WorkerService {
  constructor(jobRepository) {
    this.jobRepository = jobRepository;
  }

  claimJob(jobId, workerId, currentTime, lockDurationTicks) {
    const lock = this.jobRepository.getLock(jobId);
    if (lock !== null && lock.expiresAt > currentTime) {
      return false;
    }
    this.jobRepository.setLock(jobId, workerId, currentTime + lockDurationTicks);
    return true;
  }

  // BUG: releaseLock() clears the job's lock unconditionally, without
  // checking that the caller is actually the worker who currently holds
  // it. A worker whose earlier claim attempt failed (because someone
  // else already had the job) can still call releaseLock() and rip the
  // lock out from under whoever actually owns it, letting a third worker
  // start processing the same job while the real owner is still working.
  releaseLock(jobId, workerId) {
    this.jobRepository.clearLock(jobId);
    return true;
  }
}
module.exports = { WorkerService };
