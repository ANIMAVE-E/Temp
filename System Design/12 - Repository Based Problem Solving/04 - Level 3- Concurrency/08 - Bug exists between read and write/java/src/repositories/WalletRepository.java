class WalletRepository {
  int balance;
  WalletRepository(int balance) { this.balance = balance; }
  synchronized int getBalance() { return balance; }
  synchronized void setBalance(int balance) { this.balance = balance; }
}
