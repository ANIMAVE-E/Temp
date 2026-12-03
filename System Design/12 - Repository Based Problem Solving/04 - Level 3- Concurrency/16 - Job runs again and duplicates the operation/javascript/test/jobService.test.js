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
  // The job is retried twice more after two separate simulated crashes,
  // each one losing the status update but not the credit.
  repo.setStatus('job1', 'PENDING');
  const retry1 = svc.processJob('job1', 10);
  repo.setStatus('job1', 'PENDING');
  const retry2 = svc.processJob('job1', 10);
  return retry1 === 'ALREADY_PROCESSED' && retry2 === 'ALREADY_PROCESSED' && repo.getTotalCredited() === 10;
}

function caseF2() {
  const repo = new JobRepository();
  repo.createJob('job2', 'PENDING');
  const svc = new JobService(repo);
  svc.processJob('job2', 40);
  repo.setStatus('job2', 'PENDING');
  const retry1 = svc.processJob('job2', 40);
  repo.setStatus('job2', 'PENDING');
  const retry2 = svc.processJob('job2', 40);
  return retry1 === 'ALREADY_PROCESSED' && retry2 === 'ALREADY_PROCESSED' && repo.getTotalCredited() === 40;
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
