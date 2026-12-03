# Worker Service

A small layered job-processing backend: repositories/ hold in-memory state (per-job locks),
services/ implement the business logic. A worker's claim attempt is split into two steps:
startClaim() checks whether the job is already locked, and commitClaim() finishes by locking it —
representing the gap between a worker's check and its claim actually landing.

Exactly one worker must ever successfully claim a given job, even when multiple workers check the
lock before any of them commits. Fix commitClaim() in services/workerService.cpp.
