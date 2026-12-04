# Real-time Monitoring with top

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Resource Monitoring, Process Inspection, Output Redirection |
| Lab page | [https://labex.io/labs/real-time-monitoring-with-top-636111](https://labex.io/labs/real-time-monitoring-with-top-636111) |

> In this lab, you will learn how to monitor system activity dynamically using the top command. You will master sorting processes by memory and CPU usage to identify resource-intensive applications.

## Steps

1. Introduction
2. Start top (Dashboard) *(checked)*
3. Sort by Memory (Shift + M) *(checked)*
4. Sort by CPU (Shift + P) *(checked)*
5. Identify Resource Hog *(checked)*
6. Summary

---

## 1. Introduction

If `ps` is a **Photograph**, `top` is a **Movie**.

`top` is a live dashboard updating every few seconds:

- Who is using CPU?
- Who is eating RAM?
- How busy is the system?

In this lab, you will catch resource-hungry apps in the act.

This matters because troubleshooting performance often depends on timing. A command like `ps` gives you a snapshot, but `top` lets you observe activity as it changes.

## 2. Start top (Dashboard)

Run `top` to start the live view.

```bash
top
```

It takes over your screen.

- **Header**: System overview (Load, CPU, RAM).
- **List**: Processes ranked by usage (updates every 3s).

The header and the process list answer different questions. The header tells you about overall system health, while the process table helps identify which specific programs are contributing to that state.

**Controls**:

- Press **q** to Exit.

Try exiting and restarting it.

*This step is checked by the lab.*

## 3. Sort by Memory (Shift + M)

Is RAM running low? Sort by Memory.

While `top` is running:

- Press **Shift + M**.

The process using the most RAM moves to the top.

You might see `python3` (our simulated heavy app).

Sorting is important because a long process list is only useful if you can quickly surface the biggest consumers. Monitoring tools are often about prioritizing attention, not just displaying data.

*This step is checked by the lab.*

## 4. Sort by CPU (Shift + P)

Is the fan spinning loudly? Sort by CPU.

While `top` is running:

- Press **Shift + P**.

This shows who is doing the most calculations. You can toggle between **M** and **P** anytime.

CPU-heavy and memory-heavy processes are not always the same programs, which is why both views matter when diagnosing performance problems.

*This step is checked by the lab.*

## 5. Identify Resource Hog

Act as a detective. Find the PID of the `python3` process.

1. Ensure `top` is running.
2. Sort by Memory (`Shift + M`).
3. Find the `python3` row.
4. Note the **PID** (First number on the left).
5. Quit (`q`).

Write the PID to a file (replace `1234` with the real number):

```bash
echo "1234" > ~/project/hog_pid.txt
```

Verify:

```bash
cat ~/project/hog_pid.txt
```

This is how admins find frozen apps.

More generally, this is how administrators connect symptoms to causes: observe overall slowness, sort by resource usage, identify the relevant PID, and then decide what action is appropriate.

*This step is checked by the lab.*

## 6. Summary

In this lab, you mastered the live dashboard of Linux. You learned:

- **top**: The command to see real-time system stats.
- **Shift + M**: Sort by Memory (Find the RAM hogs).
- **Shift + P**: Sort by CPU (Find the Processor hogs).
- **q**: Quit the dashboard.

With this tool, you can instantly tell "why is the system slow" just by looking at the top of the list!

