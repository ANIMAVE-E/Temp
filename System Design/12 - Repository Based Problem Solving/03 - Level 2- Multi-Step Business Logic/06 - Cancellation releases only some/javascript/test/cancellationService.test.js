const { ResourceRepository } = require('./repositories/ResourceRepository');
const { ReservationRepository } = require('./repositories/ReservationRepository');
const { CancellationService } = require('./services/CancellationService');
const { createResource } = require('./models/Resource');

function runCase(id, reservationId, resourceDefs, expectedResult, expectedAvailability) {
  const resourceRepo = new ResourceRepository();
  const reservationRepo = new ReservationRepository();
  const resources = resourceDefs.map(([rid, type]) => createResource(rid, type));
  for (const r of resources) resourceRepo.reserve(r.id);
  reservationRepo.createReservation(reservationId, resources);
  const svc = new CancellationService(reservationRepo, resourceRepo);
  const result = svc.cancelReservation(reservationId);
  if (result !== expectedResult) return false;
  for (const resourceId of Object.keys(expectedAvailability)) {
    if (resourceRepo.isAvailable(resourceId) !== expectedAvailability[resourceId]) return false;
  }
  return true;
}

const cases = [
  { id: 'P1', reservationId: 'res1', resourceDefs: [['room1', 'room']], expectedResult: 'CANCELLED', expectedAvailability: { room1: true } },
  { id: 'F1', reservationId: 'res2', resourceDefs: [['room2', 'room'], ['parking2', 'addon'], ['breakfast2', 'addon']], expectedResult: 'CANCELLED', expectedAvailability: { room2: true, parking2: true, breakfast2: true } },
  { id: 'F2', reservationId: 'res3', resourceDefs: [['room3', 'room'], ['parking3', 'addon']], expectedResult: 'CANCELLED', expectedAvailability: { room3: true, parking3: true } },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.reservationId, c.resourceDefs, c.expectedResult, c.expectedAvailability);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
