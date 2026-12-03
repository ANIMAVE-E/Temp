# Job Service

A small layered job-queue backend: repositories/ hold in-memory state, services/ implement the business
logic. Crediting a job's account is recorded as its own durable ledger entry, separate from the job's
status field.

processJob(jobId, creditAmount) must stay idempotent across repeated retries, not just a single one: no
matter how many times a job with a lost status update gets retried, the credit must land exactly once.
Fix processJob() in services/jobService.cpp.
