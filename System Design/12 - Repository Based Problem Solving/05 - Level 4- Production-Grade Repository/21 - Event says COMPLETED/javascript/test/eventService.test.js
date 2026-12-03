const { EventRepository } = require('./repositories/EventRepository');
const { EventService } = require('./services/EventService');

function caseP1() {
  const repo = new EventRepository();
  const svc = new EventService(repo);
  const result = svc.notifyOrderCompletion('order1', 'CONFIRMED');
  return result === 'COMPLETED' && repo.getLastEvent('order1') === 'COMPLETED';
}

function caseF1() {
  const repo = new EventRepository();
  const svc = new EventService(repo);
  const result = svc.notifyOrderCompletion('order2', 'CANCELLED');
  return result === 'CANCELLED' && repo.getLastEvent('order2') === 'CANCELLED';
}

function caseF2() {
  const repo = new EventRepository();
  const svc = new EventService(repo);
  const result = svc.notifyOrderCompletion('order3', 'CANCELLED');
  return result === 'CANCELLED' && repo.getLastEvent('order3') === 'CANCELLED';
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
