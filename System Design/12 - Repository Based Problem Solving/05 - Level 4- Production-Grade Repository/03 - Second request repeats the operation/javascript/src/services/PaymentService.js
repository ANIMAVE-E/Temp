const { createPaymentRecord } = require('../models/PaymentRecord');
const { round2 } = require('../utils/money');

class PaymentService {
  constructor(keyStore) {
    this.keyStore = keyStore;
    this.totalCharged = 0;
  }

  // BUG: checks whether the key was already processed, then charges — but
  // two concurrent calls with the same key can both pass the check before
  // either one records it, so both charges go through.
  async processPayment(orderId, amount, idempotencyKey) {
    const exists = await this.keyStore.has(idempotencyKey);
    if (exists) {
      return this.keyStore.get(idempotencyKey).totalAfter;
    }
    // Simulates other work (fraud checks, logging) between the check and
    // the write — this is the gap where concurrent retries race.
    await new Promise((resolve) => setTimeout(resolve, 5));
    this.totalCharged = round2(this.totalCharged + amount);
    const record = createPaymentRecord(orderId, amount, idempotencyKey);
    record.totalAfter = this.totalCharged;
    this.keyStore.set(idempotencyKey, record);
    return this.totalCharged;
  }
}
module.exports = { PaymentService };
