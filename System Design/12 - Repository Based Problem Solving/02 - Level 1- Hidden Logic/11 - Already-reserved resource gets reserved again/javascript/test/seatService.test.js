const { SeatRepository } = require('./repositories/SeatRepository');
const { SeatService } = require('./services/SeatService');
const { createSeat } = require('./models/Seat');

function runCase(id, seats, seatId, userId, expected) {
  const repo = new SeatRepository();
  for (const s of seats) repo.save(createSeat(s.id, s.status, s.reservedBy));
  const svc = new SeatService(repo);
  const result = svc.reserveSeat(seatId, userId);
  return result === expected;
}

const cases = [
  { id: 'P1', seats: [{id:'s1', status:'AVAILABLE'}], seatId:'s1', userId:'u1', expected: 'RESERVED' },
  { id: 'F1', seats: [{id:'s1', status:'RESERVED', reservedBy:'u1'}], seatId:'s1', userId:'u2', expected: 'INVALID_STATE' },
  { id: 'F2', seats: [], seatId:'s1', userId:'u1', expected: 'NOT_FOUND' },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.seats, c.seatId, c.userId, c.expected);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
