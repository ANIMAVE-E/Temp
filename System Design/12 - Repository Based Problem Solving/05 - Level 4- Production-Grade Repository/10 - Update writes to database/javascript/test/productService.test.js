const { ProductRepository } = require('./repositories/ProductRepository');
const { ProductService } = require('./services/ProductService');

function caseP1() {
  const repo = new ProductRepository();
  repo.writeToDatabase('p1', 100);
  const svc = new ProductService(repo);
  const updateResult = svc.updatePrice('p1', 150);
  const price = svc.getPrice('p1');
  return updateResult === 'UPDATED' && price === 150;
}

function caseF1() {
  const repo = new ProductRepository();
  repo.writeToDatabase('p1', 100);
  const svc = new ProductService(repo);
  svc.getPrice('p1');
  svc.updatePrice('p1', 150);
  const price = svc.getPrice('p1');
  return price === 150;
}

function caseF2() {
  const repo = new ProductRepository();
  repo.writeToDatabase('p2', 200);
  const svc = new ProductService(repo);
  svc.getPrice('p2');
  svc.getPrice('p2');
  svc.updatePrice('p2', 999);
  const price = svc.getPrice('p2');
  return price === 999;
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
