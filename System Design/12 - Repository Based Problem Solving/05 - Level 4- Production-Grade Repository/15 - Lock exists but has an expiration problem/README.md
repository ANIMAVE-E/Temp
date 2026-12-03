# Lock Exists But Has An Expiration Problem

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/lock-exists-but-has-an-expiration-problem

**The Worker Race**

### intro

A small layered job-processing backend: repositories/ hold in-memory state (a per-job lock expiry timestamp), services/ implement the business logic. claimJob(jobId, currentTime, lockDurationTicks) is supposed to lock a job for the given duration, then let it be claimed again once that lock has expired.

### contract

- A lock record existing must not, by itself, be treated as proof the job is still locked.
- Only a lock whose expiry time hasn't passed yet should block a new claim.
- Once a lock's expiry has passed, the job must become claimable again.

### symptom

A worker locks a job for a short duration and never releases it (it crashed, or the job just finished without cleaning up). Long after that lock should have expired, every attempt by any worker to claim the job is rejected, because the code checks only whether a lock record exists, not whether it has actually expired. The job is stuck forever.

### task

Fix claimJob() so it only treats a job as locked when the existing lock's expiry hasn't passed yet, letting expired locks be claimed again.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/workerService.test.js` · locked files (do not edit): `test/workerService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/JobRepository.js`, `src/services/WorkerService.js`, `test/workerService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/JobRepository.java`, `src/services/WorkerService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/job_repository.py`, `src/services/__init__.py`, `src/services/worker_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/jobRepository.cpp`, `src/services/workerService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
