class PaymentRepository {
  constructor() { this.statuses = new Map(); }

  // Simulates an actual call to a payment gateway: only a valid card and
  // a positive amount result in a real charge going through.
  chargeCard(orderId, amount, cardIsValid) {
    return cardIsValid && amount > 0;
  }

  recordPaymentStatus(orderId, status) { this.statuses.set(orderId, status); }
  getPaymentStatus(orderId) { return this.statuses.has(orderId) ? this.statuses.get(orderId) : null; }
}
module.exports = { PaymentRepository };
