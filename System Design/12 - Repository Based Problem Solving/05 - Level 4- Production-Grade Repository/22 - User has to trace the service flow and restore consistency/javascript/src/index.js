const { PaymentRepository } = require('./repositories/PaymentRepository');
const { InventoryRepository } = require('./repositories/InventoryRepository');
const { OrderRepository } = require('./repositories/OrderRepository');
const { EventRepository } = require('./repositories/EventRepository');
const { PaymentService } = require('./services/PaymentService');
const { InventoryService } = require('./services/InventoryService');
const { OrderService } = require('./services/OrderService');
const { EventService } = require('./services/EventService');
const { OrderProcessor } = require('./services/OrderProcessor');

const paymentRepository = new PaymentRepository();
const inventoryRepository = new InventoryRepository();
const orderRepository = new OrderRepository();
const eventRepository = new EventRepository();

const paymentService = new PaymentService(paymentRepository);
const inventoryService = new InventoryService(inventoryRepository);
const orderService = new OrderService(orderRepository);
const eventService = new EventService(eventRepository);

const orderProcessor = new OrderProcessor(paymentService, inventoryService, orderService, eventService);

module.exports = {
  paymentRepository, inventoryRepository, orderRepository, eventRepository,
  paymentService, inventoryService, orderService, eventService, orderProcessor,
};
