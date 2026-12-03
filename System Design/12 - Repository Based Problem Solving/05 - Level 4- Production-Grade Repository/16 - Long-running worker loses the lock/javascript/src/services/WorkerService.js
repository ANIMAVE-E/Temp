class WorkerService {
  constructor(jobRepository) {
    this.jobRepository = jobRepository;
  }

  claimJob(jobId, currentTime, lockDurationTicks) {
    const expiry = this.jobRepository.getLockExpiry(jobId);
    if (expiry !== null && expiry > currentTime) {
      return false;
    }
    this.jobRepository.setLock(jobId, currentTime + lockDurationTicks);
    return true;
  }

  // BUG: extendLock() computes the renewed expiry but never writes it
  // back to the repository. A worker that's still processing a
  // long-running job calls this to push its lock further into the
  // future, believes it succeeded, but the stored expiry never actually
  // changes. Once the original, shorter expiry passes, another worker
  // sees the job as free and starts processing it too, even though the
  // first worker is still legitimately working on it.
  extendLock(jobId, currentTime, additionalTicks) {
    const expiry = this.jobRepository.getLockExpiry(jobId);
    if (expiry === null) return false;
    const newExpiry = currentTime + additionalTicks;
    return true;
  }
}
module.exports = { WorkerService };
