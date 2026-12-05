# Release the Stale Lock

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Process Inspection, Process Signals, File Removal |
| Lab page | [https://labex.io/labs/linux-release-the-stale-lock-664890](https://labex.io/labs/linux-release-the-stale-lock-664890) |

> Stop a harmless stuck worker and remove the stale lock file that blocks the next run.

## Steps

1. Introduction
2. Clear the Stale Worker Lock *(checked)*
3. Summary

---

## 1. Introduction

A harmless worker became stuck during a maintenance run and left a lock file behind. The next run cannot start until the stuck worker is stopped and the stale lock is cleared.

Your task is to leave the maintenance runtime unblocked by stopping the named stuck worker and removing its stale lock file. Do not stop unrelated workers.

## 2. Clear the Stale Worker Lock

You are taking over a blocked maintenance run. A stale lock file points to the stuck worker that must be stopped before the lock can be cleared.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The lock file is `worker-runtime/stale-sync.lock`.

At least one unrelated worker process is also running.

### Scope

Only these items are in scope:

- `worker-runtime/stale-sync.lock`
- the current process list

### Your Goal

The maintenance runtime should be clear of the stale lock:

- the `stale-sync-worker` process is no longer running;
- `worker-runtime/stale-sync.lock` no longer exists;
- the unrelated `healthy-report-worker` process is still running.

### Acceptance Criteria

- The stuck worker process is no longer running.
- The stale lock file has been removed.
- The unrelated worker process remains running.

### Hints

<details>
<summary>How can I find the stuck worker?</summary>

Use `ps -ef` or `pgrep -f` with the stuck worker name from the step.

</details>

<details>
<summary>How can I stop the stuck worker?</summary>

Use `kill` with the PID of the stuck worker. Recheck the process list before removing the lock.

</details>

*This step is checked by the lab.*

## 3. Summary

You stopped a named stuck worker process, removed the stale lock file, and preserved an unrelated running worker.

