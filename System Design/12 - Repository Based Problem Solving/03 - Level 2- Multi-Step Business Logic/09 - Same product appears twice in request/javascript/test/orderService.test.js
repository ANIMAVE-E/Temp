const { OrderService } = require('./services/OrderService');

function runCase(id, items, expectedMerged) {
  const svc = new OrderService();
  const result = svc.getMergedQuantities(items.map(([productId, quantity]) => ({ productId, quantity })));
  return JSON.stringify(result) === JSON.stringify(expectedMerged);
}

const cases = [
  { id: 'P1', items: [['w', 2]], expectedMerged: { w: 2 } },
  { id: 'F1', items: [['w', 2], ['w', 3]], expectedMerged: { w: 5 } },
  { id: 'F2', items: [['w', 1], ['x', 2], ['w', 4]], expectedMerged: { w: 5, x: 2 } },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.items, c.expectedMerged);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
