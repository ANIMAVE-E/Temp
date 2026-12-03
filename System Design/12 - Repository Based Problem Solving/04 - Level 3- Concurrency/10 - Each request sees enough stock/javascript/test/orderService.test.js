const { InventoryRepository } = require('./repositories/InventoryRepository');
const { OrderService } = require('./services/OrderService');

async function caseP1() {
  const repo = new InventoryRepository(10);
  const svc = new OrderService(repo);
  const results = await Promise.all([svc.placeOrder(2), svc.placeOrder(2), svc.placeOrder(2)]);
  const finalStock = await repo.getStock();
  return results.every((r) => r === 'RESERVED') && finalStock === 4;
}

async function caseF1() {
  const repo = new InventoryRepository(4);
  const svc = new OrderService(repo);
  const results = await Promise.all([svc.placeOrder(2), svc.placeOrder(2), svc.placeOrder(2)]);
  const finalStock = await repo.getStock();
  const reservedCount = results.filter((r) => r === 'RESERVED').length;
  const insufficientCount = results.filter((r) => r === 'INSUFFICIENT_STOCK').length;
  return reservedCount === 2 && insufficientCount === 1 && finalStock === 0;
}

async function caseF2() {
  const repo = new InventoryRepository(5);
  const svc = new OrderService(repo);
  const results = await Promise.all([svc.placeOrder(2), svc.placeOrder(2), svc.placeOrder(2)]);
  const finalStock = await repo.getStock();
  const reservedCount = results.filter((r) => r === 'RESERVED').length;
  const insufficientCount = results.filter((r) => r === 'INSUFFICIENT_STOCK').length;
  return reservedCount === 2 && insufficientCount === 1 && finalStock >= 0;
}

async function main() {
  const cases = [
    { id: 'P1', run: caseP1 },
    { id: 'F1', run: caseF1 },
    { id: 'F2', run: caseF2 },
  ];
  let passed = 0;
  for (const c of cases) {
    const ok = await c.run();
    if (ok) passed++;
    console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
  }
  console.log(`RESULT ${passed}/${cases.length}`);
}
main();
