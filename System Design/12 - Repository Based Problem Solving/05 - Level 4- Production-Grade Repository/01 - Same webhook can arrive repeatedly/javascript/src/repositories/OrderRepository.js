class OrderRepository {
  constructor() { this.orders = new Map(); this.totalRevenue = 0; }
  createOrder(orderId, status) { this.orders.set(orderId, status); }
  getStatus(orderId) { return this.orders.get(orderId) || null; }
  setStatus(orderId, status) { this.orders.set(orderId, status); }
  addRevenue(amount) { this.totalRevenue += amount; }
  getTotalRevenue() { return this.totalRevenue; }
}
module.exports = { OrderRepository };
