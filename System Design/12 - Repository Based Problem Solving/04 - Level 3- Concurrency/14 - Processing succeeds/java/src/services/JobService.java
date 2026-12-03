class JobService {
  JobRepository jobRepository;
  int cachedTotal;

  JobService(JobRepository jobRepository) {
    this.jobRepository = jobRepository;
    this.cachedTotal = jobRepository.getTotalCredited();
  }

  String processJob(String jobId, int creditAmount) {
    jobRepository.setTotalCredited(cachedTotal + creditAmount);
    jobRepository.setStatus(jobId, "COMPLETED");
    return "PROCESSED";
  }
}
