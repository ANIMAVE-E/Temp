# Worker Service

A small layered job-processing backend: repositories/ hold in-memory state (a per-job lock expiry
timestamp), services/ implement the business logic. claim_job(job_id, current_time,
lock_duration_ticks) is supposed to lock a job for the given duration, then let it be claimed
again once that lock has expired.

A lock record existing must not be treated as proof the job is still locked, only a lock whose
expiry hasn't passed yet counts. Fix src/services/worker_service.py.
