const { OrderRepository } = require('./repositories/OrderRepository');
const { EventBus } = require('./repositories/EventBus');
const { ConsumerService } = require('./services/ConsumerService');
const { OrderService } = require('./services/OrderService');

function setup() {
  const orderRepository = new OrderRepository();
  const eventBus = new EventBus();
  const consumerService = new ConsumerService(orderRepository);
  eventBus.subscribe((orderId) => consumerService.handleEvent(orderId));
  const orderService = new OrderService(orderRepository, eventBus);
  return { orderRepository, consumerService, orderService };
}

async function caseP1() {
  const { orderRepository, orderService } = setup();
  await orderService.createOrder('order1');
  return orderRepository.recordExists('order1') === true;
}

async function caseF1() {
  const { consumerService, orderService } = setup();
  await orderService.createOrder('order1');
  return consumerService.getResult('order1') === 'FOUND';
}

async function caseF2() {
  const { consumerService, orderService } = setup();
  await orderService.createOrder('order2');
  return consumerService.getResult('order2') === 'FOUND';
}

async function main() {
  const cases = [
    { id: 'P1', run: caseP1 },
    { id: 'F1', run: caseF1 },
    { id: 'F2', run: caseF2 },
  ];
  let passed = 0;
  for (const c of cases) {
    const ok = await c.run();
    if (ok) passed++;
    console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
  }
  console.log(`RESULT ${passed}/${cases.length}`);
}
main();
