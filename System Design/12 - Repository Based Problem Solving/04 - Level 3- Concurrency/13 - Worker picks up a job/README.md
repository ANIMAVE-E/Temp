# Worker Picks Up A Job

*Level 3: Concurrency* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/worker-picks-up-a-job

**The Job That Runs Twice**

### intro

A small layered job-queue backend: repositories/ hold in-memory state, services/ implement the business logic. A worker picks up a job from the queue, applies its credit to a user's account, and marks it COMPLETED. Queues don't guarantee exactly-once delivery, the same job can be handed to a worker more than once.

### contract

- processJob(jobId, creditAmount) applies the credit and returns PROCESSED the first time a job is handled.
- If the same job is processed again after already being COMPLETED, it must return ALREADY_PROCESSED and must NOT apply the credit again.

### symptom

A job queue occasionally redelivers the same message (this is normal and expected for the queue). One job ends up being picked up by two different workers moments apart. The user's account gets credited twice for a single completed task.

### task

Fix the job service so processing an already-completed job is a safe no-op instead of reapplying the credit.

## Project files

Each language folder holds the full starting project, ready to open and run:

- **javascript**: [`javascript/`](javascript) · 6 files · tests: `test/jobService.test.js` · locked files (do not edit): `test/jobService.test.js`, `README.md`, `package.json`
  - file order: `src/index.js`, `src/repositories/JobRepository.js`, `src/services/JobService.js`, `test/jobService.test.js`, `README.md`, `package.json`
- **java**: [`java/`](java) · 5 files · tests: `test/Main.java` · locked files (do not edit): `test/Main.java`, `README.md`, `pom.xml`
  - file order: `src/repositories/JobRepository.java`, `src/services/JobService.java`, `test/Main.java`, `README.md`, `pom.xml`
- **python**: [`python/`](python) · 7 files · tests: `test/main.py` · locked files (do not edit): `test/main.py`, `README.md`, `requirements.txt`
  - file order: `src/repositories/__init__.py`, `src/repositories/job_repository.py`, `src/services/__init__.py`, `src/services/job_service.py`, `test/main.py`, `README.md`, `requirements.txt`
- **cpp**: [`cpp/`](cpp) · 5 files · tests: `test/main.cpp` · locked files (do not edit): `test/main.cpp`, `README.md`, `CMakeLists.txt`
  - file order: `src/repositories/jobRepository.cpp`, `src/services/jobService.cpp`, `test/main.cpp`, `README.md`, `CMakeLists.txt`
