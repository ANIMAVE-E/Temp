const { PaymentRepository } = require('./repositories/PaymentRepository');
const { PaymentService } = require('./services/PaymentService');

const paymentRepository = new PaymentRepository();
const paymentService = new PaymentService(paymentRepository);
module.exports = { paymentRepository, paymentService };
