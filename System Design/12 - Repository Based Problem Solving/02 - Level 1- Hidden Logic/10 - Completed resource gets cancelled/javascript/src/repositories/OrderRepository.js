class OrderRepository {
  constructor() { this.orders = {}; }
  save(order) { this.orders[order.id] = order; }
  findById(id) { return this.orders[id] || null; }
}
module.exports = { OrderRepository };
