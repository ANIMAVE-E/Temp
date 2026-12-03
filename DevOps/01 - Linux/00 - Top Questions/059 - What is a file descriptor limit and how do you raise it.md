# What is a file descriptor limit and how do you raise it

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-a-file-descriptor-limit-and-how-do-you-raise-it

#### **Interviewer:**

What is a file descriptor limit and how would you raise it?

#### **Himanshu:**

It is a cap on how many files or sockets a single process can have open at the same time.

The default is often 1024. This is far too low for something like a busy web server handling many concurrent connections.

#### **Interviewer:**

Where would you go to change that?

#### **Himanshu:**

Etc security limits.conf and for a general per user setting.

For a systemd managed service specifically and LimitNOFILE inside the unit file. This overrides the general setting just for that one service.

#### **Interviewer:**

Would raising the limit in limits.conf apply to sessions that are already running?

#### **Himanshu:**

No. Not to already active sessions.

You would need to start a new login shell for a change there to take effect.

For a systemd service specifically and you would need to restart the service after editing its unit file and for the new limit to apply.

#### **Interviewer:**

How would you verify what limit a running process is operating under and right now?

#### **Himanshu:**

Cat /proc/PID/limits.

That shows the actual limits in effect for that specific process and both the soft and hard values. This is the most reliable way to confirm what is really being enforced and rather than assuming based on the config files alone.

#### **Interviewer:**

What would happen to a process if it hit its file descriptor limit while running?

#### **Himanshu:**

New attempts to open a file or socket would fail with a too many open files error.

The process itself would not crash outright just from hitting the limit. But any operation that needed a new descriptor would start failing until something else was closed to free one up.

For a server handling requests and that often shows up as failed connections or failed file operations. This can look confusing if you are not aware the limit is the actual root cause.
