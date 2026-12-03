const { OrderRepository } = require('./repositories/OrderRepository');
const { EventBus } = require('./repositories/EventBus');
const { ConsumerService } = require('./services/ConsumerService');
const { OrderService } = require('./services/OrderService');

const orderRepository = new OrderRepository();
const eventBus = new EventBus();
const consumerService = new ConsumerService(orderRepository);
eventBus.subscribe((orderId) => consumerService.handleEvent(orderId));
const orderService = new OrderService(orderRepository, eventBus);
module.exports = { orderRepository, eventBus, consumerService, orderService };
