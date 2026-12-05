# Close the Worker Handoff

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 12 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Process Inspection, Text Pattern Searching, Output Redirection |
| Lab page | [https://labex.io/labs/linux-close-the-worker-handoff-664842](https://labex.io/labs/linux-close-the-worker-handoff-664842) |

> Use process inspection, a health command, and script output to leave a worker pickup directory ready.

## Steps

1. Introduction
2. Close the Worker Handoff *(checked)*
3. Summary

---

## 1. Introduction

A worker handoff is ready for final closeout. The worker should still be running, its health command should succeed, and the pickup folder should contain the generated handoff output.

Your task is to leave the final pickup artifacts in place only after the prepared health command can confirm the worker is healthy.

## 2. Close the Worker Handoff

You are closing a worker handoff. The prepared worker should still be active, and the pickup files should be created only after the health command succeeds.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The closeout tools are in `worker-closeout`.

The pickup folder is `worker-closeout/pickup`.

### Scope

Only these items are in scope:

- `worker-closeout`
- the current process list

### Your Goal

The worker handoff should be ready for pickup.

When you are finished, `handoff-close-worker` must still be running, `worker-closeout/check-worker.sh` must succeed, `worker-closeout/pickup/ready.txt` must contain the pickup output, and `worker-closeout/pickup/READY` must contain `ready=worker-handoff`. Do not create a failed marker.

### Acceptance Criteria

- `handoff-close-worker` remains running.
- The health command succeeds and reports `health=ok`.
- `worker-closeout/pickup/ready.txt` contains the pickup output.
- `worker-closeout/pickup/READY` contains `ready=worker-handoff`.
- No failed marker exists in the pickup folder.

### Hints

<details>
<summary>How can I confirm the worker process is present?</summary>

Use `ps -ef` or `pgrep -f handoff-close-worker`.

</details>

<details>
<summary>How can I gate the pickup output on health success?</summary>

Run the health command first. If it exits successfully, run the pickup command and redirect its output to the pickup file.

</details>

*This step is checked by the lab.*

## 3. Summary

You closed a worker handoff by confirming the worker process, running a successful health check, and creating the final pickup artifacts.

