const { OrderRepository } = require('./repositories/OrderRepository');
const { WebhookService } = require('./services/WebhookService');

function caseP1() {
  const repo = new OrderRepository();
  repo.createOrder('order1', 'Alice');
  const svc = new WebhookService(repo);
  svc.handleWebhook('order1', 100);
  const order = repo.getOrder('order1');
  return order.status === 'PAID' && order.amountPaid === 100;
}

function caseF1() {
  const repo = new OrderRepository();
  repo.createOrder('order1', 'Alice');
  const svc = new WebhookService(repo);
  svc.handleWebhook('order1', 100);
  const order = repo.getOrder('order1');
  return order.status === 'PAID' && order.amountPaid === 100 && order.customerName === 'Alice';
}

function caseF2() {
  const repo = new OrderRepository();
  repo.createOrder('order2', 'Bob');
  const svc = new WebhookService(repo);
  svc.handleWebhook('order2', 250);
  const order = repo.getOrder('order2');
  return order.status === 'PAID' && order.amountPaid === 250 && order.customerName === 'Bob';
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
