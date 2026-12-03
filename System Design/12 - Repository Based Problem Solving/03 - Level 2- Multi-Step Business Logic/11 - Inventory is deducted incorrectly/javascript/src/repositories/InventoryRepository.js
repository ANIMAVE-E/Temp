class InventoryRepository {
  constructor(stock) { this.stock = { ...stock }; }
  getStock(productId) { return this.stock[productId] || 0; }
  deduct(productId, quantity) { this.stock[productId] -= quantity; }
}
module.exports = { InventoryRepository };
