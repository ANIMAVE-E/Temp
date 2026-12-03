class OrderRepository {
  constructor() { this.orders = new Map(); }
  createOrder(orderId, customerName) {
    this.orders.set(orderId, { status: 'PENDING', customerName, amountPaid: 0 });
  }
  getOrder(orderId) { return this.orders.get(orderId) || null; }
  saveOrder(orderId, order) { this.orders.set(orderId, order); }
}
module.exports = { OrderRepository };
