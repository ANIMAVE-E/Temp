class PaymentService {
  PaymentRepository paymentRepository;
  PaymentService(PaymentRepository paymentRepository) { this.paymentRepository = paymentRepository; }

  String authorize(String paymentId) {
    if (!"PENDING".equals(paymentRepository.getState(paymentId))) return "INVALID_TRANSITION";
    paymentRepository.setState(paymentId, "AUTHORIZED");
    paymentRepository.setHoldActive(paymentId, true);
    return "AUTHORIZED";
  }

  String cancel(String paymentId) {
    String state = paymentRepository.getState(paymentId);
    if (!"PENDING".equals(state) && !"AUTHORIZED".equals(state)) return "INVALID_TRANSITION";
    paymentRepository.setState(paymentId, "CANCELLED");
    return "CANCELLED";
  }

  String capture(String paymentId) {
    if (!paymentRepository.getHoldActive(paymentId)) return "INVALID_TRANSITION";
    paymentRepository.setState(paymentId, "CAPTURED");
    return "CAPTURED";
  }
}
