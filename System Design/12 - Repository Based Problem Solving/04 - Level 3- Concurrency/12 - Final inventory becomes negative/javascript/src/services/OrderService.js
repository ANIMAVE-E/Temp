// BUG: checks the available stock, then decrements it, as two separate
// steps with an async gap in between (a real round trip to storage).
// When several orders for a multi-unit quantity race each other, every
// one of them can see the same not-yet-decremented stock and pass
// validation, so the stock ends up decremented far more times than it
// actually had units for, driving it below zero.
class OrderService {
  constructor(inventoryRepository) {
    this.inventoryRepository = inventoryRepository;
  }

  async placeOrder(quantity) {
    const stock = await this.inventoryRepository.getStock();
    if (stock < quantity) return 'INSUFFICIENT_STOCK';
    await this.inventoryRepository.decrementStock(quantity);
    return 'RESERVED';
  }
}
module.exports = { OrderService };
