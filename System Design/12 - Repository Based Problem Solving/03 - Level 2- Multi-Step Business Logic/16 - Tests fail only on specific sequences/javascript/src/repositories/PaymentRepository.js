class PaymentRepository {
  constructor() { this.payments = new Map(); }
  createPayment(paymentId) {
    this.payments.set(paymentId, { state: 'PENDING', holdActive: false });
  }
  getState(paymentId) {
    const p = this.payments.get(paymentId);
    return p ? p.state : null;
  }
  setState(paymentId, state) {
    const p = this.payments.get(paymentId);
    if (p) p.state = state;
  }
  getHoldActive(paymentId) {
    const p = this.payments.get(paymentId);
    return p ? p.holdActive : false;
  }
  setHoldActive(paymentId, holdActive) {
    const p = this.payments.get(paymentId);
    if (p) p.holdActive = holdActive;
  }
}
module.exports = { PaymentRepository };
