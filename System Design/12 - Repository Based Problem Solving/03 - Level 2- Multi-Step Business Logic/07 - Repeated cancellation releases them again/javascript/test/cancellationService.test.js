const { ResourceRepository } = require('./repositories/ResourceRepository');
const { ReservationRepository } = require('./repositories/ReservationRepository');
const { CancellationService } = require('./services/CancellationService');

function caseP1() {
  // Single cancellation of an active reservation must succeed normally.
  const resourceRepo = new ResourceRepository();
  const reservationRepo = new ReservationRepository();
  resourceRepo.reserve('seat1');
  reservationRepo.createReservation('res1', ['seat1']);
  const svc = new CancellationService(reservationRepo, resourceRepo);
  const result = svc.cancelReservation('res1');
  return result === 'CANCELLED' && resourceRepo.isAvailable('seat1') === true;
}

function caseF1() {
  // A duplicate cancellation event arrives after someone else already
  // re-booked the freed seat. The duplicate must be a no-op.
  const resourceRepo = new ResourceRepository();
  const reservationRepo = new ReservationRepository();
  resourceRepo.reserve('seat1');
  reservationRepo.createReservation('res1', ['seat1']);
  const svc = new CancellationService(reservationRepo, resourceRepo);
  svc.cancelReservation('res1');
  resourceRepo.reserve('seat1');
  const secondResult = svc.cancelReservation('res1');
  return secondResult === 'ALREADY_CANCELLED' && resourceRepo.isAvailable('seat1') === false;
}

function caseF2() {
  // Same scenario with a multi-resource reservation.
  const resourceRepo = new ResourceRepository();
  const reservationRepo = new ReservationRepository();
  resourceRepo.reserve('seat2');
  resourceRepo.reserve('seat3');
  reservationRepo.createReservation('res2', ['seat2', 'seat3']);
  const svc = new CancellationService(reservationRepo, resourceRepo);
  svc.cancelReservation('res2');
  resourceRepo.reserve('seat2');
  const secondResult = svc.cancelReservation('res2');
  return secondResult === 'ALREADY_CANCELLED' && resourceRepo.isAvailable('seat2') === false;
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
