# Process Priority with nice and renice

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Process Priorities, Process Inspection, Detached Command Execution |
| Lab page | [https://labex.io/labs/process-priority-with-nice-and-renice-636110](https://labex.io/labs/process-priority-with-nice-and-renice-636110) |

> In this lab, you will learn how to manage process priorities in Linux using nice and renice commands to optimize CPU scheduling and system performance.

## Steps

1. Introduction
2. Check Default Priority *(checked)*
3. Start with Low Priority (nice) *(checked)*
4. Change Priority (renice) *(checked)*
5. Verify Priorities *(checked)*
6. Summary

---

## 1. Introduction

Linux processes are like people in a grocery line. The CPU is the cashier.

We can assign a "Niceness" score:

- **High Niceness (+19)**: "You go first." (Low Priority.
- **Low Niceness (-20)**: "I need service NOW." (High Priority).

In this lab, you will manage "Niceness" to optimize performance.

This mechanism is not about morality; it is about CPU scheduling. Niceness influences how politely a process competes for processor time relative to other processes.

## 2. Check Default Priority

Start a background process:

```bash
sleep 3000 &
```

Check its "Nice Value" (NI) with `ps -l`:

```bash
ps -l
```

Output:

```plaintext
F S   UID   PID ... PRI  NI ... CMD
4 S  5000   364 ...  85   0 ... sleep
```

Look at **NI**. The default is **0** (Standard Priority).
*Note: Some shells might start background jobs with NI 5, but usually it is 0.*

Priority tuning matters most when several runnable processes are competing for CPU time. If the system is idle, changing niceness often has little visible effect.

*This step is checked by the lab.*

## 3. Start with Low Priority (nice)

Run a heavy task politely ("Be nice").

Start `sleep` with niceness +10:

```bash
nice -n 10 sleep 4000 &
```

Check scoreboards:

```bash
ps -l
```

Output:

```plaintext
... NI ... CMD
...  0 ... sleep
... 10 ... sleep
```

The new process has NI **10**. The CPU will prioritize the first one.

Higher nice values mean a process is being more cooperative and less demanding. That is why "nice" is named the way it is.

*This step is checked by the lab.*

## 4. Change Priority (renice)

Change priority of a running process using `renice`.

Find PID of the first `sleep 3000`:

```bash
pgrep -f "sleep 3000"
```

Let's make it nicer (set NI to 5). Replace `<PID>` with the number:

```bash
renice -n 5 -p <PID>
```

Output: `old priority 0, new priority 5`.

*Note: Regular users can only make things nicer (higher number).*

This is a safety rule. Letting ordinary users give their own processes extremely aggressive priority could make shared systems unfair or unstable.

*This step is checked by the lab.*

## 5. Verify Priorities

Check the final results.

```bash
ps -o pid,ni,comm
```

Output:

```plaintext
    PID  NI COMMAND
    364   5 sleep
    399  10 sleep
```

This custom output shows exactly what we managed.

*This step is checked by the lab.*

## 6. Summary

In this lab, you learned how to influence the CPU's behavior. You learned:

- **Niceness**: The "politeness" score of a process (-20 to 19).
- **High Score = Low Priority**: Being nice means waiting your turn.
- **nice**: Start a new program with a specific score.
- **renice**: Change the score of a running program.

By managing niceness, you ensure your heavy background tasks don't ruin the performance of your interactive apps!

