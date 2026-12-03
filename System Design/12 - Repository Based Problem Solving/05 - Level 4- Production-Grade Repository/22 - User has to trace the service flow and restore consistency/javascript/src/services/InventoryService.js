class InventoryService {
  constructor(inventoryRepository) {
    this.inventoryRepository = inventoryRepository;
  }

  // BUG: reserveStock() checks whether there's enough stock and reports
  // RESERVED, but never actually decrements the stock count.
  reserveStock(orderId, sku, qty) {
    const available = this.inventoryRepository.getStock(sku) >= qty;
    return available ? 'RESERVED' : 'INSUFFICIENT_STOCK';
  }
}
module.exports = { InventoryService };
