import java.util.*;

class JobRepository {
  Map<String, String> jobs = new HashMap<>();
  int totalCredited = 0;

  void createJob(String jobId, String status) { jobs.put(jobId, status); }
  String getStatus(String jobId) { return jobs.get(jobId); }
  void setStatus(String jobId, String status) { jobs.put(jobId, status); }
  int getTotalCredited() { return totalCredited; }
  void setTotalCredited(int amount) { totalCredited = amount; }
}
