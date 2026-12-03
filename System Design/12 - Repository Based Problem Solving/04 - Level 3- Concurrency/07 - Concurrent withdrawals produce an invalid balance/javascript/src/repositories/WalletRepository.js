class WalletRepository {
  constructor(balance) { this.balance = balance; }

  // Simulates a real network/database round trip: the result comes back
  // on a later tick, not immediately.
  getBalance() {
    return new Promise((resolve) => setTimeout(() => resolve(this.balance), 0));
  }

  setBalance(balance) {
    return new Promise((resolve) => {
      setTimeout(() => {
        this.balance = balance;
        resolve();
      }, 0);
    });
  }
}
module.exports = { WalletRepository };
