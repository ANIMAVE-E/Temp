class WorkerService {
  JobRepository jobRepository;
  WorkerService(JobRepository jobRepository) { this.jobRepository = jobRepository; }

  // BUG: claimJob() treats the mere presence of a lock record as proof
  // the job is still locked, without checking whether that lock's
  // expiry has already passed. Once a worker locks a job and never
  // releases it (crashes, network partition, whatever), the lock record
  // never goes away, so every future claim attempt is rejected forever,
  // even though the lock itself expired long ago.
  boolean claimJob(String jobId, int currentTime, int lockDurationTicks) {
    Integer expiry = jobRepository.getLockExpiry(jobId);
    if (expiry != null) {
      return false;
    }
    jobRepository.setLock(jobId, currentTime + lockDurationTicks);
    return true;
  }
}
