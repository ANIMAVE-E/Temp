class InventoryService {
  InventoryRepository inventoryRepository;
  InventoryService(InventoryRepository inventoryRepository) { this.inventoryRepository = inventoryRepository; }

  // BUG: reserveStock() checks whether there's enough stock and reports
  // RESERVED, but never actually decrements the stock count.
  String reserveStock(String orderId, String sku, int qty) {
    boolean available = inventoryRepository.getStock(sku) >= qty;
    return available ? "RESERVED" : "INSUFFICIENT_STOCK";
  }
}
