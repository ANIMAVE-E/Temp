# System Health Monitor Script

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 25 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Script Execution, Conditional Branching, Command Substitution, Disk Usage Analysis, Service Control, Process Inspection, Permission Modification |
| Lab page | [https://labex.io/labs/system-health-monitor-script-641157](https://labex.io/labs/system-health-monitor-script-641157) |

> In this challenge, you will develop a robust shell script to monitor critical system metrics. You will use conditional logic to detect disk pressure and service outages, providing actionable alerts.

## Steps

1. Introduction
2. Develop the Monitor Script *(checked)*
3. Summary

---

## 1. Introduction

In **Phase 2: System Health Monitor Script**, you will build the first tool in your kit: `monitor.sh`.

Manually checking disk space and service status is slow and prone to error. Your script will automate these checks and provide clear, formatted output to alert you of any issues.

**Goals:**

1. **Check Disk Usage**: Print the current disk usage percentage of the root partition.
2. **Verify Service Status**: Check if the Nginx service is active.
3. **Implement Formatting**: Use timestamps and (optionally) colors for better readability.

## 2. Develop the Monitor Script

You will build the core of your diagnostic toolkit. You need to write a script that can autonomously query the root partition's capacity and the status of the Nginx service, presenting the results with clear timestamps.

### Tasks

Create `/home/labex/ops-toolkit/monitor.sh` so it reports the root filesystem usage, checks whether Nginx is running, prefixes each output line with a timestamp, and is executable.

### Requirements

- The script must be at `/home/labex/ops-toolkit/monitor.sh`.
- The script must be executable.
- The script must use `systemctl` or `pgrep` for service checks.
- The script must use `df` for disk checks.

### Examples

One output line from the script should look like `2026-01-29 12:34:56 [INFO] Disk usage: 15%`. If Nginx is down, another line should report that error with the same timestamp format.

### Hints

<details>
<summary>Hint: Disk and Service checks</summary>

Use one command to read the root filesystem usage from `df`, and another command to test whether the Nginx service is active before deciding whether to print the error line.

</details>

*This step is checked by the lab.*

## 3. Summary

Phase 2 complete! You have:

1. Created a dynamic monitoring tool using Bash scripting.
2. Applied command substitution (`$()`) to capture system state.
3. Implemented conditional logic to handle various system health scenarios.

