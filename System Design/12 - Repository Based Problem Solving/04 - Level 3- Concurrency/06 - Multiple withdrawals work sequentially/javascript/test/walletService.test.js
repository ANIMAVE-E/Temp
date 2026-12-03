const { WalletRepository } = require('./repositories/WalletRepository');
const { WalletService } = require('./services/WalletService');

function caseP1() {
  const repo = new WalletRepository(100);
  const svc = new WalletService(repo);
  const result = svc.withdraw(30);
  return result === 'WITHDRAWN' && repo.getBalance() === 70;
}

function caseF1() {
  const repo = new WalletRepository(100);
  const svc = new WalletService(repo);
  svc.withdraw(30);
  svc.withdraw(20);
  return repo.getBalance() === 50;
}

function caseF2() {
  const repo = new WalletRepository(100);
  const svc = new WalletService(repo);
  svc.withdraw(10);
  svc.withdraw(20);
  svc.withdraw(30);
  return repo.getBalance() === 40;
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
