class InventoryService {
  InventoryRepository inventoryRepository;
  InventoryService(InventoryRepository inventoryRepository) { this.inventoryRepository = inventoryRepository; }

  // BUG: reserveStock() checks whether there's enough stock and reports
  // RESERVED, but never actually decrements the stock count. The
  // repository still shows the full quantity as available afterward, so
  // the same units can be "reserved" again and again for different
  // orders even though they were never actually set aside.
  String reserveStock(String orderId, String sku, int qty) {
    boolean available = inventoryRepository.getStock(sku) >= qty;
    return available ? "RESERVED" : "INSUFFICIENT_STOCK";
  }
}
