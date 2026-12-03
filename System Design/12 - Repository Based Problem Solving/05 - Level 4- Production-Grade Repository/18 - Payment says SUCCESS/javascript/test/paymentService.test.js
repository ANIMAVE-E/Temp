const { PaymentRepository } = require('./repositories/PaymentRepository');
const { PaymentService } = require('./services/PaymentService');

function caseP1() {
  const repo = new PaymentRepository();
  const svc = new PaymentService(repo);
  const result = svc.processPayment('order1', 100, true);
  return result === 'SUCCESS' && repo.getPaymentStatus('order1') === 'SUCCESS';
}

function caseF1() {
  const repo = new PaymentRepository();
  const svc = new PaymentService(repo);
  const result = svc.processPayment('order2', 100, false);
  return result === 'FAILED' && repo.getPaymentStatus('order2') === 'FAILED';
}

function caseF2() {
  const repo = new PaymentRepository();
  const svc = new PaymentService(repo);
  const result = svc.processPayment('order3', 0, true);
  return result === 'FAILED' && repo.getPaymentStatus('order3') === 'FAILED';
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
