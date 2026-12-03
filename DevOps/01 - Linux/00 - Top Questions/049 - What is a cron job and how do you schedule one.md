# What is a cron job and how do you schedule one

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-a-cron-job-and-how-do-you-schedule-one

#### **Interviewer:**

What is a cron job?

#### **Himanshu:**

A scheduled task that runs automatically at set times.

- Backups
- Cleanup scripts
- Report generation

That kind of recurring and predictable work is exactly what cron is built for.

#### **Interviewer:**

How do you schedule one?

#### **Himanshu:**

Crontab -e opens your personal crontab file.

Each line has five time fields and followed by the actual command to run.

Something like 0 2 * * * would mean run every day at 2 AM.

#### **Interviewer:**

What if a scheduled job overlaps with a previous run that has not finished yet?

#### **Himanshu:**

Cron does not check for that on its own and it just starts a new run regardless.

For anything that could potentially run long and I would add a lock file check at the very start of the script and to prevent two instances from overlapping and stepping on each other.

#### **Interviewer:**

How would you get notified if a cron job fails?

#### **Himanshu:**

By default and cron emails any output to the user. But that is often not configured properly on most servers.

A better approach is having the script itself alert somewhere directly or explicitly checking exit codes and logging failures in a way that feeds into monitoring.

Relying on the default mail behavior alone tends to mean failures go unnoticed for a long time.

#### **Interviewer:**

What is a common mistake people make when writing a cron job?

#### **Himanshu:**

Assuming the environment inside cron matches their normal interactive shell.

Cron runs with a much more limited environment and often a stripped down PATH and no aliases and none of the customizations from a normal login shell.

A script that works fine when run manually can fail silently under cron for exactly this reason. This is why I always use full absolute paths for commands inside anything scheduled through cron.
