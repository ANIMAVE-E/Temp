class WorkerService {
  static class ClaimToken {
    String jobId; boolean wasLockedAtCheck;
    ClaimToken(String jobId, boolean wasLockedAtCheck) { this.jobId = jobId; this.wasLockedAtCheck = wasLockedAtCheck; }
  }

  JobRepository jobRepository;
  WorkerService(JobRepository jobRepository) { this.jobRepository = jobRepository; }

  // A worker's claim attempt: check whether the job is already locked,
  // then (separately) commit to locking it. Split into two steps to
  // represent the gap between a worker's "is this free?" check and its
  // "okay, I'm taking it" write actually landing.
  ClaimToken startClaim(String jobId) {
    return new ClaimToken(jobId, jobRepository.isLocked(jobId));
  }

  // BUG: commitClaim() trusts the check that happened back in startClaim()
  // and never re-checks the lock right before claiming. If another worker's
  // claim landed in between, both workers still believe they got the job.
  boolean commitClaim(ClaimToken token) {
    jobRepository.setLocked(token.jobId, true);
    return !token.wasLockedAtCheck;
  }
}
