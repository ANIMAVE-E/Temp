class OrderRepository {
  constructor() { this.statuses = new Map(); }

  setOrderStatus(orderId, status) { this.statuses.set(orderId, status); }
  getOrderStatus(orderId) { return this.statuses.has(orderId) ? this.statuses.get(orderId) : null; }
}
module.exports = { OrderRepository };
