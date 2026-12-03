# Processing Succeeds

*Level 3: Concurrency* · Build: `payment-system` · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/repository-based-problem-solving/processing-succeeds

**The Job That Runs Twice**

### intro

A small layered job-queue backend: repositories/ hold in-memory state, services/ implement the business logic. A worker picks up a job, applies its credit to a running total, and marks it COMPLETED.

### contract

- processJob(jobId, creditAmount) adds creditAmount to the CURRENT total credited, not a value from whenever the service started.
- Processing job A followed by job B must leave the total credited equal to both of their amounts added together.
- This must hold for any number of jobs processed one after another.

### symptom

A worker processes one job successfully, credit shows up correctly. It picks up a second, completely different job right after and processes that one too. Afterward, the total credited only reflects the SECOND job, the first job's credit is nowhere to be found.

### task

Fix the job service so every job's credit is added to the current running total, not a value cached back when the service was first created.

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
