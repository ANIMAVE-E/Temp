import java.util.*;

class PaymentRepository {
  static class Record {
    String state; int amount;
    Record(String state, int amount) { this.state = state; this.amount = amount; }
  }
  Map<String, Record> payments = new HashMap<>();
  int walletBalance = 0;

  void createPayment(String paymentId, String state, int amount) {
    payments.put(paymentId, new Record(state, amount));
  }
  String getState(String paymentId) {
    Record r = payments.get(paymentId);
    return r != null ? r.state : null;
  }
  int getAmount(String paymentId) {
    Record r = payments.get(paymentId);
    return r != null ? r.amount : 0;
  }
  void setState(String paymentId, String state) {
    Record r = payments.get(paymentId);
    if (r != null) r.state = state;
  }
  void creditWallet(int amount) { walletBalance += amount; }
  int getWalletBalance() { return walletBalance; }
}
