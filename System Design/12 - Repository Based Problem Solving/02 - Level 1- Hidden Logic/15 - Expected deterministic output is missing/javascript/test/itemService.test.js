const { ItemRepository } = require('./repositories/ItemRepository');
const { ItemService } = require('./services/ItemService');
const { createItem } = require('./models/Item');

function runCase(id, insertOrder, expectedId) {
  const repo = new ItemRepository();
  for (const itemId of insertOrder) repo.save(createItem(itemId, `name-${itemId}`));
  const svc = new ItemService(repo);
  const result = svc.getItemWithLowestId();
  return result && result.id === expectedId;
}

const cases = [
  { id: 'P1', insertOrder: ['a', 'b', 'c'], expectedId: 'a' },
  { id: 'F1', insertOrder: ['c', 'a', 'b'], expectedId: 'a' },
  { id: 'F2', insertOrder: ['z', 'x', 'y', 'a'], expectedId: 'a' },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.insertOrder, c.expectedId);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
