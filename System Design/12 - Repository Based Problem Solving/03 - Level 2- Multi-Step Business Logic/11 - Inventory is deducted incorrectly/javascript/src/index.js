const { InventoryRepository } = require('./repositories/InventoryRepository');
const { InventoryService } = require('./services/InventoryService');

const inventoryRepository = new InventoryRepository({});
const inventoryService = new InventoryService(inventoryRepository);
module.exports = { inventoryRepository, inventoryService };
