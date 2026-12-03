class PaymentService {
  constructor(paymentRepository) {
    this.paymentRepository = paymentRepository;
  }

  // BUG: processPayment() calls the gateway but ignores whether the
  // charge actually succeeded, and unconditionally records the payment
  // as SUCCESS. A declined card or an invalid charge amount still
  // results in a payment record that says the customer was charged.
  processPayment(orderId, amount, cardIsValid) {
    this.paymentRepository.chargeCard(orderId, amount, cardIsValid);
    this.paymentRepository.recordPaymentStatus(orderId, 'SUCCESS');
    return 'SUCCESS';
  }
}
module.exports = { PaymentService };
