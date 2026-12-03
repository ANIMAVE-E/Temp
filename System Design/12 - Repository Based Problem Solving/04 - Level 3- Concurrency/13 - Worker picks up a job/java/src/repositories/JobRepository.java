import java.util.*;

class JobRepository {
  Map<String, String> jobs = new HashMap<>();
  int totalCredited = 0;

  void createJob(String jobId, String status) { jobs.put(jobId, status); }
  String getStatus(String jobId) { return jobs.get(jobId); }
  void setStatus(String jobId, String status) { jobs.put(jobId, status); }
  void creditAccount(int amount) { totalCredited += amount; }
  int getTotalCredited() { return totalCredited; }
}
