import java.util.*;

class OrderRepository {
  Map<String, String> orders = new HashMap<>();
  int totalRevenue = 0;
  Set<String> creditedOrderIds = new HashSet<>();

  void createOrder(String orderId, String status) { orders.put(orderId, status); }
  String getStatus(String orderId) { return orders.get(orderId); }
  void setStatus(String orderId, String status) { orders.put(orderId, status); }
  void addRevenue(String orderId, int amount) {
    totalRevenue += amount;
    creditedOrderIds.add(orderId);
  }
  boolean hasBeenCredited(String orderId) { return creditedOrderIds.contains(orderId); }
  int getTotalRevenue() { return totalRevenue; }
}
