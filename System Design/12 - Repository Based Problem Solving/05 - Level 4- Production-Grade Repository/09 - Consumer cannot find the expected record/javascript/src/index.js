const { OrderRepository } = require('./repositories/OrderRepository');
const { ConsumerService } = require('./services/ConsumerService');

const orderRepository = new OrderRepository();
const consumerService = new ConsumerService(orderRepository);
module.exports = { orderRepository, consumerService };
