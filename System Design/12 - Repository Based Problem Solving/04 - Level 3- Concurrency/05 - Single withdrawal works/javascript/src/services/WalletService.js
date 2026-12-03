// BUG: rejects a withdrawal whenever the balance is less than OR EQUAL
// to the amount, instead of strictly less than. A withdrawal that
// exactly empties the account is a completely valid withdrawal, but
// this treats "you have exactly enough" the same as "you don't have
// enough".
class WalletService {
  constructor(walletRepository) {
    this.walletRepository = walletRepository;
  }

  withdraw(amount) {
    const balance = this.walletRepository.getBalance();
    if (balance <= amount) return 'INSUFFICIENT_FUNDS';
    this.walletRepository.setBalance(balance - amount);
    return 'WITHDRAWN';
  }
}
module.exports = { WalletService };
