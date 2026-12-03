# Worker Service

A small layered job-processing backend: repositories/ hold in-memory state (a per-job lock expiry
timestamp), services/ implement the business logic. A worker still processing a long-running job
calls extend_lock(job_id, current_time, additional_ticks) to push its lock further into the future
before the original expiry passes.

extend_lock() must actually persist the renewed expiry, not just compute it. A lock that was
correctly extended must still block other workers' claims even after the original, shorter expiry
would have passed. Fix src/services/worker_service.py.
