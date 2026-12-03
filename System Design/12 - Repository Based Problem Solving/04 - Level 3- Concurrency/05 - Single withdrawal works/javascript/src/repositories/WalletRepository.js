class WalletRepository {
  constructor(balance) { this.balance = balance; }
  getBalance() { return this.balance; }
  setBalance(balance) { this.balance = balance; }
}
module.exports = { WalletRepository };
