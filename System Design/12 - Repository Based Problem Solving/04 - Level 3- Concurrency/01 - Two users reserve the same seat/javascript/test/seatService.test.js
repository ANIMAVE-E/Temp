const { SeatRepository } = require('./repositories/SeatRepository');
const { SeatService } = require('./services/SeatService');

async function caseP1() {
  const repo = new SeatRepository();
  const svc = new SeatService(repo);
  const [r1, r2] = await Promise.all([svc.reserveSeat('s0a'), svc.reserveSeat('s0b')]);
  return r1 === 'RESERVED' && r2 === 'RESERVED';
}

async function caseF1() {
  const repo = new SeatRepository();
  const svc = new SeatService(repo);
  const [r1, r2] = await Promise.all([svc.reserveSeat('s1'), svc.reserveSeat('s1')]);
  const results = [r1, r2].sort();
  return JSON.stringify(results) === JSON.stringify(['RESERVED', 'UNAVAILABLE']);
}

async function caseF2() {
  const repo = new SeatRepository();
  const svc = new SeatService(repo);
  const [r1, r2] = await Promise.all([svc.reserveSeat('s2'), svc.reserveSeat('s2')]);
  const results = [r1, r2].sort();
  return JSON.stringify(results) === JSON.stringify(['RESERVED', 'UNAVAILABLE']);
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
