class InventoryRepository {
  constructor() { this.stock = {}; }
  setStock(productId, qty) { this.stock[productId] = qty; }
  getStock(productId) { return this.stock[productId] || 0; }
  reduceStock(productId, qty) { this.stock[productId] = (this.stock[productId] || 0) - qty; }
  restoreStock(productId, qty) { this.stock[productId] = (this.stock[productId] || 0) + qty; }
}
module.exports = { InventoryRepository };
