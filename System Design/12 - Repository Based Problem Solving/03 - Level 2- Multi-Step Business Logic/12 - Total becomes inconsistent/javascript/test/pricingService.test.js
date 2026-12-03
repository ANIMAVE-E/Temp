const { PricingService } = require('./services/PricingService');

function runCase(id, items, expectedTotal) {
  const svc = new PricingService();
  const result = svc.calculateTotal(items.map(([productId, quantity, unitPrice]) => ({ productId, quantity, unitPrice })));
  return result === expectedTotal;
}

const cases = [
  { id: 'P1', items: [['w', 5, 10]], expectedTotal: 40 },
  { id: 'F1', items: [['w', 3, 10], ['w', 2, 10]], expectedTotal: 40 },
  { id: 'F2', items: [['w', 1, 10], ['w', 1, 10], ['w', 1, 10], ['w', 1, 10], ['w', 1, 10]], expectedTotal: 40 },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.items, c.expectedTotal);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
