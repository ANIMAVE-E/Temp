const { OrderService } = require('./services/OrderService');

function runCase(id, items, expectedSummary) {
  const svc = new OrderService();
  const result = svc.getOrderSummary(items.map(([productId, quantity]) => ({ productId, quantity })));
  const expected = expectedSummary.map(([productId, totalQuantity]) => ({ productId, totalQuantity }));
  return JSON.stringify(result) === JSON.stringify(expected);
}

const cases = [
  { id: 'P1', items: [['w', 2], ['x', 1]], expectedSummary: [['w', 2], ['x', 1]] },
  { id: 'F1', items: [['w', 2], ['w', 3]], expectedSummary: [['w', 5]] },
  { id: 'F2', items: [['w', 1], ['x', 2], ['w', 4]], expectedSummary: [['w', 5], ['x', 2]] },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.items, c.expectedSummary);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
