// BUG: caches the total-credited amount once when the service is
// constructed and keeps computing every job's credit against that same
// stale cached total, instead of re-reading the current total each
// time. Processing a single job looks fine, since the cache still
// matches reality the first time, but processing a SECOND, different
// job right after computes its result from the ORIGINAL total again,
// silently undoing the first job's credit.
class JobService {
  constructor(jobRepository) {
    this.jobRepository = jobRepository;
    this.cachedTotal = jobRepository.getTotalCredited();
  }

  processJob(jobId, creditAmount) {
    this.jobRepository.setTotalCredited(this.cachedTotal + creditAmount);
    this.jobRepository.setStatus(jobId, 'COMPLETED');
    return 'PROCESSED';
  }
}
module.exports = { JobService };
