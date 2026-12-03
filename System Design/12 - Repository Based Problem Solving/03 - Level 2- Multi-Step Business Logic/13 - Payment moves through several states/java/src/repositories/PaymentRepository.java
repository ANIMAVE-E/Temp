import java.util.*;

class PaymentRepository {
  Map<String, String> states = new HashMap<>();
  void createPayment(String paymentId) { states.put(paymentId, "PENDING"); }
  String getState(String paymentId) { return states.get(paymentId); }
  void setState(String paymentId, String state) {
    if (states.containsKey(paymentId)) states.put(paymentId, state);
  }
}
