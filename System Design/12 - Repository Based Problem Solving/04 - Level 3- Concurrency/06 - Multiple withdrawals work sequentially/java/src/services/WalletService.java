class WalletService {
  WalletRepository walletRepository;
  int cachedBalance;

  WalletService(WalletRepository walletRepository) {
    this.walletRepository = walletRepository;
    this.cachedBalance = walletRepository.getBalance();
  }

  String withdraw(int amount) {
    if (cachedBalance < amount) return "INSUFFICIENT_FUNDS";
    walletRepository.setBalance(cachedBalance - amount);
    return "WITHDRAWN";
  }
}
