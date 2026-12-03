# Job Service

A small layered job-queue backend: repositories/ hold in-memory state, services/ implement the business
logic.

processJob(jobId, creditAmount) must always add to the CURRENT total credited, not a value cached once
when the service was created. Fix src/services/JobService.js so processing a second, different job
correctly builds on top of the first one's credit instead of ignoring it.
