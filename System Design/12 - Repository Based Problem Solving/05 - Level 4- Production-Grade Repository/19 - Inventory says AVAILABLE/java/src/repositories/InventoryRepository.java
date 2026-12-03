import java.util.*;

class InventoryRepository {
  Map<String, Integer> stock = new HashMap<>();

  void setStock(String sku, int qty) { stock.put(sku, qty); }
  int getStock(String sku) { return stock.getOrDefault(sku, 0); }

  boolean decrementStock(String sku, int qty) {
    int current = getStock(sku);
    if (current < qty) return false;
    stock.put(sku, current - qty);
    return true;
  }
}
