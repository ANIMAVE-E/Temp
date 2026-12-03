const { JobRepository } = require('./repositories/JobRepository');
const { WorkerService } = require('./services/WorkerService');

function caseP1() {
  const repo = new JobRepository();
  const svc = new WorkerService(repo);
  const claimedA = svc.claimJob('job1', 'workerA', 0, 100);
  const released = svc.releaseLock('job1', 'workerA');
  const claimedB = svc.claimJob('job1', 'workerB', 1, 100);
  return claimedA === true && released === true && claimedB === true;
}

function caseF1() {
  const repo = new JobRepository();
  const svc = new WorkerService(repo);
  svc.claimJob('job1', 'workerA', 0, 100);
  svc.claimJob('job1', 'workerB', 1, 100);
  svc.releaseLock('job1', 'workerB');
  const claimedC = svc.claimJob('job1', 'workerC', 2, 100);
  return claimedC === false;
}

function caseF2() {
  const repo = new JobRepository();
  const svc = new WorkerService(repo);
  svc.claimJob('job2', 'workerX', 0, 50);
  svc.claimJob('job2', 'workerY', 1, 50);
  svc.releaseLock('job2', 'workerY');
  const claimedZ = svc.claimJob('job2', 'workerZ', 2, 50);
  return claimedZ === false;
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
