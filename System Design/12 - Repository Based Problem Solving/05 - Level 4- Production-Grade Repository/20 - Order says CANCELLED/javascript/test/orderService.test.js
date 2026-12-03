const { OrderRepository } = require('./repositories/OrderRepository');
const { OrderService } = require('./services/OrderService');

function caseP1() {
  const repo = new OrderRepository();
  const svc = new OrderService(repo);
  const status = svc.finalizeOrder('order1', false, false);
  return status === 'CANCELLED' && repo.getOrderStatus('order1') === 'CANCELLED';
}

function caseF1() {
  const repo = new OrderRepository();
  const svc = new OrderService(repo);
  const status = svc.finalizeOrder('order2', true, true);
  return status === 'CONFIRMED' && repo.getOrderStatus('order2') === 'CONFIRMED';
}

function caseF2() {
  const repo = new OrderRepository();
  const svc = new OrderService(repo);
  const status = svc.finalizeOrder('order3', true, true);
  return status === 'CONFIRMED' && repo.getOrderStatus('order3') === 'CONFIRMED';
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
