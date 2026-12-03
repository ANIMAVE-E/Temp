const { SeatRepository } = require('./repositories/SeatRepository');
const { WalletRepository } = require('./repositories/WalletRepository');
const { SeatService } = require('./services/SeatService');
const { CheckoutService } = require('./services/CheckoutService');

function runCase(id, balance, cost, seatIds, expectedResult, expectedAvailability) {
  const seatRepo = new SeatRepository();
  const wallet = new WalletRepository(balance);
  const seatService = new SeatService(seatRepo);
  const checkout = new CheckoutService(seatService, wallet);
  const result = checkout.checkout(seatIds, cost);
  if (result !== expectedResult) return false;
  for (const seatId of Object.keys(expectedAvailability)) {
    if (seatRepo.isAvailable(seatId) !== expectedAvailability[seatId]) return false;
  }
  return true;
}

const cases = [
  { id: 'P1', balance: 100, cost: 100, seatIds: ['s1', 's2'], expectedResult: 'SUCCESS', expectedAvailability: { s1: false, s2: false } },
  { id: 'F1', balance: 50, cost: 100, seatIds: ['s1', 's2'], expectedResult: 'PAYMENT_FAILED', expectedAvailability: { s1: true, s2: true } },
  { id: 'F2', balance: 30, cost: 100, seatIds: ['s3', 's4'], expectedResult: 'PAYMENT_FAILED', expectedAvailability: { s3: true, s4: true } },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.balance, c.cost, c.seatIds, c.expectedResult, c.expectedAvailability);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
