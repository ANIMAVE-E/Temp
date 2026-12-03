// BUG: checks the available stock, then decrements it, as two separate
// steps with an async gap in between (a real round trip to storage). A
// test with only two simultaneous orders can pass by coincidence, but
// with three or more simultaneous orders, every one of them can
// independently see enough stock to satisfy its own request and pass
// validation before any of their decrements actually land, even though
// the combined demand exceeds what's available.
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
