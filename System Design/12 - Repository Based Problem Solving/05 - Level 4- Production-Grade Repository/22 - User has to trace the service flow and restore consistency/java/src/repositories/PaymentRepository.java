import java.util.*;

class PaymentRepository {
  Map<String, String> statuses = new HashMap<>();

  boolean chargeCard(String orderId, int amount, boolean cardIsValid) {
    return cardIsValid && amount > 0;
  }

  void recordPaymentStatus(String orderId, String status) { statuses.put(orderId, status); }
  String getPaymentStatus(String orderId) { return statuses.get(orderId); }
}
