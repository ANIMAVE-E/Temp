import java.util.*;

class ConsumerService {
  OrderRepository orderRepository;
  Map<String, String> results = new HashMap<>();

  ConsumerService(OrderRepository orderRepository) { this.orderRepository = orderRepository; }

  void handleEvent(String orderId) {
    boolean found = orderRepository.recordExists(orderId);
    results.put(orderId, found ? "FOUND" : "NOT_FOUND");
  }

  String getResult(String orderId) { return results.get(orderId); }
}
