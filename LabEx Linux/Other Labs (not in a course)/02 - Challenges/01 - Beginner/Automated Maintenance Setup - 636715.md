# Automated Maintenance Setup

| | |
|---|---|
| Type | Challenge |
| Level | Beginner |
| Time | 20 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Scheduled Tasks, Output Redirection, Script Execution, Time Synchronization, Permission Modification, Terminal File Editing, Filesystem Paths, Standard Streams, File Creation, Terminal Sessions |
| Lab page | [https://labex.io/labs/automated-maintenance-setup-636715](https://labex.io/labs/automated-maintenance-setup-636715) |

> Challenge: Implement a complete automated maintenance workflow using cron and At to manage scheduled tasks and one-time jobs.

## Steps

1. Introduction
2. Create the Maintenance Script *(checked)*
3. Schedule the Daily Job *(checked)*
4. Capture Errors *(checked)*
5. Schedule a One-Time Task *(checked)*
6. Summary

---

## 1. Introduction

Automating system maintenance is a core responsibility in Linux administration. It ensures that critical tasks such as backups, log rotation, and cleaning of temporary files occur reliably without manual intervention.

In this challenge, you will implement an automated maintenance workflow. You will:

1. **Create a Maintenance Script**: Write a script to perform a routine task.
2. **Schedule a Recurring Job**: Configure `cron` to execute the script daily.
3. **Implement Error Logging**: Configure output redirection to capture potential failures.
4. **Schedule a One-Time Task**: Use the `at` command to queue a non-recurring job.

This challenge verifies your proficiency with the `crontab` and `at` utilities.

## 2. Create the Maintenance Script

Before scheduling, you must create the script that will be executed.

### Tasks

1. Create a script named `maintenance.sh` in the `/home/labex/project` directory.
2. The script should append the current date and time to a log file.
   - Command logic: `date >> /home/labex/project/maintenance.log`
3. Make the script **executable**.

### Requirements

- **File Path**: `/home/labex/project/maintenance.sh`
- **Content**: Must include the `date` command redirecting to the specified log.
- **Permissions**: The file must have execute permissions (`+x`).
- The script must append to `/home/labex/project/maintenance.log`, not overwrite it.

### Examples

The script can be very small. Its core command should append the current date and time to the maintenance log.

### Hints

<details>
<summary>How to make a script executable?</summary>

Use the `chmod` command:

```bash
chmod +x /home/labex/project/maintenance.sh
```

</details>

*This step is checked by the lab.*

## 3. Schedule the Daily Job

Now you need to schedule the script to run automatically.

### Tasks

1. Open your **user crontab**.
2. Schedule the `/home/labex/project/maintenance.sh` script to run at **02:30 AM** every day.

### Requirements

- Use `crontab -e` to edit.
- **Schedule**: Minute `30`, Hour `02`, and wildcards `*` for day, month, and weekday.
- **Command**: Use the **absolute path** to the script.
- Add exactly one daily entry for `/home/labex/project/maintenance.sh` at `02:30`.

### Examples

The time fields for a daily job at 02:30 should look like:

```plaintext
30 02 * * *
```

### Hints

<details>
<summary>Cron Syntax Refresher</summary>

Format: `m h dom mon dow command`

```bash
30 02 * * * /path/to/command
```

</details>

*This step is checked by the lab.*

## 4. Capture Errors

To ensure visibility of any failures during execution, you must capture the standard error stream.

### Tasks

1. Modify your existing crontab entry.
2. Redirect **Standard Error (stderr)** to `/home/labex/project/error.log`.
3. Use the append mode (`>>`) to preserve previous error logs.

### Requirements

- Update the existing entry for `02:30`.
- Add `2>>` redirection pointing to the error log file.
- Preserve the standard execution of the script.
- Keep the original script path in the cron entry and append the error redirection at the end of that same line.

### Examples

The updated cron line should still start with the same schedule and script path, but now end with an appended `stderr` redirection.

### Hints

<details>
<summary>Redirection Syntax</summary>

Append `2>> /path/to/logfile` to the end of your cron command line.

File descriptor `2` represents Standard Error.

</details>

*This step is checked by the lab.*

## 5. Schedule a One-Time Task

Finally, schedule a non-recurring task to verify the `at` utility.

### Tasks

1. Use the `at` command to schedule a job.
2. Set the job to run **in 1 hour** from now.
3. The job should simply create a marker file:
   - Command: `touch /home/labex/project/one_time_task_queued`

### Requirements

- Use `at now + 1 hour`.
- The queued command must be exactly `touch /home/labex/project/one_time_task_queued`.

### Examples

After queuing the job, `atq` should show one scheduled task waiting to run.

### Hints

<details>
<summary>Using 'at'</summary>

1. Type `at now + 1 hour` and press Enter.
2. Type the command `touch ...`.
3. Press **Ctrl+D** to save and exit.

</details>

*This step is checked by the lab.*

## 6. Summary

You have successfully implemented a robust scheduling system.

In this challenge, you demonstrated:

1. **Script Preparation**: Creating executable scripts for automation.
2. **Recurring Schedules**: Using `crontab` for precise daily execution.
3. **Error Handling**: Redirecting error streams (`2>>`) to ensure visibility of failures.
4. **Ad-hoc Scheduling**: Using `at` for one-time future tasks.

These are essential skills for any Linux, DevOps, or Site Reliability Engineer.

