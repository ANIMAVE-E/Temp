const { SlotRepository } = require('./repositories/SlotRepository');
const { BookingRepository } = require('./repositories/BookingRepository');
const { BookingService } = require('./services/BookingService');

async function attempt(svc, slotId, userId) {
  try {
    return await svc.bookSlot(slotId, userId);
  } catch (e) {
    return null;
  }
}

async function runCase(id, slotIds, requests, expectedSuccesses) {
  const slotRepo = new SlotRepository();
  for (const s of slotIds) slotRepo.addSlot(s);
  const svc = new BookingService(slotRepo, new BookingRepository());
  const results = await Promise.all(requests.map(r => attempt(svc, r.slotId, r.userId)));
  const successes = results.filter(r => r !== null).length;
  return successes === expectedSuccesses;
}

(async () => {
  const cases = [
    { id: 'P1', slots: ['S0'], requests: [{ slotId: 'S0', userId: 'u1' }], expectedSuccesses: 1 },
    { id: 'F1', slots: ['S1'], requests: [{ slotId: 'S1', userId: 'u1' }, { slotId: 'S1', userId: 'u2' }, { slotId: 'S1', userId: 'u3' }], expectedSuccesses: 1 },
    { id: 'F2', slots: ['S2', 'S3'], requests: [{ slotId: 'S2', userId: 'u1' }, { slotId: 'S2', userId: 'u2' }, { slotId: 'S3', userId: 'u3' }, { slotId: 'S3', userId: 'u4' }], expectedSuccesses: 2 },
  ];
  let passed = 0;
  for (const c of cases) {
    const ok = await runCase(c.id, c.slots, c.requests, c.expectedSuccesses);
    if (ok) passed++;
    console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
  }
  console.log(`RESULT ${passed}/${cases.length}`);
})();
