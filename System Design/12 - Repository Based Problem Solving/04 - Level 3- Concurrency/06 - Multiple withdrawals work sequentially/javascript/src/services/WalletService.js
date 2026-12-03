// BUG: caches the balance once when the service is constructed and
// keeps computing every withdrawal against that same stale cached
// value, instead of re-reading the current balance each time. A single
// withdrawal looks fine, since the cache still matches reality the
// first time, but a second withdrawal right after the first computes
// its result from the ORIGINAL balance again, silently undoing the
// first withdrawal's deduction.
class WalletService {
  constructor(walletRepository) {
    this.walletRepository = walletRepository;
    this.cachedBalance = walletRepository.getBalance();
  }

  withdraw(amount) {
    if (this.cachedBalance < amount) return 'INSUFFICIENT_FUNDS';
    this.walletRepository.setBalance(this.cachedBalance - amount);
    return 'WITHDRAWN';
  }
}
module.exports = { WalletService };
