import java.util.*;

class OrderRepository {
  Map<String, OrderModel> orders = new HashMap<>();
  void save(OrderModel o) { orders.put(o.id, o); }
  OrderModel findById(String id) { return orders.get(id); }
}
