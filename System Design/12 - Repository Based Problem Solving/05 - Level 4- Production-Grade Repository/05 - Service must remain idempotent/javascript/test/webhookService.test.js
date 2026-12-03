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
  svc.handleWebhook('order1', 100);
  // Simulate a crash: the revenue landed, but the status update to
  // PAID was lost, so the order looks PENDING again.
  repo.setStatus('order1', 'PENDING');
  const retryResult = svc.handleWebhook('order1', 100);
  return retryResult === 'ALREADY_PROCESSED' && repo.getTotalRevenue() === 100;
}

function caseF2() {
  const repo = new OrderRepository();
  repo.createOrder('order2', 'PENDING');
  const svc = new WebhookService(repo);
  svc.handleWebhook('order2', 250);
  repo.setStatus('order2', 'PENDING');
  const retryResult = svc.handleWebhook('order2', 250);
  return retryResult === 'ALREADY_PROCESSED' && repo.getTotalRevenue() === 250;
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
