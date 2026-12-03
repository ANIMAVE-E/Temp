const { JobRepository } = require('./repositories/JobRepository');
const { JobService } = require('./services/JobService');

function caseP1() {
  const repo = new JobRepository();
  repo.createJob('job1', 'PENDING');
  const svc = new JobService(repo);
  const result = svc.processJob('job1', 10);
  return result === 'PROCESSED' && repo.getTotalCredited() === 10;
}

function caseF1() {
  const repo = new JobRepository();
  repo.createJob('job1', 'PENDING');
  const svc = new JobService(repo);
  svc.processJob('job1', 10);
  // Simulate a crash: the credit landed, but the status update to
  // COMPLETED was lost, so the job looks PENDING again.
  repo.setStatus('job1', 'PENDING');
  const retryResult = svc.processJob('job1', 10);
  return retryResult === 'ALREADY_PROCESSED' && repo.getTotalCredited() === 10;
}

function caseF2() {
  const repo = new JobRepository();
  repo.createJob('job2', 'PENDING');
  const svc = new JobService(repo);
  svc.processJob('job2', 25);
  repo.setStatus('job2', 'PENDING');
  const retryResult = svc.processJob('job2', 25);
  return retryResult === 'ALREADY_PROCESSED' && repo.getTotalCredited() === 25;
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
