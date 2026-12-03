import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.CyclicBarrier;

class IdempotencyKeyStore {
  Map<String, PaymentRecord> records = new HashMap<>();
  CyclicBarrier readBarrier;

  // Simulates an async lookup (e.g. a DB read) for whether this key exists.
  boolean has(String key) throws Exception {
    Thread.sleep(10);
    boolean result;
    synchronized (this) {
      result = records.containsKey(key);
    }
    if (readBarrier != null) readBarrier.await();
    return result;
  }

  synchronized PaymentRecord get(String key) {
    return records.get(key);
  }

  synchronized void set(String key, PaymentRecord record) {
    records.put(key, record);
  }

  synchronized boolean tryReserve(String key) {
    if (records.containsKey(key)) return false;
    records.put(key, new PaymentRecord(0, 0, key));
    return true;
  }
}
