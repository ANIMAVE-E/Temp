class OrderRepository {
  constructor() {
    this.orders = new Map();
    this.totalRevenue = 0;
    this.creditedOrderIds = new Set();
  }
  createOrder(orderId, status) { this.orders.set(orderId, status); }
  getStatus(orderId) { return this.orders.get(orderId) || null; }
  setStatus(orderId, status) { this.orders.set(orderId, status); }
  // Recording an order's revenue is its own durable ledger entry,
  // independent of whatever the order's status field says.
  addRevenue(orderId, amount) {
    this.totalRevenue += amount;
    this.creditedOrderIds.add(orderId);
  }
  hasBeenCredited(orderId) { return this.creditedOrderIds.has(orderId); }
  getTotalRevenue() { return this.totalRevenue; }
}
module.exports = { OrderRepository };
