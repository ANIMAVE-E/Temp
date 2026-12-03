const { OrderRepository } = require('./repositories/OrderRepository');
const { ShippingService } = require('./services/ShippingService');

// Example wiring for how this service is actually invoked in production.
const orderRepository = new OrderRepository();
const shippingService = new ShippingService(orderRepository);
module.exports = { orderRepository, shippingService };
