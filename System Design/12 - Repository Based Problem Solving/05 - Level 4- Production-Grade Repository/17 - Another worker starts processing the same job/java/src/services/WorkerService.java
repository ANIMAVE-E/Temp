class WorkerService {
  JobRepository jobRepository;
  WorkerService(JobRepository jobRepository) { this.jobRepository = jobRepository; }

  boolean claimJob(String jobId, String workerId, int currentTime, int lockDurationTicks) {
    JobRepository.Lock lock = jobRepository.getLock(jobId);
    if (lock != null && lock.expiresAt > currentTime) {
      return false;
    }
    jobRepository.setLock(jobId, workerId, currentTime + lockDurationTicks);
    return true;
  }

  // BUG: releaseLock() clears the job's lock unconditionally, without
  // checking that the caller is actually the worker who currently holds
  // it. A worker whose earlier claim attempt failed (because someone
  // else already had the job) can still call releaseLock() and rip the
  // lock out from under whoever actually owns it, letting a third worker
  // start processing the same job while the real owner is still working.
  boolean releaseLock(String jobId, String workerId) {
    jobRepository.clearLock(jobId);
    return true;
  }
}
