import java.util.concurrent.*;

// BUG: both deposit() and withdraw() read the balance, then write back
// a new balance, as two separate steps with a real round-trip to
// storage in between (the CyclicBarrier stands in for that round-trip
// delay). The defect isn't specific to two withdrawals racing each
// other, it lives in the gap between ANY read and its matching write.
// A deposit and a withdrawal racing each other hit the exact same
// problem: whichever one's write lands last overwrites the other's
// change instead of building on top of it.
class WalletService {
  WalletRepository walletRepository;
  CyclicBarrier barrier;

  WalletService(WalletRepository walletRepository, CyclicBarrier barrier) {
    this.walletRepository = walletRepository;
    this.barrier = barrier;
  }

  private void awaitBarrier() {
    try {
      barrier.await();
    } catch (Exception e) {
      throw new RuntimeException(e);
    }
  }

  String deposit(int amount) {
    int balance = walletRepository.getBalance();
    awaitBarrier();
    walletRepository.setBalance(balance + amount);
    return "DEPOSITED";
  }

  String withdraw(int amount) {
    int balance = walletRepository.getBalance();
    awaitBarrier();
    if (balance < amount) return "INSUFFICIENT_FUNDS";
    walletRepository.setBalance(balance - amount);
    return "WITHDRAWN";
  }
}
