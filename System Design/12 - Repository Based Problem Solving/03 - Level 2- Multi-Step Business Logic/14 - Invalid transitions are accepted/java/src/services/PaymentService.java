class PaymentService {
  PaymentRepository paymentRepository;
  PaymentService(PaymentRepository paymentRepository) { this.paymentRepository = paymentRepository; }

  String authorize(String paymentId) {
    if (!"PENDING".equals(paymentRepository.getState(paymentId))) return "INVALID_TRANSITION";
    paymentRepository.setState(paymentId, "AUTHORIZED");
    return "AUTHORIZED";
  }

  String capture(String paymentId) {
    paymentRepository.setState(paymentId, "CAPTURED");
    return "CAPTURED";
  }

  String refund(String paymentId) {
    if (!"CAPTURED".equals(paymentRepository.getState(paymentId))) return "INVALID_TRANSITION";
    paymentRepository.setState(paymentId, "REFUNDED");
    return "REFUNDED";
  }
}
