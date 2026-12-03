const { OrderRepository } = require('./repositories/OrderRepository');
const { WebhookService } = require('./services/WebhookService');

function caseP1() {
  const repo = new OrderRepository();
  repo.createOrder('order1', 'PENDING');
  const svc = new WebhookService(repo);
  const result = svc.handleWebhook('order1', 100);
  return result === 'UPDATED' && repo.getTotalRevenue() === 100;
}

function caseF1() {
  const repo = new OrderRepository();
  repo.createOrder('order1', 'PENDING');
  const svc = new WebhookService(repo);
  const first = svc.handleWebhook('order1', 100);
  const secondRetry = svc.handleWebhook('order1', 100);
  const thirdRetry = svc.handleWebhook('order1', 100);
  return (
    first === 'UPDATED' &&
    secondRetry === 'ALREADY_PROCESSED' &&
    thirdRetry === 'ALREADY_PROCESSED' &&
    repo.getTotalRevenue() === 100
  );
}

function caseF2() {
  const repo = new OrderRepository();
  repo.createOrder('order2', 'PENDING');
  const svc = new WebhookService(repo);
  const first = svc.handleWebhook('order2', 300);
  const secondRetry = svc.handleWebhook('order2', 300);
  const thirdRetry = svc.handleWebhook('order2', 300);
  return (
    first === 'UPDATED' &&
    secondRetry === 'ALREADY_PROCESSED' &&
    thirdRetry === 'ALREADY_PROCESSED' &&
    repo.getTotalRevenue() === 300
  );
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
