import java.util.*;

class PaymentRepository {
  static class Record {
    String state; boolean holdActive;
    Record() { this.state = "PENDING"; this.holdActive = false; }
  }
  Map<String, Record> payments = new HashMap<>();

  void createPayment(String paymentId) { payments.put(paymentId, new Record()); }
  String getState(String paymentId) {
    Record r = payments.get(paymentId);
    return r != null ? r.state : null;
  }
  void setState(String paymentId, String state) {
    Record r = payments.get(paymentId);
    if (r != null) r.state = state;
  }
  boolean getHoldActive(String paymentId) {
    Record r = payments.get(paymentId);
    return r != null && r.holdActive;
  }
  void setHoldActive(String paymentId, boolean holdActive) {
    Record r = payments.get(paymentId);
    if (r != null) r.holdActive = holdActive;
  }
}
