import java.util.*;

class OrderRepository {
  Map<String, String> statuses = new HashMap<>();

  void setOrderStatus(String orderId, String status) { statuses.put(orderId, status); }
  String getOrderStatus(String orderId) { return statuses.get(orderId); }
}
