# How do you kill a process in Linux

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-kill-a-process-in-linux

#### **Interviewer:**

How would you kill a process?

#### **Himanshu:**

Find the PID first and with ps or pgrep.

Then run kill PID.

That sends a termination signal and lets the process clean up before it exits.

#### **Interviewer:**

What if it does not respond to that?

#### **Himanshu:**

Kill -9 PID.

That is SIGKILL and the process cannot ignore it or catch it in any way.

The kernel just ends it immediately and with no cleanup at all.

#### **Interviewer:**

Why not just always use kill -9. If it works faster anyway?

#### **Himanshu:**

Because it skips any cleanup the app was in the middle of doing.

- Open files may not get closed properly
- Database writes may be left half finished
- Network connections get dropped abruptly

I only reach for -9 when the normal kill is not working.

#### **Interviewer:**

Is there a way to kill a process by name instead of by PID?

#### **Himanshu:**

Yes. Pkill processname or killall processname both work.

That is handy when multiple instances of something are running and you want to kill all of them at once instead of finding each PID individually.

Just be careful with the name matching though and a name that is too generic can accidentally match and kill something you did not intend to touch.

#### **Interviewer:**

Have you ever seen kill -9 cause a real problem in production?

#### **Himanshu:**

Yes..

I once saw a database process forcibly killed with -9 during a debugging session that was meant to just restart it.

Because it was mid write when it got killed and the database came back up in an inconsistent state on the next start and needed a recovery process to fix.

A normal kill would have let it flush and shut down cleanly first.

That incident is exactly why I am careful about reaching for -9 as a first option now and especially against anything stateful.
