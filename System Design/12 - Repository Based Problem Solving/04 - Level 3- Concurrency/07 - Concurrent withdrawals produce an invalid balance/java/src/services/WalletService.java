import java.util.concurrent.*;

// BUG: reads the balance, then writes back balance-minus-amount, as two
// separate steps with a real round-trip to storage in between (the
// CyclicBarrier stands in for that round-trip delay, forcing every
// concurrent caller to finish its read before any of them proceeds to
// write). Both individual withdrawals are perfectly affordable on their
// own, but if two withdrawals happen together, the second one's write
// is computed from the SAME stale balance the first one read, so it
// overwrites the first withdrawal's deduction instead of building on
// top of it.
class WalletService {
  WalletRepository walletRepository;
  CyclicBarrier barrier;

  WalletService(WalletRepository walletRepository, CyclicBarrier barrier) {
    this.walletRepository = walletRepository;
    this.barrier = barrier;
  }

  String withdraw(int amount) {
    int balance = walletRepository.getBalance();
    try {
      barrier.await();
    } catch (Exception e) {
      throw new RuntimeException(e);
    }
    if (balance < amount) return "INSUFFICIENT_FUNDS";
    walletRepository.setBalance(balance - amount);
    return "WITHDRAWN";
  }
}
