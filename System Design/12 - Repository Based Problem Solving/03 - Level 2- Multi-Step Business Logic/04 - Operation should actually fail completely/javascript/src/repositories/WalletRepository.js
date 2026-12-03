class WalletRepository {
  constructor(balance) { this.balance = balance; }
  getBalance() { return this.balance; }
  charge(amount) {
    if (this.balance < amount) return false;
    this.balance -= amount;
    return true;
  }
}
module.exports = { WalletRepository };
