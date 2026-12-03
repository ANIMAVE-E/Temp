class PaymentRepository {
  constructor() { this.payments = new Map(); }
  createPayment(paymentId) {
    this.payments.set(paymentId, { state: 'PENDING' });
  }
  getState(paymentId) {
    const p = this.payments.get(paymentId);
    return p ? p.state : null;
  }
  setState(paymentId, state) {
    const p = this.payments.get(paymentId);
    if (p) p.state = state;
  }
}
module.exports = { PaymentRepository };
