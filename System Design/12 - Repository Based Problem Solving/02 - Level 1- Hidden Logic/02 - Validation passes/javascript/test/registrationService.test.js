const { UserRepository } = require('./repositories/UserRepository');
const { RegistrationService } = require('./services/RegistrationService');

function attempt(svc, email, name) {
  try {
    return svc.register(email, name);
  } catch (e) {
    return null;
  }
}

function runCase(attempts, expectedUserCount) {
  const repo = new UserRepository();
  const svc = new RegistrationService(repo);
  for (const [email, name] of attempts) attempt(svc, email, name);
  return repo.users.length === expectedUserCount;
}

const cases = [
  { id: 'P1', attempts: [['a@x.com', 'A'], ['b@x.com', 'B']], expected: 2 },
  { id: 'F1', attempts: [['a@x.com', 'A'], ['a@x.com', 'A2']], expected: 1 },
  { id: 'F2', attempts: [['a@x.com', 'A'], ['b@x.com', 'B'], ['a@x.com', 'A2'], ['a@x.com', 'A3']], expected: 2 },
];
let passed = 0;
for (const c of cases) {
  const ok = runCase(c.attempts, c.expected);
  if (ok) passed++;
  console.log(`${ok ? 'PASS' : 'FAIL'} ${c.id}`);
}
console.log(`RESULT ${passed}/${cases.length}`);
