# Stopping and Killing Processes

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Process Inspection, Process Signals, Detached Command Execution, Text Pattern Searching, Command Pipelines, Terminal Job Control |
| Lab page | [https://labex.io/labs/stopping-and-killing-processes-636112](https://labex.io/labs/stopping-and-killing-processes-636112) |

> In this lab, you will learn how to manage processes in Linux. You will start a background process, find its Process ID (PID), and practice terminating it using both gentle and forceful methods like kill and pkill.

## Steps

1. Introduction
2. Start Dummy Process *(checked)*
3. Find PID *(checked)*
4. Terminate Gently (kill) *(checked)*
5. Force Kill (kill -9) *(checked)*
6. Kill by Name (pkill) *(checked)*
7. Summary

---

## 1. Introduction

Managing processes is like being a Traffic Controller:

- **Polite Stop (SIGTERM)**: "Please stop." (Allows saving data).
- **Force Stop (SIGKILL)**: "Road spikes!" (Instant stop, potential data loss).

In this lab, you will stop unresponsive programs safely.

This is really about **signals**, which are messages the system can send to a process. Not every stop request is the same, and Linux gives you several levels of force.

## 2. Start Dummy Process

Start `bad_process.sh` (a dummy infinite loop) in the background.

```bash
./bad_process.sh &
```

Output:

```plaintext
[1] 1234
```

It is running silently in the background.

That makes it a good practice target because background processes are common in real systems, especially services, scripts, and helper jobs.

*This step is checked by the lab.*

## 3. Find PID

To stop a process, you need its License Plate (PID).

Find it with `ps aux`:

```bash
ps aux | grep bad_process.sh
```

Output:

```plaintext
labex   376 ... /bin/bash ./bad_process.sh
```

Identify the PID (e.g., `376`).

*This step is checked by the lab.*

## 4. Terminate Gently (kill)

The `kill` command sends `SIGTERM` (Polite Stop) by default.

The command name can be misleading. `kill` does not always mean "destroy immediately." Often it simply means "send a signal," and the default signal is a request to terminate cleanly.

Run it (replace `<PID>` with your number):

```bash
kill <PID>
```

Verify it is gone:

```bash
jobs
```

It should say `terminated` or show nothing.

*This step is checked by the lab.*

## 5. Force Kill (kill -9)

Some programs refuse to stop. We created `stubborn_process.sh` to ignore `SIGTERM`.

That is why Linux has stronger signals available. A well-behaved process may handle polite termination gracefully, but a stubborn or broken process may require force.

Start it:

```bash
./stubborn_process.sh &
```

Find PID:

```bash
ps aux | grep stubborn
```

Try gentle kill:

```bash
kill <PID>
```

Output: `I refuse to stop!`.

Use **Force Kill** (`-9`):

```bash
kill -9 <PID>
```

Verify:

```bash
jobs
```

Output: `killed`. The kernel pulled the plug.

`SIGKILL` is powerful because the process cannot catch or ignore it. That is useful in emergencies, but it also means the process gets no chance to clean up.

*This step is checked by the lab.*

## 6. Kill by Name (pkill)

Don't want to find PIDs? Use `pkill`.

Start `bad_process.sh` again:

```bash
./bad_process.sh &
```

Kill by name:

```bash
pkill -f bad_process.sh
```

Verify:

```bash
jobs
```

`pkill` finds the PID and kills it automatically.

*This step is checked by the lab.*

## 7. Summary

In this lab, you learned to be the Traffic Controller of your Linux system. You learned:

- **kill <PID>**: The polite way to stop a specific process (SIGTERM).
- **kill -9 <PID>**: The forceful way to destroy a frozen process (SIGKILL).
- **pkill <name>**: The shortcut to kill by name without looking up the number.

Remember: Always try the polite `kill` first. Only use `-9` if the process refuses to listen!

