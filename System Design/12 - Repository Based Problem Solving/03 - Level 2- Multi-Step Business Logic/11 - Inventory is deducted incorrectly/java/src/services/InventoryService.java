import java.util.*;

class InventoryService {
  static class Item {
    String productId; int quantity;
    Item(String productId, int quantity) { this.productId = productId; this.quantity = quantity; }
  }

  InventoryRepository inventoryRepository;
  InventoryService(InventoryRepository inventoryRepository) { this.inventoryRepository = inventoryRepository; }

  String deductForOrder(List<Item> items) {
    for (Item item : items) {
      if (inventoryRepository.getStock(item.productId) < item.quantity) {
        return "INSUFFICIENT_STOCK";
      }
      inventoryRepository.deduct(item.productId, item.quantity);
    }
    return "DEDUCTED";
  }
}
