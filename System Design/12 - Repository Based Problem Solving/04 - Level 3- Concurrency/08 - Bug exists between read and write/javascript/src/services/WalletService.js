// BUG: both deposit() and withdraw() read the balance, then write back
// a new balance, as two separate steps with an async gap in between (a
// real round trip to storage). The defect isn't specific to two
// withdrawals racing each other, it lives in the gap between ANY read
// and its matching write. A deposit and a withdrawal racing each other
// hit the exact same problem: whichever one's write lands last
// overwrites the other's change instead of building on top of it.
class WalletService {
  constructor(walletRepository) {
    this.walletRepository = walletRepository;
  }

  async deposit(amount) {
    const balance = await this.walletRepository.getBalance();
    await this.walletRepository.setBalance(balance + amount);
    return 'DEPOSITED';
  }

  async withdraw(amount) {
    const balance = await this.walletRepository.getBalance();
    if (balance < amount) return 'INSUFFICIENT_FUNDS';
    await this.walletRepository.setBalance(balance - amount);
    return 'WITHDRAWN';
  }
}
module.exports = { WalletService };
