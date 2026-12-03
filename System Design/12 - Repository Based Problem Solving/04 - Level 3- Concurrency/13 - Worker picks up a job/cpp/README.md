# Job Service

A small layered job-queue backend: repositories/ hold in-memory state, services/ implement the business
logic. A worker picks up a job, applies its credit, and marks it COMPLETED.

processJob(jobId, creditAmount) must be idempotent: if a job that's already COMPLETED gets processed
again (a duplicate delivery, a second worker picking it up), it must return ALREADY_PROCESSED and must
NOT apply the credit again. Fix processJob() in services/jobService.cpp.
