const { SentKeyStore } = require('./repositories/SentKeyStore');
const { NotificationService } = require('./services/NotificationService');

function runCase(id, calls, expectedCount) {
  const svc = new NotificationService(new SentKeyStore());
  for (const c of calls) svc.sendNotification(c.userId, c.message, c.key);
  return svc.sentCount === expectedCount;
}

const cases = [
  { id: 'P1', calls: [{userId:'u1', message:'hi', key:'k1'}], expectedCount: 1 },
  { id: 'F1', calls: [{userId:'u1', message:'hi', key:'k1'}, {userId:'u1', message:'hi', key:'k1'}], expectedCount: 1 },
  { id: 'F2', calls: [{userId:'u2', message:'hey', key:'k2'}, {userId:'u2', message:'hey', key:'k2'}, {userId:'u3', message:'yo', key:'k3'}], expectedCount: 2 },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.id, c.calls, c.expectedCount);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
