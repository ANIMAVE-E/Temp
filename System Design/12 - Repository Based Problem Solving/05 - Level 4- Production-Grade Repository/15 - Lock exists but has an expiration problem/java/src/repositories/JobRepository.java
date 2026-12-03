import java.util.*;

class JobRepository {
  Map<String, Integer> lockExpiry = new HashMap<>();

  Integer getLockExpiry(String jobId) { return lockExpiry.get(jobId); }
  void setLock(String jobId, int expiresAt) { lockExpiry.put(jobId, expiresAt); }
}
