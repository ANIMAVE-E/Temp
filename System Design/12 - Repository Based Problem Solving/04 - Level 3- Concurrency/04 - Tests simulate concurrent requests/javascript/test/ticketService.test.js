const { TicketRepository } = require('./repositories/TicketRepository');
const { TicketService } = require('./services/TicketService');

async function caseP1() {
  const repo = new TicketRepository(5);
  const svc = new TicketService(repo);
  const results = await Promise.all([svc.buyTicket(), svc.buyTicket(), svc.buyTicket()]);
  const finalCount = await repo.getAvailableTicketCount();
  return results.every((r) => r === 'RESERVED') && finalCount === 2;
}

async function caseF1() {
  const repo = new TicketRepository(2);
  const svc = new TicketService(repo);
  const results = await Promise.all([svc.buyTicket(), svc.buyTicket(), svc.buyTicket()]);
  const finalCount = await repo.getAvailableTicketCount();
  const reservedCount = results.filter((r) => r === 'RESERVED').length;
  const soldOutCount = results.filter((r) => r === 'SOLD_OUT').length;
  return reservedCount === 2 && soldOutCount === 1 && finalCount === 0;
}

async function caseF2() {
  const repo = new TicketRepository(2);
  const svc = new TicketService(repo);
  const results = await Promise.all([svc.buyTicket(), svc.buyTicket(), svc.buyTicket()]);
  const finalCount = await repo.getAvailableTicketCount();
  const reservedCount = results.filter((r) => r === 'RESERVED').length;
  const soldOutCount = results.filter((r) => r === 'SOLD_OUT').length;
  return reservedCount === 2 && soldOutCount === 1 && finalCount === 0;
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
