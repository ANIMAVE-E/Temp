const { OrderRepository } = require('./repositories/OrderRepository');
const { ConsumerService } = require('./services/ConsumerService');

function caseP1() {
  const repo = new OrderRepository();
  repo.createOrder('order1', 'SKU-1', 0);
  const svc = new ConsumerService(repo);
  const result = svc.handleEvent('order1');
  return result === 'SKU-1';
}

function caseF1() {
  const repo = new OrderRepository();
  repo.createOrder('order1', 'SKU-1', 2);
  const svc = new ConsumerService(repo);
  const result = svc.handleEvent('order1');
  return result === 'SKU-1';
}

function caseF2() {
  const repo = new OrderRepository();
  repo.createOrder('order2', 'SKU-2', 3);
  const svc = new ConsumerService(repo);
  const result = svc.handleEvent('order2');
  return result === 'SKU-2';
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
