# Guard the Slow Check

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Exit Status, Command Chaining, File Creation |
| Lab page | [https://labex.io/labs/linux-guard-the-slow-check-664868](https://labex.io/labs/linux-guard-the-slow-check-664868) |

> Run a slow diagnostic with a timeout and leave a timeout status for the handoff.

## Steps

1. Introduction
2. Guard the Slow Diagnostic *(checked)*
3. Summary

---

## 1. Introduction

A diagnostic command can hang long enough to block a worker handoff. The team still wants evidence that the check started, but the terminal should not be tied up waiting for a slow completion.

Your task is to leave handoff evidence that the slow diagnostic started but was stopped by a timeout.

## 2. Guard the Slow Diagnostic

You are preparing a handoff for a diagnostic that may run too long. The check should be started, but it must not block the handoff indefinitely.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The diagnostic command is `slow-check/run-slow-check.sh`.

The log and status files belong in `slow-check-output`.

### Scope

Only these paths are in scope:

- `slow-check/run-slow-check.sh`
- `slow-check-output`

### Your Goal

The slow-check output folder should show a guarded diagnostic run.

When you are finished, `slow-check-output/slow-check.log` must show that the diagnostic started but did not complete, and `slow-check-output/slow-check.status` must show `status=timed-out`. The prepared diagnostic script must remain executable and unchanged.

### Acceptance Criteria

- The diagnostic log contains `diagnostic=started`.
- The diagnostic log does not contain `diagnostic=completed`.
- The status file contains `status=timed-out`.
- The prepared diagnostic script remains executable.

### Hints

<details>
<summary>How can I limit how long a command runs?</summary>

Use `timeout` before the command. For example, `timeout 2 command` stops the command after about two seconds.

</details>

<details>
<summary>How can I handle the timeout result?</summary>

If a timeout stops the command, the command exits unsuccessfully. You can use `||` to run a follow-up command after that failure.

</details>

*This step is checked by the lab.*

## 3. Summary

You used `timeout` to prevent a slow diagnostic from blocking the handoff and left a clear timeout status artifact.

