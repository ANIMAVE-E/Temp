# Inspect the Worker Setting

| | |
|---|---|
| Type | Challenge |
| Level | Intermediate |
| Time | 12 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Process Inspection, Environment Variables, Text Stream Editing |
| Lab page | [https://labex.io/labs/linux-inspect-the-worker-setting-664873](https://labex.io/labs/linux-inspect-the-worker-setting-664873) |

> Read a runtime environment setting from a running worker process and update a handoff file.

## Steps

1. Introduction
2. Capture the Worker Runtime Setting *(checked)*
3. Summary

---

## 1. Introduction

A runtime handoff needs one setting from a worker that is already running. The setting was provided through the worker process environment, not through a project file.

Your task is to leave the prepared handoff file with the `WORKER_CHANNEL` value from the target worker's current runtime environment. Leave the running workers unchanged.

## 2. Capture the Worker Runtime Setting

You are preparing a runtime handoff. The handoff file already names the target worker, but its `WORKER_CHANNEL` value is still unset.

### Current Situation

New terminals start in `/home/labex/project`, which is the working area for this challenge.

The handoff file is `worker-inspection/runtime.env`.

Several prepared worker processes are running.

### Scope

Only these items are in scope:

- `worker-inspection/runtime.env`
- the current process list
- the target worker's process environment
- Target worker: `shipment-pack-worker`
- Setting to capture: `WORKER_CHANNEL`

### Your Goal

The runtime handoff file should contain the target worker's current channel setting.

When you are finished, `worker-inspection/runtime.env` must have the current `WORKER_CHANNEL` value from the running `shipment-pack-worker`. The `worker=` and `mode=` lines must stay unchanged, and both prepared worker processes must remain running.

### Acceptance Criteria

- `worker-inspection/runtime.env` contains the target worker's current `WORKER_CHANNEL` value.
- The `worker=` and `mode=` lines remain unchanged.
- The target worker process remains active.
- The unrelated worker process remains active.

### Hints

<details>
<summary>How can I read a process environment?</summary>

Linux exposes a process environment at `/proc/PID/environ`. Replace `PID` with the target worker's PID.

</details>

<details>
<summary>Why does the environment look hard to read?</summary>

The environment file separates entries with null characters. You can pipe it through `tr '\0' '\n'` to make one setting appear on each line.

</details>

*This step is checked by the lab.*

## 3. Summary

You found a running worker process, read one environment setting through `/proc`, and updated a prepared runtime handoff file without changing the workers.

