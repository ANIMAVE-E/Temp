# How do you set up log rotation with logrotate

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-set-up-log-rotation-with-logrotate

#### **Interviewer:**

How does log rotation work with logrotate?

#### **Himanshu:**

You define a config and usually under etc logrotate.d.

- How often to rotate
- How many old copies to keep
- Whether to compress the rotated files

That config lives per service. So each one can have its own rotation policy.

#### **Interviewer:**

How does that config get triggered?

#### **Himanshu:**

Logrotate runs on a schedule and usually daily through cron.

It checks each config and rotates any log that has hit its configured size or age limit.

That keeps logs from filling up disk over time and without anyone needing to manually clean them up.

#### **Interviewer:**

What happens to the app writing to a log file at the exact moment it gets rotated?

#### **Himanshu:**

That is a common gotcha.

If the app still has the old file handle open and it keeps writing into that now renamed file. Unless it is explicitly told to reopen its log file.

That is exactly why a lot of logrotate configs include a postrotate script. This signals the application to reopen its log file right after rotation happens.

#### **Interviewer:**

What would happen if that signal step gets missed or misconfigured?

#### **Himanshu:**

Logs would keep flowing into the rotated and renamed file.

That is confusing at first and eventually invisible. Since that renamed file is not the active log path anymore. So nobody is looking at it.

Meanwhile the actual current log file just stays empty and making it look like logging stopped entirely.

#### **Interviewer:**

Have you personally run into this exact issue in production?

#### **Himanshu:**

Yes..

A service was configured for rotation. But the postrotate script referenced the wrong process name after someone renamed the service.

Logs silently kept writing into a rotated file that nobody was checking and for almost a week before someone noticed the current log file had gone quiet.

Since then I always verify the postrotate step works and by manually forcing a rotation and confirming new log lines land in the correct file afterward.
