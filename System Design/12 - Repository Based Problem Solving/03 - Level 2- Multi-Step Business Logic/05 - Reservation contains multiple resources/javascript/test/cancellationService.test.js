const { ResourceRepository } = require('./repositories/ResourceRepository');
const { ReservationRepository } = require('./repositories/ReservationRepository');
const { CancellationService } = require('./services/CancellationService');

function runCase(id, reservationId, resourceIds, expectedResult, expectedAvailability) {
  const resourceRepo = new ResourceRepository();
  const reservationRepo = new ReservationRepository();
  for (const r of resourceIds) resourceRepo.reserve(r);
  reservationRepo.createReservation(reservationId, resourceIds);
  const svc = new CancellationService(reservationRepo, resourceRepo);
  const result = svc.cancelReservation(reservationId);
  if (result !== expectedResult) return false;
  for (const resourceId of Object.keys(expectedAvailability)) {
    if (resourceRepo.isAvailable(resourceId) !== expectedAvailability[resourceId]) return false;
  }
  return true;
}

const cases = [
  { id: 'P1', reservationId: 'res1', resourceIds: ['room1'], expectedResult: 'CANCELLED', expectedAvailability: { room1: true } },
  { id: 'F1', reservationId: 'res2', resourceIds: ['room2', 'parking2', 'breakfast2'], expectedResult: 'CANCELLED', expectedAvailability: { room2: true, parking2: true, breakfast2: true } },
  { id: 'F2', reservationId: 'res3', resourceIds: ['room3', 'parking3'], expectedResult: 'CANCELLED', expectedAvailability: { room3: true, parking3: true } },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.reservationId, c.resourceIds, c.expectedResult, c.expectedAvailability);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
