# Long-Running Worker Loses The Lock

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/long-running-worker-loses-the-lock

**The Worker Race**

### intro

A small layered job-processing backend: repositories/ hold in-memory state (a per-job lock expiry timestamp), services/ implement the business logic. A worker still processing a long-running job calls extendLock(jobId, currentTime, additionalTicks) to push its lock further into the future before the original, shorter expiry passes.

### contract

- extendLock() must actually persist the renewed expiry to the repository, not just compute it.
- A lock that was correctly extended must still block other workers' claims even after the original expiry would have passed.
- claimJob() must always see the most recently renewed expiry, never a stale one.

### symptom

A worker locks a job for a short duration, then calls extendLock() partway through processing to renew it well before the original expiry passes. The call reports success. But the original, shorter expiry is still what's on record, because the renewal was never actually saved. Once that original expiry passes, another worker sees the job as free and starts processing it too, even though the first worker is still legitimately working on it.

### task

Fix extendLock() so the renewed expiry is actually saved back to the repository, instead of being computed and discarded.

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
