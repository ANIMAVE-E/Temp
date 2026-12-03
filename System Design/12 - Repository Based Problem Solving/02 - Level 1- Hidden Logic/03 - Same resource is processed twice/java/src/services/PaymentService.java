class PaymentService {
  IdempotencyKeyStore keyStore;
  double totalCharged = 0;

  PaymentService(IdempotencyKeyStore keyStore) {
    this.keyStore = keyStore;
  }

  double processPayment(int orderId, double amount, String idempotencyKey) {
    totalCharged = MoneyUtil.round2(totalCharged + amount);
    keyStore.set(idempotencyKey, orderId);
    return totalCharged;
  }
}
