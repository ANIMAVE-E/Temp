// BUG: checks the available stock, then decrements it, as two separate
// steps with an async gap in between (a real round trip to storage). A
// test with just two or three simultaneous orders might still leave
// room for coincidence, but with FIVE simultaneous orders competing
// for only a couple of units, every single one of them can see the
// same not-yet-decremented stock and pass validation, so all of them
// report success even though almost none of them should have.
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
