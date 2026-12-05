# Viewing Running Processes

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Process Inspection, Text Pattern Searching, Command Pipelines |
| Lab page | [https://labex.io/labs/viewing-running-processes-636113](https://labex.io/labs/viewing-running-processes-636113) |

> In this lab, you will learn how to view running processes on a Linux system. You will use the ps command to list processes for the current user and the entire system, and learn how to find specific Process IDs (PIDs).

## Steps

1. Introduction
2. View My Processes (ps) *(checked)*
3. View All Processes (ps aux) *(checked)*
4. Find Process PID *(checked)*
5. Summary

---

## 1. Introduction

Imagine your computer is a busy kitchen.

- **CPU**: Chef.
- **RAM**: Countertop.
- **Processes**: Orders (tasks).

Each process has a ticket number called **PID** (Process ID).

A process is not just a program file sitting on disk. It is a running instance of a program with memory, state, and a place in the scheduler. That distinction becomes important the moment you start monitoring or stopping things.

In this lab, you will check the "Order Rail" to see what is running.

## 2. View My Processes (ps)

First, see what *you* are doing.

Run `ps` (Process Status):

```bash
ps
```

Output:

```plaintext
    PID TTY          TIME CMD
   1234 pts/0    00:00:00 zsh
   1235 pts/0    00:00:00 ps
```

Key terms:

- **PID**: The unique ID.
- **CMD**: The command name.

This output is intentionally small because plain `ps` focuses on processes associated with your current terminal session. It is a quick, local view rather than a whole-system report.

*This step is checked by the lab.*

## 3. View All Processes (ps aux)

To see everything (background tasks, other users), use `ps aux`.

- **a**: All users.
- **u**: User owner.
- **x**: No terminal (background).

Run it:

```bash
ps aux
```

You will see a huge list. Most are system processes owned by `root`.

That is a good reminder that a Linux system is never "just your shell." Even on a quiet machine, many background services and helper processes are already running.

*This step is checked by the lab.*

## 4. Find Process PID

To find a specific process (like finding a needle in a haystack), pipe to `grep`.

Find the **ssh daemon** (`sshd`):

```bash
ps aux | grep sshd
```

Output:

```plaintext
root        5678  ... /usr/sbin/sshd -D
labex       9999  ... grep --color=auto sshd
```

- Line 1: The actual process (PID 5678).
- Line 2: The `grep` command looking for it.

This is a classic beginner moment: the search command itself appears in the results because it is also a process at that moment. It shows that process inspection tools are reporting what is really running right now, not only what you intended to find.

*This step is checked by the lab.*

## 5. Summary

In this lab, you peeked behind the curtain of the operating system. You learned:

- **Process**: A running program.
- **PID**: The unique ticket number for every process.
- **ps**: The command to see your own processes.
- **ps aux**: The command to see *everything*.
- **| grep**: How to filter the noise and find specifically what you are looking for.

This is the first step in troubleshooting "why is my computer slow" or "is my app running"!

