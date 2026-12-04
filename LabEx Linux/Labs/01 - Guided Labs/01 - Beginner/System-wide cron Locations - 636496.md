# System-wide cron Locations

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 15 min |
| Access | Free |
| Content here | Full |
| In courses | none (skill tree only) |
| Skills | Scheduled Tasks, Directory Listing, Output Redirection, File Viewing |
| Lab page | [https://labex.io/labs/system-wide-cron-locations-636496](https://labex.io/labs/system-wide-cron-locations-636496) |

> In this lab, you will explore the system-wide cron directories in Linux. You will learn how to list the contents of daily and hourly cron directories and understand how they differ from user-specific crontabs.

## Steps

1. Introduction
2. List Contents of /etc/cron.daily *(checked)*
3. List Contents of /etc/cron.hourly *(checked)*
4. Understanding System Execution *(checked)*
5. Summary

---

## 1. Introduction

In addition to writing crontab entries with specific time schedules, Linux provides a simplified mechanism for running tasks on a standard schedule such as hourly, daily, weekly, or monthly.

This is handled through specific system directories:

- `/etc/cron.daily`: Scripts in this directory run once a day.
- `/etc/cron.hourly`: Scripts in this directory run once an hour.
- `/etc/cron.weekly` and `/etc/cron.monthly` function similarly.

Instead of writing complex cron syntax, you can simply place an executable script into one of these directories, and the system will execute it automatically. This is common for built-in maintenance work because it keeps routine system jobs organized and easy to audit.

This is a good example of Linux favoring simple conventions. Rather than storing every maintenance task as a separate custom schedule line, the system can group routine work by frequency and let a helper utility execute the whole directory.

In this lab, you will:

1. **Explore Cron Directories**: Inspect the contents of daily and hourly cron folders.
2. **Identify System Jobs**: Recognize standard maintenance scripts like `logrotate`.
3. **Understand Execution**: Learn how the system tracks and runs these tasks using `/etc/crontab` and `run-parts`.

## 2. List Contents of /etc/cron.daily

First, let's examine the **Daily Cron Directory** (`/etc/cron.daily`).

Scripts placed here are executed once every day, typically in the early morning. This is the standard location for system maintenance tasks like log rotation, database backups, and security updates.

These directories exist because many maintenance tasks do not need an exact minute chosen by a human. "Once per day" is often enough, and the drop-in directory model makes those jobs easier to discover later.

List the contents of this directory:

```bash
ls -l /etc/cron.daily
```

You will likely see standard system utilities such as:

- `logrotate`: Manages and compresses log files.
- `man-db`: Updates the manual page database.
- `apt-compat`: Handles package updates (on Debian/Ubuntu systems).

Let's save this list to a file for reference:

```bash
ls /etc/cron.daily > ~/project/daily_jobs.txt
```

Verify your list:

```bash
cat ~/project/daily_jobs.txt
```

*This step is checked by the lab.*

## 3. List Contents of /etc/cron.hourly

Now let's check the **Hourly Cron Directory** (`/etc/cron.hourly`).

Scripts in this directory run once every hour (e.g., at minute 17 of every hour).

The exact minute is usually defined elsewhere by the system's main cron configuration. The directory itself expresses the frequency category, while `/etc/crontab` defines when that category is triggered.

List the contents:

```bash
ls -l /etc/cron.hourly
```

This directory is often empty on a clean system, as most heavy maintenance is better suited for daily or weekly execution. However, tasks that require frequent updates (like specific monitoring checks) would go here.

Let's record this list as well:

```bash
ls /etc/cron.hourly > ~/project/hourly_jobs.txt
```

View the list:

```bash
cat ~/project/hourly_jobs.txt
```

*This step is checked by the lab.*

## 4. Understanding System Execution

How does the system know to run the scripts in these directories? The logic is defined in the system-wide crontab file.

Let's examine `/etc/crontab`:

```bash
cat /etc/crontab
```

Look for lines similar to this:

```plaintext
17 * * * * root cd / && run-parts --report /etc/cron.hourly
25 6 * * * root test -x /usr/sbin/anacron || ( cd / && run-parts --report /etc/cron.daily )
```

Here is the breakdown:

1. **Direct Cron Jobs**:
    You will see the custom job we added: `*/10 * * * * root echo 'System check' ...`
    This is a standard cron entry that runs a specific command directly.

2. **Directory Execution (`run-parts`)**:
    You will see lines that use a command called `run-parts`.
    - `run-parts` is a utility that executes **all scripts** found inside a specified directory.
    - The line `17 * ... run-parts ... /etc/cron.hourly` tells cron: "At minute 17 of every hour, execute every script inside the `/etc/cron.hourly` folder."

This layered design is worth understanding. Cron does not magically know what `/etc/cron.daily` means. A normal cron entry launches `run-parts`, and `run-parts` then runs the scripts in that directory.

**Key Takeaway**:

- If you need a script to run at a specific custom time (e.g., 2:15 PM), add an entry to your crontab.
- If you just need it to run "once a day" or "once an hour" and don't care about the exact minute, place the script in `/etc/cron.daily` or `/etc/cron.hourly`.

*This step is checked by the lab.*

## 5. Summary

In this lab, you explored the system-wide scheduling mechanism:

1. **Drop-in Directories**: Utilizing `/etc/cron.daily` and `/etc/cron.hourly` for simplified scheduling.
2. **System Maintenance**: Identifying standard scripts that maintain system health.
3. **Run-parts**: Understanding how the main system crontab uses `run-parts` to trigger execution of entire directories.

This structure allows administrators to easily manage routine tasks by organizing scripts into folders rather than managing a massive list of individual crontab entries.

