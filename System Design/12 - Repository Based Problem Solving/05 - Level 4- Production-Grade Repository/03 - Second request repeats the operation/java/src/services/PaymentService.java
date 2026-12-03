import java.util.concurrent.CyclicBarrier;

class PaymentService {
  IdempotencyKeyStore keyStore;
  double totalCharged = 0;
  CyclicBarrier midBarrier;

  PaymentService(IdempotencyKeyStore keyStore) {
    this.keyStore = keyStore;
  }

  // BUG: checks whether the key was already processed, then charges, but
  // two concurrent calls with the same key can both pass the check before
  // either one records it, so both charges go through.
  double processPayment(int orderId, double amount, String idempotencyKey) throws Exception {
    boolean exists = keyStore.has(idempotencyKey);
    if (exists) {
      return keyStore.get(idempotencyKey).totalAfter;
    }
    Thread.sleep(5);
    if (midBarrier != null) midBarrier.await();
    synchronized (this) {
      totalCharged = MoneyUtil.round2(totalCharged + amount);
    }
    PaymentRecord record = new PaymentRecord(orderId, amount, idempotencyKey);
    record.totalAfter = totalCharged;
    keyStore.set(idempotencyKey, record);
    return totalCharged;
  }
}
