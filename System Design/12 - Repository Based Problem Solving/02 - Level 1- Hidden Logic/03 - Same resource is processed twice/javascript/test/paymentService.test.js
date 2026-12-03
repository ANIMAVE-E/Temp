const { IdempotencyKeyStore } = require('./repositories/IdempotencyKeyStore');
const { PaymentService } = require('./services/PaymentService');

function runCase(id, calls, expectedTotal) {
  const svc = new PaymentService(new IdempotencyKeyStore());
  for (const c of calls) svc.processPayment(c.orderId, c.amount, c.key);
  return svc.totalCharged === expectedTotal;
}

const cases = [
  { id: 'P1', calls: [{orderId:1, amount:50, key:'k1'}], expectedTotal: 50 },
  { id: 'F1', calls: [{orderId:1, amount:50, key:'k1'}, {orderId:1, amount:50, key:'k1'}], expectedTotal: 50 },
  { id: 'F2', calls: [{orderId:2, amount:30, key:'k2'}, {orderId:2, amount:30, key:'k2'}, {orderId:3, amount:20, key:'k3'}], expectedTotal: 50 },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.calls, c.expectedTotal);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
