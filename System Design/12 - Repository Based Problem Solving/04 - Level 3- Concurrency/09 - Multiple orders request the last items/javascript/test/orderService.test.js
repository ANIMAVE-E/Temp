const { InventoryRepository } = require('./repositories/InventoryRepository');
const { OrderService } = require('./services/OrderService');

async function caseP1() {
  const repo = new InventoryRepository(10);
  const svc = new OrderService(repo);
  const [r1, r2] = await Promise.all([svc.placeOrder(2), svc.placeOrder(2)]);
  const finalStock = await repo.getStock();
  return r1 === 'RESERVED' && r2 === 'RESERVED' && finalStock === 6;
}

async function caseF1() {
  const repo = new InventoryRepository(2);
  const svc = new OrderService(repo);
  const results = await Promise.all([svc.placeOrder(2), svc.placeOrder(2)]);
  const finalStock = await repo.getStock();
  const reservedCount = results.filter((r) => r === 'RESERVED').length;
  const insufficientCount = results.filter((r) => r === 'INSUFFICIENT_STOCK').length;
  return reservedCount === 1 && insufficientCount === 1 && finalStock === 0;
}

async function caseF2() {
  const repo = new InventoryRepository(3);
  const svc = new OrderService(repo);
  const results = await Promise.all([svc.placeOrder(3), svc.placeOrder(2)]);
  const finalStock = await repo.getStock();
  const reservedCount = results.filter((r) => r === 'RESERVED').length;
  const insufficientCount = results.filter((r) => r === 'INSUFFICIENT_STOCK').length;
  return reservedCount === 1 && insufficientCount === 1 && finalStock >= 0;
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
