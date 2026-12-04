# Foreground and Background Jobs

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Terminal Job Control, Process Signals, Detached Command Execution, Command Execution, Process Inspection |
| Lab page | [https://labex.io/labs/foreground-and-background-jobs-636109](https://labex.io/labs/foreground-and-background-jobs-636109) |

> In this lab, you will learn how to manage foreground and background jobs in Linux. You will practice starting processes in the background, suspending foreground processes, listing active jobs, and bringing background jobs back to the foreground.

## Steps

1. Introduction
2. Start Background Job (&) *(checked)*
3. Start Foreground Job *(checked)*
4. Suspend Job (Ctrl+Z) *(checked)*
5. List Active Jobs (jobs) *(checked)*
6. Resume in Foreground (fg) *(checked)*
7. Summary

---

## 1. Introduction

Imagine you are cooking.

- **Foreground Job**: Chopping onions (blocks you).
- **Background Job**: Soup simmering (runs without you).

In Linux, standard commands block the terminal. You can move them to the "back burner" to multitask.

This topic is specifically about **job control**, which is a shell feature layered on top of processes. A job is how your shell keeps track of commands you started from that terminal, especially when they move between the foreground and background.

## 2. Start Background Job (&)

Use `&` to run a task on the "back burner".

Run `sleep 1000` in background:

```bash
sleep 1000 &
```

Output:

```plaintext
[1] 1234
```

- `[1]`: Job ID.
- `1234`: PID.

Those are not the same thing. The shell's job number is local to your current shell session, while the PID is the system-wide process identifier.

The prompt returns immediately. The job is running.

*This step is checked by the lab.*

## 3. Start Foreground Job

Now run a command normally (Foreground).

```bash
sleep 2000
```

The terminal "freezes".

This is a **Foreground Job**. It blocks the terminal until it finishes.

Blocking here means your shell is waiting for that job to finish or change state before giving you the prompt back.

*This step is checked by the lab.*

## 4. Suspend Job (Ctrl+Z)

To get your terminal back without killing the job, **Pause** it.

Press **Ctrl + Z**:

```plaintext
^Z
[2]  + suspended  sleep 2000
```

The job \[2\] is now **Suspended** (Stopped). It is frozen in time.

Suspending a process is different from killing it. The process still exists, but it is paused and not currently making progress.

*This step is checked by the lab.*

## 5. List Active Jobs (jobs)

Use `jobs` to see what is cooking.

```bash
jobs
```

Output:

```plaintext
[1]  - running    sleep 1000
[2]  + suspended  sleep 2000
```

- Job \[1\]: Running (Background).
- Job \[2\]: Stopped (Background).

This job list belongs to the shell, not to the whole operating system. Another terminal will not share the same job table, even though the underlying processes may still exist.

*This step is checked by the lab.*

## 6. Resume in Foreground (fg)

Bring Job 1 back to the front using `fg` (Foreground).

```bash
fg %1
```

The prompt disappears. `sleep 1000` is now blocking again.

Bringing a job back to the foreground gives it control of the terminal again, which is why the shell stops accepting new commands until that foreground job finishes or is interrupted.

Kill it with **Ctrl + C**.

*This step is checked by the lab.*

## 7. Summary

In this lab, you learned how to multitask in the Linux Kitchen. You learned:

- **Background (`&`)**: Start a command without blocking the terminal.
- **Foreground (Default)**: Start a command that blocks the terminal.
- **Suspend (`Ctrl+Z`)**: Pause the current foreground command.
- **jobs**: List all your background/paused tasks.
- **fg**: Bring a background task to the foreground.

Now you can run long scripts, download files, and edit code all in the same terminal window!

