# Multiple Workers Process The Same Job

*Level 4: Production-Grade Repository* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/multiple-workers-process-the-same-job

**The Worker Race**

### intro

A small layered job-processing backend: repositories/ hold in-memory state (per-job locks), services/ implement the business logic. A worker's claim attempt is split into two steps: startClaim() checks whether the job is already locked, and commitClaim() finishes by locking it, representing the gap between a worker's check and its claim actually landing.

### contract

- Exactly one worker must ever successfully claim a given job.
- commitClaim() must reflect the lock state at the moment it actually claims the job, not at the moment the worker first checked.
- If multiple workers check the lock before any of them commits, only one of those commits may succeed.

### symptom

Two workers both check a job and find it unlocked. Both then commit their claim, and both believe they successfully got the job, because commitClaim() never re-checks the lock right before claiming, it just trusts the stale check from earlier. The same job ends up processed twice.

### task

Fix commitClaim() so it re-checks the lock at commit time, ensuring only one worker's claim can ever succeed for a given job.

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
