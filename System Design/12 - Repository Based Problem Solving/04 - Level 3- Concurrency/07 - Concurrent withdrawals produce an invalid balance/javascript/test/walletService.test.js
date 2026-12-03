const { WalletRepository } = require('./repositories/WalletRepository');
const { WalletService } = require('./services/WalletService');

async function caseP1() {
  const repo = new WalletRepository(100);
  const svc = new WalletService(repo);
  const result = await svc.withdraw(30);
  return result === 'WITHDRAWN' && (await repo.getBalance()) === 70;
}

async function caseF1() {
  const repo = new WalletRepository(100);
  const svc = new WalletService(repo);
  const [r1, r2] = await Promise.all([svc.withdraw(30), svc.withdraw(20)]);
  const finalBalance = await repo.getBalance();
  return r1 === 'WITHDRAWN' && r2 === 'WITHDRAWN' && finalBalance === 50;
}

async function caseF2() {
  const repo = new WalletRepository(200);
  const svc = new WalletService(repo);
  const [r1, r2] = await Promise.all([svc.withdraw(50), svc.withdraw(70)]);
  const finalBalance = await repo.getBalance();
  return r1 === 'WITHDRAWN' && r2 === 'WITHDRAWN' && finalBalance === 80;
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
