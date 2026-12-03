const { OrderRepository } = require('./repositories/OrderRepository');
const { WebhookService } = require('./services/WebhookService');

const orderRepository = new OrderRepository();
const webhookService = new WebhookService(orderRepository);
module.exports = { orderRepository, webhookService };
