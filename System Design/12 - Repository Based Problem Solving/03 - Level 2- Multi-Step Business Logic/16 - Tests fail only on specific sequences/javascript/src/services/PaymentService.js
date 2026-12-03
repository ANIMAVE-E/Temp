// Authorizing a payment places an authorization hold. Capturing a
// payment is supposed to require that hold to still be legitimately
// active, i.e. the payment must currently be in the AUTHORIZED state.
// BUG: capture() checks the raw holdActive flag instead of the
// payment's actual state. cancel() sets the state to CANCELLED but
// forgets to clear holdActive, so a payment that was authorized, then
// cancelled, still has holdActive stuck at true, letting a later
// capture() succeed on a cancelled payment. A plain authorize-then-
// capture sequence (no cancel involved) is unaffected, so this only
// ever shows up for the specific authorize -> cancel -> capture sequence.
class PaymentService {
  constructor(paymentRepository) {
    this.paymentRepository = paymentRepository;
  }

  authorize(paymentId) {
    if (this.paymentRepository.getState(paymentId) !== 'PENDING') return 'INVALID_TRANSITION';
    this.paymentRepository.setState(paymentId, 'AUTHORIZED');
    this.paymentRepository.setHoldActive(paymentId, true);
    return 'AUTHORIZED';
  }

  cancel(paymentId) {
    const state = this.paymentRepository.getState(paymentId);
    if (state !== 'PENDING' && state !== 'AUTHORIZED') return 'INVALID_TRANSITION';
    this.paymentRepository.setState(paymentId, 'CANCELLED');
    return 'CANCELLED';
  }

  capture(paymentId) {
    if (!this.paymentRepository.getHoldActive(paymentId)) return 'INVALID_TRANSITION';
    this.paymentRepository.setState(paymentId, 'CAPTURED');
    return 'CAPTURED';
  }
}
module.exports = { PaymentService };
