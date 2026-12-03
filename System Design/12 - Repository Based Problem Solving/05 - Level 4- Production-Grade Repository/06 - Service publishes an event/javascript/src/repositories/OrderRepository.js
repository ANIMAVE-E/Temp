class OrderRepository {
  constructor() { this.orders = new Set(); }

  // Simulates a real database transaction commit: the write only
  // becomes visible on a later tick, not immediately.
  createOrderRecord(orderId) {
    return new Promise((resolve) => {
      setTimeout(() => {
        this.orders.add(orderId);
        resolve();
      }, 0);
    });
  }

  recordExists(orderId) {
    return this.orders.has(orderId);
  }
}
module.exports = { OrderRepository };
