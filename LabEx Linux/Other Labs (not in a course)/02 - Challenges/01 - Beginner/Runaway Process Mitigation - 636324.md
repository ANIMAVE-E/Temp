# Runaway Process Mitigation

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 30 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Process Inspection, Process Signals, Detached Command Execution, Directory Navigation, Resource Monitoring, Text Pattern Searching |
| Lab page | [https://labex.io/labs/runaway-process-mitigation-636324](https://labex.io/labs/runaway-process-mitigation-636324) |

> In this challenge, you will act as a System Administrator to identify and terminate a high-CPU process causing server instability using Linux process management tools.

## Steps

1. Introduction
2. Reproduce Incident *(checked)*
3. Identify Root Cause *(checked)*
4. Find Process PID *(checked)*
5. Attempt Graceful Stop *(checked)*
6. Emergency Termination *(checked)*
7. Summary

---

## 1. Introduction

You are a **Junior SRE**. It's **3:00 AM**.

Alert: **High CPU Usage on Node-Alpha**.

**Mission**:

1. Connect to the server.
2. Identify the rogue process.
3. Terminate it to restore stability.

Follow protocol: **Identify -> Graceful Stop -> Force Stop**.

## 2. Reproduce Incident

Start the "incident" by running `bad_process.sh`.

### Tasks

1. **Navigate**: Go to `~/project`.
2. **Start Process**: Run `bad_process.sh` in the **background**.

### Requirements

- Start `bad_process.sh` from `~/project`.
- Run it in the background by ending the command with `&`.

### Examples

```bash
./backup.sh &
```

### Hints

<details>
<summary>Hint: Keep the shell prompt free</summary>

Run the script from `~/project` and end the command with `&` so it continues running in the background.

</details>

*This step is checked by the lab.*

## 3. Identify Root Cause

Check what is consuming resources.

### Tasks

1. **Launch Monitor**: Start the real-time process monitor.
2. **Identify**: Find the top CPU consumer.
3. **Exit**: Press `q`.

### Requirements

- Use `top` to inspect running processes.
- Identify the process consuming the most CPU and then exit `top` with `q`.

### Examples

```bash
top
```

### Hints

<details>
<summary>Hint: Use an interactive monitor</summary>

Launch the standard real-time process monitor, identify the busiest process, and leave the monitor with `q`.

</details>

*This step is checked by the lab.*

## 4. Find Process PID

Get the PID of `bad_process.sh`.

### Tasks

1. **Find the PID**: Identify the PID of `bad_process.sh`.

### Requirements

- Use `pgrep` or `ps` to locate the process.
- The PID you find must belong to `bad_process.sh`, not to your `grep` command or another unrelated process.

### Examples

```bash
pgrep sshd
```

### Hints

<details>
<summary>Hint: Find the real process PID</summary>

Use a command that searches process names or lists process details, but make sure the PID belongs to `bad_process.sh` itself.

</details>

*This step is checked by the lab.*

## 5. Attempt Graceful Stop

Try to stop it gently (SIGTERM).

### Tasks

1. **Send SIGTERM**: Use `kill` to send the default termination signal to the PID you identified.
2. **Observe the Result**: Notice that the process does not stop cleanly.

### Requirements

- Use `kill` without specifying `-9`, so the default signal is SIGTERM.
- Target the PID of `bad_process.sh`.

### Examples

```bash
kill 1234
```

### Hints

<details>
<summary>Hint: Default kill signal first</summary>

Use `kill` with just the PID so the shell sends SIGTERM before you resort to force.

</details>

*This step is checked by the lab.*

## 6. Emergency Termination

The process is stuck. Use force.

### Tasks

1. **Force Kill**: Send SIGKILL (Signal 9).
2. **Verify**: Ensure it's gone.

### Requirements

- Use `kill -9`.

### Examples

```bash
kill -9 1234
```

### Hints

<details>
<summary>Hint: Force only after SIGTERM fails</summary>

Use the same PID from the earlier step, but this time send signal 9 to terminate the stuck process immediately.

</details>

*This step is checked by the lab.*

## 7. Summary

Mission accomplished. Node-Alpha is stable.

You practiced:

1. **Starting Jobs**: `&`.
2. **Monitoring**: `top`.
3. **Finding PIDs**: `pgrep`.
4. **Lifecycle**: Polite `kill` vs Force `kill -9`.

This is standard procedure for managing live environments.

