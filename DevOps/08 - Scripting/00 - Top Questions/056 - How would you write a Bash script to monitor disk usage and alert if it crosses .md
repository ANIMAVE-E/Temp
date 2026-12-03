# How would you write a Bash script to monitor disk usage and alert if it crosses a threshold

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-bash-script-to-monitor-disk-usage-and-alert-if-it-crosses-a-threshold

#### **Interviewer:**

How would you write a Bash script to monitor disk usage and alert if it crosses a threshold?

#### **Himanshu:**

Checking disk usage percentage for the relevant filesystem and comparing it against a defined threshold value.

If usage exceeds that threshold the script sends an alert through whatever notification channel the team uses.

#### **Interviewer:**

Why would you check a specific relevant filesystem rather than just checking overall system disk usage broadly?

#### **Himanshu:**

- A critical filesystem like the one holding application data matters more than an unrelated mount point
- Checking everything broadly could trigger noisy alerts for filesystems nobody cares about
- Scoping the check keeps alerts meaningful and focused on what matters operationally

#### **Interviewer:**

Would you alert every single time the threshold is crossed or add some form of alert suppression?

#### **Himanshu:**

Adding suppression matters. Alerting on every single check run would create noisy repeated alerts for the same ongoing issue.

A cooldown period between repeated alerts for the same condition keeps notifications useful rather than overwhelming.

#### **Interviewer:**

How would you schedule this monitoring script to run regularly?

#### **Himanshu:**

Running it through cron at a reasonable interval like every few minutes depending on how urgent disk usage issues are.

The interval should balance catching problems quickly against not running the check so often it becomes unnecessary overhead.

#### **Interviewer:**

Have you built and run this kind of disk usage monitoring script and did it catch a real problem?

#### **Himanshu:**

Yes a scheduled script monitored disk usage on a critical server and alerted once usage crossed eighty five percent.

That alert caught a runaway log file filling up disk space before it caused the service itself to fail.

Without that proactive monitoring the disk would likely have filled up completely and caused a real outage instead.
