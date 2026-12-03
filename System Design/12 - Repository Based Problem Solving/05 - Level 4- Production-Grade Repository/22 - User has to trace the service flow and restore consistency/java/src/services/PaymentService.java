class PaymentService {
  PaymentRepository paymentRepository;
  PaymentService(PaymentRepository paymentRepository) { this.paymentRepository = paymentRepository; }

  // BUG: processPayment() calls the gateway but ignores whether the
  // charge actually succeeded, and unconditionally records the payment
  // as SUCCESS.
  String processPayment(String orderId, int amount, boolean cardIsValid) {
    paymentRepository.chargeCard(orderId, amount, cardIsValid);
    paymentRepository.recordPaymentStatus(orderId, "SUCCESS");
    return "SUCCESS";
  }
}
