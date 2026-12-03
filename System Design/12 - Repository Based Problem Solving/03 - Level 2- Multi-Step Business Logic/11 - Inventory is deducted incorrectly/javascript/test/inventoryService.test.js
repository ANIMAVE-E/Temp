const { InventoryRepository } = require('./repositories/InventoryRepository');
const { InventoryService } = require('./services/InventoryService');

function runCase(id, initialStock, items, expectedResult, expectedStock) {
  const repo = new InventoryRepository(initialStock);
  const svc = new InventoryService(repo);
  const result = svc.deductForOrder(items.map(([productId, quantity]) => ({ productId, quantity })));
  if (result !== expectedResult) return false;
  for (const productId of Object.keys(expectedStock)) {
    if (repo.getStock(productId) !== expectedStock[productId]) return false;
  }
  return true;
}

const cases = [
  { id: 'P1', initialStock: { w: 5 }, items: [['w', 3]], expectedResult: 'DEDUCTED', expectedStock: { w: 2 } },
  { id: 'F1', initialStock: { w: 5 }, items: [['w', 3], ['w', 3]], expectedResult: 'INSUFFICIENT_STOCK', expectedStock: { w: 5 } },
  { id: 'F2', initialStock: { w: 5 }, items: [['w', 2], ['w', 2], ['w', 2]], expectedResult: 'INSUFFICIENT_STOCK', expectedStock: { w: 5 } },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.initialStock, c.items, c.expectedResult, c.expectedStock);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
