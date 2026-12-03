const { DocumentRepository } = require('./repositories/DocumentRepository');
const { DocumentService } = require('./services/DocumentService');
const { createDocument } = require('./models/Document');

function runCase(id, docs, docId, requestingUserId, newContent, expected) {
  const repo = new DocumentRepository();
  for (const d of docs) repo.save(createDocument(d.id, d.ownerId, d.content));
  const svc = new DocumentService(repo);
  const result = svc.updateDocument(docId, requestingUserId, newContent);
  return result === expected;
}

const cases = [
  { id: 'P1', docs: [{id:'d1', ownerId:'u1', content:'old'}], docId:'d1', requestingUserId:'u1', newContent:'new', expected: 'UPDATED' },
  { id: 'F1', docs: [{id:'d1', ownerId:'u1', content:'old'}], docId:'d1', requestingUserId:'u2', newContent:'hacked', expected: 'FORBIDDEN' },
  { id: 'F2', docs: [], docId:'d1', requestingUserId:'u1', newContent:'new', expected: 'NOT_FOUND' },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.docs, c.docId, c.requestingUserId, c.newContent, c.expected);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
