# What is stored in the var directory

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-stored-in-the-var-directory

#### **Interviewer:**

And what about var? What lives there?

#### **Himanshu:**

Var is for data that changes while the system is running.

- Logs and in var log
- Mail queues
- Print spools
- Cache files
- Application state and in var lib

Variable data and basically and hence the name.

#### **Interviewer:**

Why does that directory fill up disk space so often in practice?

#### **Himanshu:**

Logs and mostly.

Without proper rotation configured and log files just grow forever.

It is the first place I check whenever a disk unexpectedly fills up on a server.

A single misbehaving service logging errors in a tight loop can fill a disk within hours if nobody is watching.

#### **Interviewer:**

Is there anything else in var besides logs worth knowing about?

#### **Himanshu:**

Yes. Var lib is a big one.

A lot of services store their actual persistent state there.

Databases often keep their real data files under var lib and not just their logs.

That is the more important thing to back up and not just the logs.

If you lose var lib for a database service and you lose the actual data.

Losing logs is annoying. But rarely catastrophic in comparison.

#### **Interviewer:**

If you had to set up monitoring for a fresh server and what would you watch under var specifically?

#### **Himanshu:**

Disk usage growth under var log would be first on my list.

I would want an alert well before it gets anywhere close to full.

I would also want to know if any single log file is growing unusually fast compared to its normal baseline.

That is often the earliest signal of a service that has started misbehaving and well before anything else notices.
