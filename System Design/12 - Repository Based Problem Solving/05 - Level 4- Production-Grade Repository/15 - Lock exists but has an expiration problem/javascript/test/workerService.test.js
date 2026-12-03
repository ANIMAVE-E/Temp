const { JobRepository } = require('./repositories/JobRepository');
const { WorkerService } = require('./services/WorkerService');

function caseP1() {
  const repo = new JobRepository();
  const svc = new WorkerService(repo);
  const claimed = svc.claimJob('job1', 0, 10);
  return claimed === true;
}

function caseF1() {
  const repo = new JobRepository();
  const svc = new WorkerService(repo);
  svc.claimJob('job1', 0, 5);
  const claimed = svc.claimJob('job1', 10, 5);
  return claimed === true;
}

function caseF2() {
  const repo = new JobRepository();
  const svc = new WorkerService(repo);
  svc.claimJob('job2', 0, 3);
  const claimed = svc.claimJob('job2', 100, 3);
  return claimed === true;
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
