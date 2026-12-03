const { SeatRepository } = require('./repositories/SeatRepository');
const { ReservationService } = require('./services/ReservationService');

function runCase(id, preReserved, requestSeats, expectedResult, expectedAvailability) {
  const repo = new SeatRepository();
  for (const s of preReserved) repo.reserve(s);
  const svc = new ReservationService(repo);
  const result = svc.reserveSeats(requestSeats);
  if (result !== expectedResult) return false;
  for (const seatId of Object.keys(expectedAvailability)) {
    if (repo.isAvailable(seatId) !== expectedAvailability[seatId]) return false;
  }
  return true;
}

const cases = [
  { id: 'P1', preReserved: [], requestSeats: ['s1', 's2', 's3'], expectedResult: 'RESERVED', expectedAvailability: { s1: false, s2: false, s3: false } },
  { id: 'F1', preReserved: ['s2'], requestSeats: ['s1', 's2', 's3'], expectedResult: 'FAILED', expectedAvailability: { s1: true, s2: false, s3: true } },
  { id: 'F2', preReserved: ['s2', 's4'], requestSeats: ['s1', 's2', 's3', 's4'], expectedResult: 'FAILED', expectedAvailability: { s1: true, s2: false, s3: true, s4: false } },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.preReserved, c.requestSeats, c.expectedResult, c.expectedAvailability);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
