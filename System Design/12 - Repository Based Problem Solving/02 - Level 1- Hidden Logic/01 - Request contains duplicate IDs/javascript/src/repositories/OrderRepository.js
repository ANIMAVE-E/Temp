class OrderRepository {
  constructor() {
    this.orders = {};
  }
  addOrder(order) {
    this.orders[order.id] = order;
  }
  findById(id) {
    return this.orders[id] || null;
  }
}
module.exports = { OrderRepository };
