const { OrderRepository } = require('./repositories/OrderRepository');
const { ShippingService } = require('./services/ShippingService');
const { createOrder } = require('./models/Order');

function runCase(orderIds, existingIds, expectedCounts) {
  const repo = new OrderRepository();
  for (const oid of existingIds) repo.addOrder(createOrder(oid));
  const svc = new ShippingService(repo);
  svc.markShipped(orderIds);
  return existingIds.every(oid => repo.findById(oid).shipmentCount === expectedCounts[oid]);
}

const cases = [
  { id: 'P1', orderIds: ['A', 'B'], existing: ['A', 'B'], expected: { A: 1, B: 1 } },
  { id: 'F1', orderIds: ['A', 'A', 'B'], existing: ['A', 'B'], expected: { A: 1, B: 1 } },
  { id: 'F2', orderIds: ['A', 'A', 'A'], existing: ['A'], expected: { A: 1 } },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.orderIds, c.existing, c.expected);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
