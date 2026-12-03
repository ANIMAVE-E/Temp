# Job Service

A small layered job-queue backend: repositories/ hold in-memory state, services/ implement the business
logic. Crediting a job's account is recorded as its own durable ledger entry, separate from the job's
status field.

process_job(job_id, credit_amount) must stay idempotent across repeated retries, not just a single one:
no matter how many times a job with a lost status update gets retried, the credit must land exactly
once. Fix services/job_service.py.
