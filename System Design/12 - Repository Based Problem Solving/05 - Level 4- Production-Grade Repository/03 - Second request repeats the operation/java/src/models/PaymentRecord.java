class PaymentRecord {
  int orderId;
  double amount;
  String idempotencyKey;
  double totalAfter;

  PaymentRecord(int orderId, double amount, String idempotencyKey) {
    this.orderId = orderId;
    this.amount = amount;
    this.idempotencyKey = idempotencyKey;
  }
}
