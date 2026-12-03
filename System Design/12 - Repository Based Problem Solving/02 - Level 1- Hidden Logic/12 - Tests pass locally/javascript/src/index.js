const { ItemRepository } = require('./repositories/ItemRepository');
const { ItemService } = require('./services/ItemService');

const itemRepository = new ItemRepository();
const itemService = new ItemService(itemRepository);
module.exports = { itemRepository, itemService };
