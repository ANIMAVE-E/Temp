const { createOrder } = require('../models/Order');
const { createIdGenerator } = require('../utils/idGenerator');

class OrderService {
  constructor(inventoryRepository) {
    this.inventoryRepository = inventoryRepository;
    this.orders = {};
    this.nextId = createIdGenerator();
  }

  createOrder(productId, qty) {
    this.inventoryRepository.reduceStock(productId, qty);
    const id = this.nextId();
    this.orders[id] = createOrder(id, productId, qty);
    return id;
  }

  // BUG: marks the order cancelled but never gives the stock back.
  cancelOrder(orderId) {
    const order = this.orders[orderId];
    if (!order || order.status === 'CANCELLED') return false;
    order.status = 'CANCELLED';
    return true;
  }
}
module.exports = { OrderService };
