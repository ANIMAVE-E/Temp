const { InventoryRepository } = require('./repositories/InventoryRepository');
const { OrderService } = require('./services/OrderService');

// Example wiring for how this service is actually invoked in production.
const inventoryRepository = new InventoryRepository();
const orderService = new OrderService(inventoryRepository);
module.exports = { inventoryRepository, orderService };
