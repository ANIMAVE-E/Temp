# Another Worker Starts Processing The Same Job

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/another-worker-starts-processing-the-same-job

**The Worker Race**

### intro

A small layered job-processing backend: repositories/ hold in-memory state (a per-job lock with an owner and an expiry), services/ implement the business logic. releaseLock(jobId, workerId) is supposed to free a job's lock so another worker can claim it, but only when the caller is the worker who currently holds it.

### contract

- releaseLock() must only clear a lock when the caller is the worker who currently holds it.
- A worker whose claim attempt failed (because someone else already had the job) must not be able to release that lock.
- A job's active, unexpired lock must not be removable by anyone other than its current owner.

### symptom

Worker A successfully claims a job. Worker B's claim attempt on the same job is correctly rejected, since A already holds it. But B still calls releaseLock() afterward as part of its own cleanup, not realizing it never actually held the lock. That call clears A's active lock anyway, and a third worker, C, immediately claims the job and starts processing it while A is still legitimately working on it.

### task

Fix releaseLock() so it only clears a job's lock when the calling worker is the one who currently owns it.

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
