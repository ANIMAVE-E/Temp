# Worker Service

A small layered job-processing backend: repositories/ hold in-memory state (a per-job lock with an
owner and an expiry), services/ implement the business logic. release_lock(job_id, worker_id) is
supposed to free a job's lock, but only when the caller is the worker who currently holds it.

A worker whose claim attempt failed must not be able to release a lock it never actually held.
Fix src/services/worker_service.py.
