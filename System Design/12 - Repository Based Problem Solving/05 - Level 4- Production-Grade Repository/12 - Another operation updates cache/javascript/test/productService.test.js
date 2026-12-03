const { ProductRepository } = require('./repositories/ProductRepository');
const { ProductService } = require('./services/ProductService');

function caseP1() {
  const repo = new ProductRepository();
  repo.writeToDatabase('p1', 100);
  const svc = new ProductService(repo);
  const discounted = svc.applyDiscount('p1', 10);
  const price = svc.getPrice('p1');
  return discounted === 90 && price === 90;
}

function caseF1() {
  const repo = new ProductRepository();
  repo.writeToDatabase('p1', 100);
  const svc = new ProductService(repo);
  svc.applyDiscount('p1', 10);
  const dbPrice = repo.readFromDatabase('p1');
  return dbPrice === 90;
}

function caseF2() {
  const repo = new ProductRepository();
  repo.writeToDatabase('p2', 200);
  const svc = new ProductService(repo);
  svc.applyDiscount('p2', 50);
  repo.evictFromCache('p2');
  const price = svc.getPrice('p2');
  return price === 100;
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
