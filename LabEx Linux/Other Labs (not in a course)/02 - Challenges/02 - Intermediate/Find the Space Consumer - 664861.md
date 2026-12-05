# Find the Space Consumer

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Disk Usage Analysis, File Copying |
| Lab page | [https://labex.io/labs/linux-find-the-space-consumer-664861](https://labex.io/labs/linux-find-the-space-consumer-664861) |

> Use disk usage evidence to route the cleanup ticket for the largest project directory.

## Steps

1. Introduction
2. Find the Space Consumer *(checked)*
3. Summary

---

## 1. Introduction

Before cleaning storage, operators need evidence about what is actually using space. Guessing from names alone can send the wrong directory to cleanup and waste time.

In this challenge, several project directories have cleanup tickets, but only the largest directory should be queued first. Your job is to leave the cleanup queue with the ticket for the largest measured directory.

## 2. Find the Space Consumer

A cleanup review is starting, but the first ticket should be based on measured disk usage, not a guess. Each candidate directory has its own cleanup ticket.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

Candidate directories are under `storage-review/data`.

The cleanup queue is `storage-review/cleanup-queue`.

The queue is currently empty.

### Scope

- Candidate root: `storage-review/data`
- Cleanup queue: `storage-review/cleanup-queue`
- Ticket name inside each candidate: `cleanup-ticket.txt`
- Useful commands: `du`, `ls`, `cat`, `cp` or `mv`

### Your Goal

The cleanup queue should contain the ticket for the directory that is using the most disk space.

When you are finished, `storage-review/cleanup-queue` must contain only the cleanup ticket for the largest candidate directory, and the candidate data files under `storage-review/data` must remain in place.

### Acceptance Criteria

- The cleanup queue contains the cleanup ticket for the largest directory.
- The cleanup queue does not contain tickets for smaller directories.
- The candidate data files have not been deleted.

### Hints

<details>
<summary>How can I compare directory sizes?</summary>

Try `du -sh PATH/*` on the candidate root to print a readable size for each directory.

</details>

<details>
<summary>Should I remove the large directory?</summary>

No. This challenge only routes the correct cleanup ticket. The request explicitly says not to delete data files.

</details>

*This step is checked by the lab.*

## 3. Summary

You used disk usage evidence to identify the largest project directory and routed its cleanup ticket without deleting the underlying data. This is the safe first step before any storage cleanup work.

