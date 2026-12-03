class JobService {
  JobRepository jobRepository;
  JobService(JobRepository jobRepository) { this.jobRepository = jobRepository; }

  String processJob(String jobId, int creditAmount) {
    jobRepository.creditAccount(creditAmount);
    jobRepository.setStatus(jobId, "COMPLETED");
    return "PROCESSED";
  }
}
