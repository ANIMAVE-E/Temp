const { ItemRepository } = require('./repositories/ItemRepository');
const { ItemService } = require('./services/ItemService');
const { createItem } = require('./models/Item');

// requests: [{id, delayMs}]. Simulates concurrent write requests that land
// in storage in order of completion (shortest delay first), not in the
// order they were originally submitted.
function runCase(id, requests, expectedIds) {
  const repo = new ItemRepository();
  const byCompletion = [...requests].sort((a, b) => a.delayMs - b.delayMs);
  for (const r of byCompletion) repo.save(createItem(r.id, `name-${r.id}`));
  const svc = new ItemService(repo);
  const result = svc.listItemsSortedById().map((i) => i.id);
  return JSON.stringify(result) === JSON.stringify(expectedIds);
}

const cases = [
  { id: 'P1', requests: [{ id: 'a', delayMs: 10 }, { id: 'b', delayMs: 20 }, { id: 'c', delayMs: 30 }], expectedIds: ['a', 'b', 'c'] },
  { id: 'F1', requests: [{ id: 'c', delayMs: 5 }, { id: 'a', delayMs: 15 }, { id: 'b', delayMs: 25 }], expectedIds: ['a', 'b', 'c'] },
  { id: 'F2', requests: [{ id: 'z', delayMs: 5 }, { id: 'x', delayMs: 10 }, { id: 'y', delayMs: 15 }, { id: 'a', delayMs: 20 }], expectedIds: ['a', 'x', 'y', 'z'] },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.requests, c.expectedIds);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
