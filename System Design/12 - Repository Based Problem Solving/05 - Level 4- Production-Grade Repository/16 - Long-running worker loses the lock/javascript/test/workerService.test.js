const { JobRepository } = require('./repositories/JobRepository');
const { WorkerService } = require('./services/WorkerService');

function caseP1() {
  const repo = new JobRepository();
  const svc = new WorkerService(repo);
  svc.claimJob('job1', 0, 5);
  const extended = svc.extendLock('job1', 3, 10);
  return extended === true;
}

function caseF1() {
  const repo = new JobRepository();
  const svc = new WorkerService(repo);
  svc.claimJob('job1', 0, 5);
  svc.extendLock('job1', 3, 10);
  const claimed = svc.claimJob('job1', 6, 5);
  return claimed === false;
}

function caseF2() {
  const repo = new JobRepository();
  const svc = new WorkerService(repo);
  svc.claimJob('job2', 0, 3);
  svc.extendLock('job2', 2, 20);
  const claimed = svc.claimJob('job2', 10, 3);
  return claimed === false;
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
