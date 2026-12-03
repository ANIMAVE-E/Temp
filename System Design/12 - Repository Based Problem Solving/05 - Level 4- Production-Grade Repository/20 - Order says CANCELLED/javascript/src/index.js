const { OrderRepository } = require('./repositories/OrderRepository');
const { OrderService } = require('./services/OrderService');

const orderRepository = new OrderRepository();
const orderService = new OrderService(orderRepository);
module.exports = { orderRepository, orderService };
