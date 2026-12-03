const { WalletRepository } = require('./repositories/WalletRepository');
const { WalletService } = require('./services/WalletService');

async function caseP1() {
  const repo = new WalletRepository(100);
  const svc = new WalletService(repo);
  const result = await svc.deposit(50);
  return result === 'DEPOSITED' && (await repo.getBalance()) === 150;
}

async function caseF1() {
  const repo = new WalletRepository(100);
  const svc = new WalletService(repo);
  const [rDep, rWd] = await Promise.all([svc.deposit(50), svc.withdraw(30)]);
  const finalBalance = await repo.getBalance();
  return rDep === 'DEPOSITED' && rWd === 'WITHDRAWN' && finalBalance === 120;
}

async function caseF2() {
  const repo = new WalletRepository(200);
  const svc = new WalletService(repo);
  const [rDep, rWd] = await Promise.all([svc.deposit(80), svc.withdraw(60)]);
  const finalBalance = await repo.getBalance();
  return rDep === 'DEPOSITED' && rWd === 'WITHDRAWN' && finalBalance === 220;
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
