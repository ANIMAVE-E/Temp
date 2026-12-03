const { InventoryRepository } = require('./repositories/InventoryRepository');
const { OrderService } = require('./services/OrderService');

const inventoryRepository = new InventoryRepository(0);
const orderService = new OrderService(inventoryRepository);
module.exports = { inventoryRepository, orderService };
