class JobService {
  JobRepository jobRepository;
  JobService(JobRepository jobRepository) { this.jobRepository = jobRepository; }

  String processJob(String jobId, int creditAmount) {
    if ("COMPLETED".equals(jobRepository.getStatus(jobId))) return "ALREADY_PROCESSED";
    jobRepository.creditAccount(jobId, creditAmount);
    jobRepository.setStatus(jobId, "COMPLETED");
    return "PROCESSED";
  }
}
