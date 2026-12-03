const { WalletRepository } = require('./repositories/WalletRepository');
const { WalletService } = require('./services/WalletService');

function runCase(id, startingBalance, amount, expectedResult, expectedBalance) {
  const repo = new WalletRepository(startingBalance);
  const svc = new WalletService(repo);
  const result = svc.withdraw(amount);
  return result === expectedResult && repo.getBalance() === expectedBalance;
}

const cases = [
  { id: 'P1', startingBalance: 100, amount: 30, expectedResult: 'WITHDRAWN', expectedBalance: 70 },
  { id: 'F1', startingBalance: 100, amount: 100, expectedResult: 'WITHDRAWN', expectedBalance: 0 },
  { id: 'F2', startingBalance: 50, amount: 50, expectedResult: 'WITHDRAWN', expectedBalance: 0 },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.startingBalance, c.amount, c.expectedResult, c.expectedBalance);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
