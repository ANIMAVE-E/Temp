const { PaymentRepository } = require('./repositories/PaymentRepository');
const { PaymentService } = require('./services/PaymentService');

function caseP1() {
  const repo = new PaymentRepository();
  repo.createPayment('p1');
  const svc = new PaymentService(repo);
  const result = svc.authorize('p1');
  return result === 'AUTHORIZED' && repo.getState('p1') === 'AUTHORIZED';
}

function caseF1() {
  const repo = new PaymentRepository();
  repo.createPayment('p1');
  const svc = new PaymentService(repo);
  svc.authorize('p1');
  svc.capture('p1');
  return repo.getState('p1') === 'CAPTURED';
}

function caseF2() {
  const repo = new PaymentRepository();
  repo.createPayment('p1');
  const svc = new PaymentService(repo);
  svc.authorize('p1');
  svc.capture('p1');
  const refundResult = svc.refund('p1');
  return refundResult === 'REFUNDED' && repo.getState('p1') === 'REFUNDED';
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
