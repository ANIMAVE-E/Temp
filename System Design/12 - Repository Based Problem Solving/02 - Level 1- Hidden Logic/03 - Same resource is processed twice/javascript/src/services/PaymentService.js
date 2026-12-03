const { createPaymentRecord } = require('../models/PaymentRecord');
const { round2 } = require('../utils/money');

class PaymentService {
  constructor(keyStore) {
    this.keyStore = keyStore;
    this.totalCharged = 0;
  }

  // BUG: missing idempotency check, every call charges again, even retries
  // of the exact same request.
  processPayment(orderId, amount, idempotencyKey) {
    this.totalCharged = round2(this.totalCharged + amount);
    this.keyStore.set(idempotencyKey, createPaymentRecord(orderId, amount, idempotencyKey));
    return this.totalCharged;
  }
}
module.exports = { PaymentService };
