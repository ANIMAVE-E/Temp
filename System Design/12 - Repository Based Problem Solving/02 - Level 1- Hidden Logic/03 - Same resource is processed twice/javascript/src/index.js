const { IdempotencyKeyStore } = require('./repositories/IdempotencyKeyStore');
const { PaymentService } = require('./services/PaymentService');

// Example wiring for how this service is actually invoked in production.
const keyStore = new IdempotencyKeyStore();
const paymentService = new PaymentService(keyStore);
module.exports = { keyStore, paymentService };
