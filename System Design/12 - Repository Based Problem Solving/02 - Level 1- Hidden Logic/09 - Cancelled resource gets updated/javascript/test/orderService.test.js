const { OrderRepository } = require('./repositories/OrderRepository');
const { OrderService } = require('./services/OrderService');
const { createOrder } = require('./models/Order');

function runCase(id, orders, orderId, newAmount, expected) {
  const repo = new OrderRepository();
  for (const o of orders) repo.save(createOrder(o.id, o.status, o.amount));
  const svc = new OrderService(repo);
  const result = svc.updateOrder(orderId, newAmount);
  return result === expected;
}

const cases = [
  { id: 'P1', orders: [{id:'o1', status:'PENDING', amount:100}], orderId:'o1', newAmount:150, expected: 'UPDATED' },
  { id: 'F1', orders: [{id:'o1', status:'CANCELLED', amount:100}], orderId:'o1', newAmount:150, expected: 'INVALID_STATE' },
  { id: 'F2', orders: [], orderId:'o1', newAmount:150, expected: 'NOT_FOUND' },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.orders, c.orderId, c.newAmount, c.expected);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
