import java.util.*;

class OrderRepository {
  static class Order {
    String status;
    String customerName;
    int amountPaid;
    Order(String status, String customerName, int amountPaid) {
      this.status = status; this.customerName = customerName; this.amountPaid = amountPaid;
    }
  }

  Map<String, Order> orders = new HashMap<>();

  void createOrder(String orderId, String customerName) {
    orders.put(orderId, new Order("PENDING", customerName, 0));
  }
  Order getOrder(String orderId) { return orders.get(orderId); }
  void saveOrder(String orderId, Order order) { orders.put(orderId, order); }
}
