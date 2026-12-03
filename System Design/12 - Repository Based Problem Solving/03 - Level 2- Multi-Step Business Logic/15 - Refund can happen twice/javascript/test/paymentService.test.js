const { PaymentRepository } = require('./repositories/PaymentRepository');
const { PaymentService } = require('./services/PaymentService');

function caseP1() {
  const repo = new PaymentRepository();
  repo.createPayment('p1', 'CAPTURED', 100);
  const svc = new PaymentService(repo);
  const result = svc.refund('p1');
  return result === 'REFUNDED' && repo.getWalletBalance() === 100;
}

function caseF1() {
  const repo = new PaymentRepository();
  repo.createPayment('p1', 'CAPTURED', 100);
  const svc = new PaymentService(repo);
  svc.refund('p1');
  const secondResult = svc.refund('p1');
  return secondResult === 'ALREADY_REFUNDED' && repo.getWalletBalance() === 100;
}

function caseF2() {
  const repo = new PaymentRepository();
  repo.createPayment('p2', 'CAPTURED', 250);
  const svc = new PaymentService(repo);
  svc.refund('p2');
  svc.refund('p2');
  const thirdResult = svc.refund('p2');
  return thirdResult === 'ALREADY_REFUNDED' && repo.getWalletBalance() === 250;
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
