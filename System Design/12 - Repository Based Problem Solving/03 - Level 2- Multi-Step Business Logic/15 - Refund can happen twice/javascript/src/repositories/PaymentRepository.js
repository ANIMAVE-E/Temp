class PaymentRepository {
  constructor() { this.payments = new Map(); this.walletBalance = 0; }
  createPayment(paymentId, state, amount) {
    this.payments.set(paymentId, { state, amount });
  }
  getState(paymentId) {
    const p = this.payments.get(paymentId);
    return p ? p.state : null;
  }
  getAmount(paymentId) {
    const p = this.payments.get(paymentId);
    return p ? p.amount : 0;
  }
  setState(paymentId, state) {
    const p = this.payments.get(paymentId);
    if (p) p.state = state;
  }
  creditWallet(amount) {
    this.walletBalance += amount;
  }
  getWalletBalance() {
    return this.walletBalance;
  }
}
module.exports = { PaymentRepository };
