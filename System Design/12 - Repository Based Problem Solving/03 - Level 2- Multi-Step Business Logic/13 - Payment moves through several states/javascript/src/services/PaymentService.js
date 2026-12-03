// A payment moves through PENDING -> AUTHORIZED -> CAPTURED -> REFUNDED.
// BUG: capture() records the resulting state using the wrong constant
// ('COMPLETE' instead of 'CAPTURED'), so the payment's stored state
// never actually reaches 'CAPTURED', even though capture() itself
// reports success. Anything that later checks for the 'CAPTURED' state
// (like refund) incorrectly treats the payment as never having been
// captured.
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
    if (this.paymentRepository.getState(paymentId) !== 'AUTHORIZED') return 'INVALID_TRANSITION';
    this.paymentRepository.setState(paymentId, 'COMPLETE');
    return 'CAPTURED';
  }

  refund(paymentId) {
    if (this.paymentRepository.getState(paymentId) !== 'CAPTURED') return 'INVALID_TRANSITION';
    this.paymentRepository.setState(paymentId, 'REFUNDED');
    return 'REFUNDED';
  }
}
module.exports = { PaymentService };
