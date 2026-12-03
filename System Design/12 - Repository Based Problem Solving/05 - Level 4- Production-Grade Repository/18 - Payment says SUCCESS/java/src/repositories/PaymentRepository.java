import java.util.*;

class PaymentRepository {
  Map<String, String> statuses = new HashMap<>();

  // Simulates an actual call to a payment gateway: only a valid card
  // and a positive amount result in a real charge going through.
  boolean chargeCard(String orderId, int amount, boolean cardIsValid) {
    return cardIsValid && amount > 0;
  }

  void recordPaymentStatus(String orderId, String status) { statuses.put(orderId, status); }
  String getPaymentStatus(String orderId) { return statuses.get(orderId); }
}
