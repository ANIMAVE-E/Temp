class PaymentRepository {
  constructor() { this.statuses = new Map(); }

  chargeCard(orderId, amount, cardIsValid) {
    return cardIsValid && amount > 0;
  }

  recordPaymentStatus(orderId, status) { this.statuses.set(orderId, status); }
  getPaymentStatus(orderId) { return this.statuses.has(orderId) ? this.statuses.get(orderId) : null; }
}
module.exports = { PaymentRepository };
