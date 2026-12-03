// BUG: checks the available stock, then decrements it, as two separate
// steps with an async gap in between (a real round trip to storage).
// If two orders both request the last remaining items at the same
// time, both can see the same not-yet-decremented stock and pass
// validation before either one's decrement actually lands.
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
