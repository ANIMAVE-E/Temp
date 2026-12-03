class WalletService {
  WalletRepository walletRepository;
  WalletService(WalletRepository walletRepository) { this.walletRepository = walletRepository; }

  String withdraw(int amount) {
    int balance = walletRepository.getBalance();
    if (balance <= amount) return "INSUFFICIENT_FUNDS";
    walletRepository.setBalance(balance - amount);
    return "WITHDRAWN";
  }
}
