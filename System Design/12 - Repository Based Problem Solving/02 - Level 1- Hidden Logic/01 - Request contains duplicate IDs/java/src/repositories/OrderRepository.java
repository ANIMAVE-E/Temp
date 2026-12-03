import java.util.*;

class OrderRepository {
  private final Map<String, Order> orders = new HashMap<>();

  public void addOrder(Order order) {
    orders.put(order.id, order);
  }

  public Order findById(String id) {
    return orders.get(id);
  }
}
