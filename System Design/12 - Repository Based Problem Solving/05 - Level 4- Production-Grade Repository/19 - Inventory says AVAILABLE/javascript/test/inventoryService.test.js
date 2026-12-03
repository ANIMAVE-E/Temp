const { InventoryRepository } = require('./repositories/InventoryRepository');
const { InventoryService } = require('./services/InventoryService');

function caseP1() {
  const repo = new InventoryRepository();
  repo.setStock('sku1', 10);
  const svc = new InventoryService(repo);
  const result = svc.reserveStock('order1', 'sku1', 10);
  return result === 'RESERVED';
}

function caseF1() {
  const repo = new InventoryRepository();
  repo.setStock('sku1', 10);
  const svc = new InventoryService(repo);
  svc.reserveStock('order1', 'sku1', 10);
  return repo.getStock('sku1') === 0;
}

function caseF2() {
  const repo = new InventoryRepository();
  repo.setStock('sku2', 5);
  const svc = new InventoryService(repo);
  const first = svc.reserveStock('order1', 'sku2', 5);
  const second = svc.reserveStock('order2', 'sku2', 5);
  return first === 'RESERVED' && second === 'INSUFFICIENT_STOCK';
}

const cases = [
  { id: 'P1', run: caseP1 },
  { id: 'F1', run: caseF1 },
  { id: 'F2', run: caseF2 },
];
let passed = 0;
for (const c of cases) {
  const ok = c.run();
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
