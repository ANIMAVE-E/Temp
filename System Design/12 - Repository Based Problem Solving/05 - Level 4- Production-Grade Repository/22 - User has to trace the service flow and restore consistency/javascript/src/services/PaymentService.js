class PaymentService {
  constructor(paymentRepository) {
    this.paymentRepository = paymentRepository;
  }

  // BUG: processPayment() calls the gateway but ignores whether the
  // charge actually succeeded, and unconditionally records the payment
  // as SUCCESS.
  processPayment(orderId, amount, cardIsValid) {
    this.paymentRepository.chargeCard(orderId, amount, cardIsValid);
    this.paymentRepository.recordPaymentStatus(orderId, 'SUCCESS');
    return 'SUCCESS';
  }
}
module.exports = { PaymentService };
