# Job Runs Again And Duplicates The Operation

*Level 3: Concurrency* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/job-runs-again-and-duplicates-the-operation

**The Job That Runs Twice**

### intro

A small layered job-queue backend: repositories/ hold in-memory state, services/ implement the business logic. Crediting a job's account is recorded as its own durable ledger entry, separate from the job's status field, since the status update and the credit can be written at different times.

### contract

- processJob(jobId, creditAmount) applies the credit and returns PROCESSED the first time a job is handled.
- If a job has already been credited, processing it again must return ALREADY_PROCESSED and must NOT apply the credit again, no matter how many times it's retried.
- A job that gets retried five times after five lost status updates must still only ever be credited once.

### symptom

A flaky worker keeps crashing right after crediting a job but before recording completion. The job queue keeps redelivering it. Each redelivery credits the account again. By the time someone notices, a single job has been credited a dozen times.

### task

Fix the job service so no matter how many times a job with a lost status update gets retried, its credit only ever lands once.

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
