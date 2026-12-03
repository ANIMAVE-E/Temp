class WalletRepository {
  int balance;
  WalletRepository(int balance) { this.balance = balance; }
  int getBalance() { return balance; }
  boolean charge(int amount) {
    if (balance < amount) return false;
    balance -= amount;
    return true;
  }
}
