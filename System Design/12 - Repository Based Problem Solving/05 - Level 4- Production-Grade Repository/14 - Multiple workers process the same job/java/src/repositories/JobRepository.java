import java.util.*;

class JobRepository {
  Map<String, Boolean> locks = new HashMap<>();

  boolean isLocked(String jobId) { return locks.getOrDefault(jobId, false); }
  void setLocked(String jobId, boolean locked) { locks.put(jobId, locked); }
}
