// A payment moves through PENDING -> AUTHORIZED -> CAPTURED -> REFUNDED.
// BUG: refund() only rejects payments that are still PENDING or
// AUTHORIZED, it doesn't distinguish "currently CAPTURED" from
// "already REFUNDED". Calling refund() a second time on an
// already-refunded payment passes the check and credits the wallet
// all over again.
class PaymentService {
  constructor(paymentRepository) {
    this.paymentRepository = paymentRepository;
  }

  refund(paymentId) {
    const state = this.paymentRepository.getState(paymentId);
    if (state === 'PENDING' || state === 'AUTHORIZED') return 'INVALID_TRANSITION';
    const amount = this.paymentRepository.getAmount(paymentId);
    this.paymentRepository.creditWallet(amount);
    this.paymentRepository.setState(paymentId, 'REFUNDED');
    return 'REFUNDED';
  }
}
module.exports = { PaymentService };
