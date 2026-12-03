import java.util.*;

class InventoryRepository {
  Map<String, Integer> stock = new HashMap<>();

  void setStock(String productId, int qty) {
    stock.put(productId, qty);
  }

  int getStock(String productId) {
    return stock.getOrDefault(productId, 0);
  }

  void reduceStock(String productId, int qty) {
    stock.put(productId, getStock(productId) - qty);
  }

  void restoreStock(String productId, int qty) {
    stock.put(productId, getStock(productId) + qty);
  }
}
