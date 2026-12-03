const { OrderService } = require('./services/OrderService');

const orderService = new OrderService();
module.exports = { orderService };
