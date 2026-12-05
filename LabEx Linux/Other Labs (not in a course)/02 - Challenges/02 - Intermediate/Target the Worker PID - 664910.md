# Target the Worker PID

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Process Inspection, Text Stream Editing |
| Lab page | [https://labex.io/labs/linux-target-the-worker-pid-664910](https://labex.io/labs/linux-target-the-worker-pid-664910) |

> Find the PID for a named worker process and update a prepared diagnostic state file.

## Steps

1. Introduction
2. Update the Diagnostic Target PID *(checked)*
3. Summary

---

## 1. Introduction

A diagnostic handoff is waiting for the PID of one specific worker. A PID is the numeric process ID that Linux assigns to a running process. Several prepared workers are running, so the next diagnostic step needs the PID for the target worker, not just any process.

Your task is to leave the prepared diagnostic state file pointing at the current PID for the named worker. Leave the worker processes running.

## 2. Update the Diagnostic Target PID

You are preparing a diagnostic handoff. The state file already names the worker to inspect, but its PID field is still unset.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The diagnostic state file is `worker-diagnostics/target.state`.

Several prepared worker processes are running.

### Scope

Only these items are in scope:

- `worker-diagnostics/target.state`
- the current process list

### Your Goal

The diagnostic state file should identify the currently running `billing-retry-worker` process.

When you are finished, `worker-diagnostics/target.state` must have a numeric `pid=` value for the running `billing-retry-worker`, while its `worker=` and `mode=` lines stay unchanged. All prepared worker processes must remain running.

### Acceptance Criteria

- `worker-diagnostics/target.state` contains a numeric PID for the target worker.
- The PID points to the currently running target worker process.
- The `worker=` and `mode=` lines remain unchanged.
- The target worker process remains active.

### Hints

<details>
<summary>How can I find the PID?</summary>

`ps -ef` shows PIDs and command names. `pgrep -f worker-name` can print the PID for a matching command line.

</details>

<details>
<summary>What exactly should I update?</summary>

Keep the state file format the same and replace only the value after `pid=`.

</details>

*This step is checked by the lab.*

## 3. Summary

You located the PID for a named worker process and updated a diagnostic state file while leaving the worker processes running.

