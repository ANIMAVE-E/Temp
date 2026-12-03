import java.util.*;

class JobRepository {
  static class Lock {
    String ownerId; int expiresAt;
    Lock(String ownerId, int expiresAt) { this.ownerId = ownerId; this.expiresAt = expiresAt; }
  }

  Map<String, Lock> locks = new HashMap<>();

  Lock getLock(String jobId) { return locks.get(jobId); }
  void setLock(String jobId, String ownerId, int expiresAt) { locks.put(jobId, new Lock(ownerId, expiresAt)); }
  void clearLock(String jobId) { locks.remove(jobId); }
}
