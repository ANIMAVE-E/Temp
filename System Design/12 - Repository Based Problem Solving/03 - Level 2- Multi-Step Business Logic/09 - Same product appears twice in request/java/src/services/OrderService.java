import java.util.*;

class OrderService {
  static class Item {
    String productId; int quantity;
    Item(String productId, int quantity) { this.productId = productId; this.quantity = quantity; }
  }

  Map<String, Integer> getMergedQuantities(List<Item> items) {
    Map<String, Integer> merged = new LinkedHashMap<>();
    for (Item item : items) {
      merged.put(item.productId, item.quantity);
    }
    return merged;
  }
}
