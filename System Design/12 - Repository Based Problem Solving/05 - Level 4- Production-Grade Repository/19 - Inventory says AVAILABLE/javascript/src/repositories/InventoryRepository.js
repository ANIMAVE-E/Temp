class InventoryRepository {
  constructor() { this.stock = new Map(); }

  setStock(sku, qty) { this.stock.set(sku, qty); }
  getStock(sku) { return this.stock.has(sku) ? this.stock.get(sku) : 0; }

  decrementStock(sku, qty) {
    const current = this.getStock(sku);
    if (current < qty) return false;
    this.stock.set(sku, current - qty);
    return true;
  }
}
module.exports = { InventoryRepository };
