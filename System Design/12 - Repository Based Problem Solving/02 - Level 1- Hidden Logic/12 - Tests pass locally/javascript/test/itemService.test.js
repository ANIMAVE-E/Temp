const { ItemRepository } = require('./repositories/ItemRepository');
const { ItemService } = require('./services/ItemService');
const { createItem } = require('./models/Item');

function runCase(id, insertOrder, expectedIds) {
  const repo = new ItemRepository();
  for (const itemId of insertOrder) repo.save(createItem(itemId, `name-${itemId}`));
  const svc = new ItemService(repo);
  const result = svc.listItemsSortedById().map((i) => i.id);
  return JSON.stringify(result) === JSON.stringify(expectedIds);
}

const cases = [
  { id: 'P1', insertOrder: ['a', 'b', 'c'], expectedIds: ['a', 'b', 'c'] },
  { id: 'F1', insertOrder: ['c', 'a', 'b'], expectedIds: ['a', 'b', 'c'] },
  { id: 'F2', insertOrder: ['z', 'x', 'y', 'a'], expectedIds: ['a', 'x', 'y', 'z'] },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.insertOrder, c.expectedIds);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
