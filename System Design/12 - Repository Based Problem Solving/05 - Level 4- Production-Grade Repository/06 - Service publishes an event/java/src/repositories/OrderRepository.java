import java.util.*;

class OrderRepository {
  Set<String> orders = new HashSet<>();

  // A transaction has two moments: when the write is issued, and when
  // it actually commits and becomes visible to readers.
  void startWrite(String orderId) {
    // Represents the transaction beginning; nothing is visible yet.
  }

  void commitWrite(String orderId) {
    orders.add(orderId);
  }

  boolean recordExists(String orderId) {
    return orders.contains(orderId);
  }
}
