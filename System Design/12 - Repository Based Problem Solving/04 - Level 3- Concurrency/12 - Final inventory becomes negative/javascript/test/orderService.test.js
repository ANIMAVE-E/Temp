const { InventoryRepository } = require('./repositories/InventoryRepository');
const { OrderService } = require('./services/OrderService');

async function caseP1() {
  const repo = new InventoryRepository(20);
  const svc = new OrderService(repo);
  const results = await Promise.all([3, 3, 3, 3].map((q) => svc.placeOrder(q)));
  const finalStock = await repo.getStock();
  return results.every((r) => r === 'RESERVED') && finalStock === 8 && finalStock >= 0;
}

async function caseF1() {
  const repo = new InventoryRepository(5);
  const svc = new OrderService(repo);
  const results = await Promise.all([3, 3, 3, 3].map((q) => svc.placeOrder(q)));
  const finalStock = await repo.getStock();
  const reservedCount = results.filter((r) => r === 'RESERVED').length;
  return finalStock >= 0 && reservedCount === 1 && finalStock === 2;
}

async function caseF2() {
  const repo = new InventoryRepository(8);
  const svc = new OrderService(repo);
  const results = await Promise.all([3, 3, 3, 3].map((q) => svc.placeOrder(q)));
  const finalStock = await repo.getStock();
  const reservedCount = results.filter((r) => r === 'RESERVED').length;
  return finalStock >= 0 && reservedCount === 2 && finalStock === 2;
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
