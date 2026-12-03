class WorkerService {
  JobRepository jobRepository;
  WorkerService(JobRepository jobRepository) { this.jobRepository = jobRepository; }

  boolean claimJob(String jobId, int currentTime, int lockDurationTicks) {
    Integer expiry = jobRepository.getLockExpiry(jobId);
    if (expiry != null && expiry > currentTime) {
      return false;
    }
    jobRepository.setLock(jobId, currentTime + lockDurationTicks);
    return true;
  }

  // BUG: extendLock() computes the renewed expiry but never writes it
  // back to the repository. A worker that's still processing a
  // long-running job calls this to push its lock further into the
  // future, believes it succeeded, but the stored expiry never actually
  // changes. Once the original, shorter expiry passes, another worker
  // sees the job as free and starts processing it too, even though the
  // first worker is still legitimately working on it.
  boolean extendLock(String jobId, int currentTime, int additionalTicks) {
    Integer expiry = jobRepository.getLockExpiry(jobId);
    if (expiry == null) return false;
    int newExpiry = currentTime + additionalTicks;
    return true;
  }
}
