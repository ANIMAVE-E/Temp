class PaymentService {
  PaymentRepository paymentRepository;
  PaymentService(PaymentRepository paymentRepository) { this.paymentRepository = paymentRepository; }

  String refund(String paymentId) {
    String state = paymentRepository.getState(paymentId);
    if ("PENDING".equals(state) || "AUTHORIZED".equals(state)) return "INVALID_TRANSITION";
    int amount = paymentRepository.getAmount(paymentId);
    paymentRepository.creditWallet(amount);
    paymentRepository.setState(paymentId, "REFUNDED");
    return "REFUNDED";
  }
}
