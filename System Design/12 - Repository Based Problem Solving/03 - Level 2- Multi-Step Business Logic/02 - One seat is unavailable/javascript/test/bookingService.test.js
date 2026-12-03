const { RoomRepository } = require('./repositories/RoomRepository');
const { BookingService } = require('./services/BookingService');

function runCase(id, preReserved, requestRooms, expectedResult, expectedAvailability) {
  const repo = new RoomRepository();
  for (const r of preReserved) repo.reserve(r);
  const svc = new BookingService(repo);
  const result = svc.bookRooms(requestRooms);
  if (result !== expectedResult) return false;
  for (const roomId of Object.keys(expectedAvailability)) {
    if (repo.isAvailable(roomId) !== expectedAvailability[roomId]) return false;
  }
  return true;
}

const cases = [
  { id: 'P1', preReserved: [], requestRooms: ['r1', 'r2', 'r3'], expectedResult: 'RESERVED', expectedAvailability: { r1: false, r2: false, r3: false } },
  { id: 'F1', preReserved: ['r3'], requestRooms: ['r1', 'r2', 'r3'], expectedResult: 'FAILED', expectedAvailability: { r1: true, r2: true, r3: false } },
  { id: 'F2', preReserved: ['r4'], requestRooms: ['r1', 'r2', 'r3', 'r4'], expectedResult: 'FAILED', expectedAvailability: { r1: true, r2: true, r3: true, r4: false } },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.preReserved, c.requestRooms, c.expectedResult, c.expectedAvailability);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
