// A payment moves through PENDING -> AUTHORIZED -> CAPTURED -> REFUNDED.
// BUG: capture() never checks the payment's current state before
// transitioning it to CAPTURED. It succeeds no matter what state the
// payment was actually in, skipping authorization entirely, capturing
// an already-captured payment again, or even "capturing" a payment
// that was already refunded.
class PaymentService {
  constructor(paymentRepository) {
    this.paymentRepository = paymentRepository;
  }

  authorize(paymentId) {
    if (this.paymentRepository.getState(paymentId) !== 'PENDING') return 'INVALID_TRANSITION';
    this.paymentRepository.setState(paymentId, 'AUTHORIZED');
    return 'AUTHORIZED';
  }

  capture(paymentId) {
    this.paymentRepository.setState(paymentId, 'CAPTURED');
    return 'CAPTURED';
  }

  refund(paymentId) {
    if (this.paymentRepository.getState(paymentId) !== 'CAPTURED') return 'INVALID_TRANSITION';
    this.paymentRepository.setState(paymentId, 'REFUNDED');
    return 'REFUNDED';
  }
}
module.exports = { PaymentService };
