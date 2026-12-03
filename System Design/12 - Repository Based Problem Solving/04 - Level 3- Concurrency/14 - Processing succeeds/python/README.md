# Job Service

A small layered job-queue backend: repositories/ hold in-memory state, services/ implement the business
logic.

process_job(job_id, credit_amount) must always add to the CURRENT total credited, not a value cached once
when the service was created. Fix services/job_service.py so processing a second, different job
correctly builds on top of the first one's credit instead of ignoring it.
