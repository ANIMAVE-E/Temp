import java.util.*;

class OrderRepository {
  Map<String, String> orders = new HashMap<>();
  int totalRevenue = 0;

  void createOrder(String orderId, String status) { orders.put(orderId, status); }
  String getStatus(String orderId) { return orders.get(orderId); }
  void setStatus(String orderId, String status) { orders.put(orderId, status); }
  void addRevenue(int amount) { totalRevenue += amount; }
  int getTotalRevenue() { return totalRevenue; }
}
