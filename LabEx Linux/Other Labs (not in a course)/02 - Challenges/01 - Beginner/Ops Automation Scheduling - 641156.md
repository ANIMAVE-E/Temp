# Ops Automation Scheduling

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Scheduled Tasks, Output Redirection, Redirection |
| Lab page | [https://labex.io/labs/ops-automation-scheduling-641156](https://labex.io/labs/ops-automation-scheduling-641156) |

> In this challenge, you will automate your toolkit's execution. You will configure recurring tasks and manage error logs to ensure your monitoring and maintenance run without manual intervention.

## Steps

1. Introduction
2. Configure the Crontab *(checked)*
3. Summary

---

## 1. Introduction

In the final phase, **Phase 4: Ops Automation Scheduling**, you will turn your scripts into a self-running system. An automation tool is only effective if it runs reliably without you having to remember to start it.

You will use `cron` to schedule your monitoring and processing tools, ensuring that logs are cleaned and the system is checked around the clock.

**Goals:**

1. **Schedule** the health monitor to run every 5 minutes.
2. **Schedule** the log processor to run once a day.
3. **Capture** errors from the monitor script into a specific log file.

## 2. Configure the Crontab

To achieve true automation, your tools must run without human intervention. You will configure the system's task scheduler to execute your monitoring and maintenance scripts at precise intervals while capturing any error output.

### Tasks

Add two cron jobs: one that runs `/home/labex/ops-toolkit/monitor.sh` every 5 minutes with `stderr` redirected to `/home/labex/ops-toolkit/monitor.err`, and one that runs `/home/labex/ops-toolkit/process_logs.sh` every day at `02:00`.

### Requirements

* The crontab must contain exactly two entries.
* The timing for the monitor must be `*/5 * * * *`.
* The timing for the log processor must be `0 2 * * *`.
* The monitor task must redirect `stderr` (file descriptor 2) to the specified file.

### Examples

Running `crontab -l` after this step should show one line with `*/5 * * * *` for `monitor.sh` and one line with `0 2 * * *` for `process_logs.sh`.

### Hints

<details>
<summary>Hint: Cron Syntax</summary>

Focus on two parts for each line: the time fields and the full script path. Only the monitor job needs `2>` redirection.

</details>

*This step is checked by the lab.*

## 3. Summary

Congratulations! You have completed **Project 3**.

In this project, you have evolved from a manual operator into an automation-first SRE:

1. Managed code professionally with **Git**.
2. Developed intelligent diagnostic tools with **Bash**.
3. Processed complex data with **Awk and Sed**.
4. Ensured operational reliability through **Cron** scheduling.

Your `ops-toolkit` is now the backbone of your server's automated maintenance.

