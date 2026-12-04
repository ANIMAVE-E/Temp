# Gate the Next Step on Success

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 10 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Exit Status, Command Chaining, File Creation |
| Lab page | [https://labex.io/labs/linux-gate-the-next-step-on-success-664867](https://labex.io/labs/linux-gate-the-next-step-on-success-664867) |

> Run a prepared health command and create the next-step marker only after it succeeds.

## Steps

1. Introduction
2. Create the Next-Step Marker After a Successful Check *(checked)*
3. Summary

---

## 1. Introduction

A worker handoff has a prepared health command. The next step should only be marked ready if that command exits successfully.

Your task is to leave the handoff with a ready marker only after the prepared health command succeeds. This keeps the handoff from moving forward after a failed check.

## 2. Create the Next-Step Marker After a Successful Check

You are preparing a worker handoff. The handoff should move forward only after the prepared health command succeeds.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The health command is `worker-checks/run-health-check.sh`.

The health output should appear at `health-output/latest.status`. The next-step marker should be `worker-handoff/next-step.ready`.

### Scope

Only these paths are in scope:

- `worker-checks/run-health-check.sh`
- `health-output`
- `worker-handoff`

### Your Goal

The worker handoff should show a successful health check and an open next-step gate.

When you are finished, `health-output/latest.status` must contain the successful health result, `worker-handoff/next-step.ready` must contain `next=collect-export`, and no `worker-handoff/next-step.failed` file should exist.

### Acceptance Criteria

- The health command succeeds.
- `health-output/latest.status` exists and contains the successful health result.
- `worker-handoff/next-step.ready` exists.
- The next-step marker contains `next=collect-export`.
- No `worker-handoff/next-step.failed` file exists.

### Hints

<details>
<summary>How can I check whether a command succeeded?</summary>

A command succeeds when it exits with status `0`. You can inspect the previous command's status with `echo $?`.

</details>

<details>
<summary>How can I run the next command only after success?</summary>

The `&&` operator runs the command on its right only if the command on its left succeeds.

</details>

*This step is checked by the lab.*

## 3. Summary

You used command success as a gate before creating the next-step marker for a worker handoff.

