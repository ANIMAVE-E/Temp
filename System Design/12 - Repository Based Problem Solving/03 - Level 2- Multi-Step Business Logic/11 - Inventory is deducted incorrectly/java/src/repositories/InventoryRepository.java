import java.util.*;

class InventoryRepository {
  Map<String, Integer> stock;
  InventoryRepository(Map<String, Integer> stock) { this.stock = new HashMap<>(stock); }
  int getStock(String productId) { return stock.getOrDefault(productId, 0); }
  void deduct(String productId, int quantity) { stock.put(productId, stock.get(productId) - quantity); }
}
