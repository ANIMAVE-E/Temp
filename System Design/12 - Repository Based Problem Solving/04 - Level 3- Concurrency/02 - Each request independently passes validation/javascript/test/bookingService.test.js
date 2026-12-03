const { EventRepository } = require('./repositories/EventRepository');
const { BookingService } = require('./services/BookingService');

async function caseP1() {
  const repo = new EventRepository(2);
  const svc = new BookingService(repo);
  const [r1, r2] = await Promise.all([svc.bookSeat(), svc.bookSeat()]);
  return r1 === 'RESERVED' && r2 === 'RESERVED' && (await repo.getAvailableSeatCount()) === 0;
}

async function caseF1() {
  const repo = new EventRepository(1);
  const svc = new BookingService(repo);
  const [r1, r2] = await Promise.all([svc.bookSeat(), svc.bookSeat()]);
  const results = [r1, r2].sort();
  const finalCount = await repo.getAvailableSeatCount();
  return JSON.stringify(results) === JSON.stringify(['RESERVED', 'SOLD_OUT']) && finalCount === 0;
}

async function caseF2() {
  const repo = new EventRepository(1);
  const svc = new BookingService(repo);
  const [r1, r2] = await Promise.all([svc.bookSeat(), svc.bookSeat()]);
  const results = [r1, r2].sort();
  const finalCount = await repo.getAvailableSeatCount();
  return JSON.stringify(results) === JSON.stringify(['RESERVED', 'SOLD_OUT']) && finalCount === 0;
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
