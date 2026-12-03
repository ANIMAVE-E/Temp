// BUG: reads the balance, then writes back balance-minus-amount, as two
// separate steps with an async gap in between (a real round trip to
// storage). Both individual withdrawals are perfectly affordable on
// their own, so both correctly report success, but if two withdrawals
// happen close together, the second one's write is computed from the
// SAME stale balance the first one read, so it overwrites the first
// withdrawal's deduction instead of building on top of it. Money that
// was withdrawn once disappears from the ledger's bookkeeping.
class WalletService {
  constructor(walletRepository) {
    this.walletRepository = walletRepository;
  }

  async withdraw(amount) {
    const balance = await this.walletRepository.getBalance();
    if (balance < amount) return 'INSUFFICIENT_FUNDS';
    await this.walletRepository.setBalance(balance - amount);
    return 'WITHDRAWN';
  }
}
module.exports = { WalletService };
