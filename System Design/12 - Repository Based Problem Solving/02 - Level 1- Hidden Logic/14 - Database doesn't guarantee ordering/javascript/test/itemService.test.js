const { ItemRepository } = require('./repositories/ItemRepository');
const { ItemService } = require('./services/ItemService');
const { createItem } = require('./models/Item');

function runCase(id, insertOrder, pageNumber, pageSize, expectedIds) {
  const repo = new ItemRepository();
  for (const itemId of insertOrder) repo.save(createItem(itemId, `name-${itemId}`));
  const svc = new ItemService(repo);
  const result = svc.getPage(pageNumber, pageSize).map((i) => i.id);
  return JSON.stringify(result) === JSON.stringify(expectedIds);
}

const cases = [
  { id: 'P1', insertOrder: ['a', 'b', 'c', 'd'], pageNumber: 1, pageSize: 2, expectedIds: ['a', 'b'] },
  { id: 'F1', insertOrder: ['c', 'a', 'd', 'b'], pageNumber: 1, pageSize: 2, expectedIds: ['a', 'b'] },
  { id: 'F2', insertOrder: ['z', 'x', 'a', 'y'], pageNumber: 2, pageSize: 2, expectedIds: ['y', 'z'] },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.insertOrder, c.pageNumber, c.pageSize, c.expectedIds);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
