# Worker Service

A small layered job-processing backend: repositories/ hold in-memory state (a per-job lock expiry
timestamp), services/ implement the business logic. A worker still processing a long-running job
calls extendLock(jobId, currentTime, additionalTicks) to push its lock further into the future
before the original expiry passes.

extendLock() must actually persist the renewed expiry, not just compute it. A lock that was
correctly extended must still block other workers' claims even after the original, shorter expiry
would have passed. Fix extendLock() in services/workerService.cpp.
