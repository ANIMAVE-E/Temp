const { PaymentRepository } = require('./repositories/PaymentRepository');
const { PaymentService } = require('./services/PaymentService');

function caseP1() {
  const repo = new PaymentRepository();
  repo.createPayment('p1', 'PENDING');
  const svc = new PaymentService(repo);
  svc.authorize('p1');
  const result = svc.capture('p1');
  return result === 'CAPTURED' && repo.getState('p1') === 'CAPTURED';
}

function caseF1() {
  const repo = new PaymentRepository();
  repo.createPayment('p1', 'PENDING');
  const svc = new PaymentService(repo);
  const result = svc.capture('p1');
  return result === 'INVALID_TRANSITION' && repo.getState('p1') === 'PENDING';
}

function caseF2() {
  const repo = new PaymentRepository();
  repo.createPayment('p1', 'REFUNDED');
  const svc = new PaymentService(repo);
  const result = svc.capture('p1');
  return result === 'INVALID_TRANSITION' && repo.getState('p1') === 'REFUNDED';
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
