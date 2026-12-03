import java.util.*;

class PaymentRepository {
  Map<String, String> states = new HashMap<>();
  void createPayment(String paymentId, String state) { states.put(paymentId, state); }
  String getState(String paymentId) { return states.get(paymentId); }
  void setState(String paymentId, String state) {
    if (states.containsKey(paymentId)) states.put(paymentId, state);
  }
}
