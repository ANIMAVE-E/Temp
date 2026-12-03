const { TicketRepository } = require('./repositories/TicketRepository');
const { ReservationService } = require('./services/ReservationService');

function runCase(id, preReserved, requestTickets, expectedResult, expectedAvailability) {
  const repo = new TicketRepository();
  for (const t of preReserved) repo.reserve(t);
  const svc = new ReservationService(repo);
  const result = svc.reserveTickets(requestTickets);
  if (result !== expectedResult) return false;
  for (const ticketId of Object.keys(expectedAvailability)) {
    if (repo.isAvailable(ticketId) !== expectedAvailability[ticketId]) return false;
  }
  return true;
}

const cases = [
  { id: 'P1', preReserved: [], requestTickets: ['t1', 't2', 't3'], expectedResult: 'RESERVED', expectedAvailability: { t1: false, t2: false, t3: false } },
  { id: 'F1', preReserved: ['t3'], requestTickets: ['t1', 't2', 't3'], expectedResult: 'FAILED', expectedAvailability: { t1: true, t2: true, t3: false } },
  { id: 'F2', preReserved: ['t4'], requestTickets: ['t1', 't2', 't3', 't4'], expectedResult: 'FAILED', expectedAvailability: { t1: true, t2: true, t3: true, t4: false } },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.preReserved, c.requestTickets, c.expectedResult, c.expectedAvailability);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
