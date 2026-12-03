const { InventoryRepository } = require('./repositories/InventoryRepository');
const { OrderService } = require('./services/OrderService');

function runCase(id, script, expected) {
  const inventory = new InventoryRepository();
  const orderService = new OrderService(inventory);
  const orderIds = {};
  for (const op of script) {
    if (op.op === 'SET') inventory.setStock(op.product, op.qty);
    if (op.op === 'CREATE') orderIds[op.label] = orderService.createOrder(op.product, op.qty);
    if (op.op === 'CANCEL') orderService.cancelOrder(orderIds[op.label]);
  }
  const actual = inventory.getStock(expected.product);
  return actual === expected.qty;
}

const cases = [
  { id: 'P1', script: [{op:'SET',product:'A',qty:100},{op:'CREATE',label:1,product:'A',qty:30},{op:'CREATE',label:2,product:'A',qty:20}], expected: {product:'A', qty:50} },
  { id: 'F1', script: [{op:'SET',product:'A',qty:100},{op:'CREATE',label:1,product:'A',qty:30},{op:'CREATE',label:2,product:'A',qty:20},{op:'CANCEL',label:1}], expected: {product:'A', qty:80} },
  { id: 'F2', script: [{op:'SET',product:'C',qty:200},{op:'CREATE',label:1,product:'C',qty:50},{op:'CANCEL',label:1},{op:'CREATE',label:2,product:'C',qty:30}], expected: {product:'C', qty:170} },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.script, c.expected);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
