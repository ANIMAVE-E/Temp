class InventoryRepository {
  constructor(stock) { this.stock = stock; }

  // Simulates a real network/database round trip: the result comes back
  // on a later tick, not immediately.
  getStock() {
    return new Promise((resolve) => setTimeout(() => resolve(this.stock), 0));
  }

  decrementStock(quantity) {
    return new Promise((resolve) => {
      setTimeout(() => {
        this.stock -= quantity;
        resolve();
      }, 0);
    });
  }
}
module.exports = { InventoryRepository };
