import java.util.*;

class JobRepository {
  Map<String, String> jobs = new HashMap<>();
  int totalCredited = 0;
  Set<String> creditedJobIds = new HashSet<>();

  void createJob(String jobId, String status) { jobs.put(jobId, status); }
  String getStatus(String jobId) { return jobs.get(jobId); }
  void setStatus(String jobId, String status) { jobs.put(jobId, status); }
  void creditAccount(String jobId, int amount) {
    totalCredited += amount;
    creditedJobIds.add(jobId);
  }
  boolean hasBeenCredited(String jobId) { return creditedJobIds.contains(jobId); }
  int getTotalCredited() { return totalCredited; }
}
