const { PaymentRepository } = require('./repositories/PaymentRepository');
const { InventoryRepository } = require('./repositories/InventoryRepository');
const { OrderRepository } = require('./repositories/OrderRepository');
const { EventRepository } = require('./repositories/EventRepository');
const { PaymentService } = require('./services/PaymentService');
const { InventoryService } = require('./services/InventoryService');
const { OrderService } = require('./services/OrderService');
const { EventService } = require('./services/EventService');
const { OrderProcessor } = require('./services/OrderProcessor');

function buildProcessor() {
  const paymentRepository = new PaymentRepository();
  const inventoryRepository = new InventoryRepository();
  const orderRepository = new OrderRepository();
  const eventRepository = new EventRepository();
  const paymentService = new PaymentService(paymentRepository);
  const inventoryService = new InventoryService(inventoryRepository);
  const orderService = new OrderService(orderRepository);
  const eventService = new EventService(eventRepository);
  const processor = new OrderProcessor(paymentService, inventoryService, orderService, eventService);
  return { inventoryRepository, processor };
}

function caseP1() {
  const { inventoryRepository, processor } = buildProcessor();
  inventoryRepository.setStock('sku1', 10);
  const result = processor.processOrder('order1', 'sku1', 5, 100, true);
  return result.paymentStatus === 'SUCCESS' && result.inventoryStatus === 'RESERVED';
}

function caseF1() {
  const { inventoryRepository, processor } = buildProcessor();
  inventoryRepository.setStock('sku1', 10);
  const result = processor.processOrder('order1', 'sku1', 5, 100, true);
  return result.orderStatus === 'CONFIRMED' && result.eventType === 'COMPLETED';
}

function caseF2() {
  const { inventoryRepository, processor } = buildProcessor();
  inventoryRepository.setStock('sku2', 5);
  const first = processor.processOrder('order1', 'sku2', 5, 100, true);
  const second = processor.processOrder('order2', 'sku2', 5, 100, true);
  return first.inventoryStatus === 'RESERVED' && second.inventoryStatus === 'INSUFFICIENT_STOCK';
}

const cases = [
  { id: 'P1', run: caseP1 },
  { id: 'F1', run: caseF1 },
  { id: 'F2', run: caseF2 },
];
let passed = 0;
for (const c of cases) {
  const ok = c.run();
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
