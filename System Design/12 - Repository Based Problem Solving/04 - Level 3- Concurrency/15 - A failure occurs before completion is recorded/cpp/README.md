# Job Service

A small layered job-queue backend: repositories/ hold in-memory state, services/ implement the business
logic. Crediting a job's account is recorded as its own durable ledger entry (hasBeenCredited), separate
from the job's status field.

processJob(jobId, creditAmount) must use a reliable signal for "already processed" that survives a
status update being lost, not just the status field. Fix processJob() in services/jobService.cpp so a
job whose credit already landed can't be credited again even if its status looks PENDING.
