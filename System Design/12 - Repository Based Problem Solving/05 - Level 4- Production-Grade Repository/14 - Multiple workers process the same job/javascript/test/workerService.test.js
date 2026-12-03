const { JobRepository } = require('./repositories/JobRepository');
const { WorkerService } = require('./services/WorkerService');

function caseP1() {
  const repo = new JobRepository();
  const svc = new WorkerService(repo);
  const token = svc.startClaim('job1');
  const claimed = svc.commitClaim(token);
  return claimed === true;
}

function caseF1() {
  const repo = new JobRepository();
  const svc = new WorkerService(repo);
  const tokenA = svc.startClaim('job1');
  const tokenB = svc.startClaim('job1');
  const claimedA = svc.commitClaim(tokenA);
  const claimedB = svc.commitClaim(tokenB);
  const claimCount = (claimedA ? 1 : 0) + (claimedB ? 1 : 0);
  return claimCount === 1;
}

function caseF2() {
  const repo = new JobRepository();
  const svc = new WorkerService(repo);
  const tokenA = svc.startClaim('job2');
  const tokenB = svc.startClaim('job2');
  const tokenC = svc.startClaim('job2');
  const claimedA = svc.commitClaim(tokenA);
  const claimedB = svc.commitClaim(tokenB);
  const claimedC = svc.commitClaim(tokenC);
  const claimCount = [claimedA, claimedB, claimedC].filter(Boolean).length;
  return claimCount === 1;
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
