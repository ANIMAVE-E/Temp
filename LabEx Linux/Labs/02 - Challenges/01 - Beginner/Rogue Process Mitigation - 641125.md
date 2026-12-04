# Rogue Process Mitigation

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Process Inspection, Resource Monitoring, Process Signals |
| Lab page | [https://labex.io/labs/challenge-rogue-process-mitigation-641125](https://labex.io/labs/challenge-rogue-process-mitigation-641125) |

> In this challenge, you will address a performance issue caused by a runaway background process. You must locate the high-CPU process and terminate it safely to restore system stability.

## Steps

1. Introduction
2. Identify the Culprit *(checked)*
3. Terminate the Process *(checked)*
4. Summary

---

## 1. Introduction

**Alert:** The monitoring dashboard for `server-beta` is flashing red. The CPU usage has spiked to 100%, and users are reporting extreme sluggishness.

Your task is to identify the rogue process causing this issue and terminate it immediately to prevent a total system crash.

**Goals:**

1. **Analyze** the system load.
2. **Identify** the Process ID (PID) of the resource hog.
3. **Terminate** the process.

## 2. Identify the Culprit

The server is struggling under an intense load. You must use system monitoring tools to pinpoint the exact process that is monopolizing the CPU and identify its unique Process ID (PID).

### Tasks

Use a process-monitoring command to identify the process that is consuming the most CPU and note its PID and process name.

### Requirements

- Identify the process name consuming the most CPU. (You don't need to submit the name, just find it to proceed).

### Examples

The suspicious process will appear near the top of the CPU usage list and should have a name related to the stress test that was started during setup.

### Hints

<details>
<summary>Hint: Monitoring Tools</summary>

Use a command that sorts or displays processes by CPU usage so the busiest process appears first.

</details>

*This step is checked by the lab.*

## 3. Terminate the Process

Once the rogue process has been identified, you must take immediate action to stop it. By targeting the specific PID, you will safely end the resource-heavy task and return the server to its normal operating state.

### Tasks

Use `kill` with the PID you identified in Step 1, then verify that the rogue process is no longer running.

### Requirements

- The process named `stress_test_proc` must be terminated.
- You must use the PID to kill the process.

### Examples

After the process is terminated, commands such as `pgrep -f stress_test_proc` should return no running process.

### Hints

<details>

<summary>Hint: Killing processes</summary>

Use the PID from the previous step with the `kill` command. In this challenge, targeting the exact PID is the required approach.

</details>

*This step is checked by the lab.*

## 4. Summary

Excellent work. You have:

1. Diagnosed a high-load system event.
2. Identified the specific process causing the issue.
3. Successfully terminated the process to restore system health.

This is a critical skill for maintaining production server stability.

