function createPaymentRecord(orderId, amount, idempotencyKey) {
  return { orderId, amount, idempotencyKey };
}
module.exports = { createPaymentRecord };
