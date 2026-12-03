# What is a watchdog process and why is it used in production

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-a-watchdog-process-and-why-is-it-used-in-production

#### **Interviewer:**

What is a watchdog process?

#### **Himanshu:**

A separate process or sometimes a hardware component that monitors another process or the system as a whole and takes corrective action if something goes wrong.

The simplest form just restarts a crashed or hung process automatically.

#### **Interviewer:**

Can you give some concrete examples of watchdogs at different levels?

#### **Himanshu:**

- Systemd itself acts as a software watchdog restarting a service automatically if it exits unexpectedly
- A hardware watchdog timer resets the entire machine if it stops receiving a periodic heartbeat from the OS
- An application level watchdog that specifically checks whether the app is healthy not just running

#### **Interviewer:**

Why would you need a watchdog specifically checking health rather than just relying on the process still being alive?

#### **Himanshu:**

Because a process can be technically running while still being completely broken. Deadlocked. Stuck waiting on a dependency. Serving errors for every request.

A process still being alive tells you almost nothing useful on its own.

A proper health check based watchdog exercises the service through a real endpoint that checks a real dependency.

#### **Interviewer:**

Is there a risk to being too aggressive with watchdog restarts?

#### **Himanshu:**

Yes if a watchdog restarts a service too eagerly on a transient blip it can make an incident worse.

Restart loops that never let the service fully recover or that mask the real underlying problem by continuously resetting state.

A good watchdog needs a sensible threshold and backoff. A few consecutive failures before acting and increasing delay between attempts.

#### **Interviewer:**

Have you configured a watchdog that ended up hiding a real problem rather than fixing it?

#### **Himanshu:**

Yes a service had a slow memory leak and systemd was configured to restart it automatically whenever it crashed from hitting the memory limit.

That auto restart quietly masked the leak for weeks. The service just kept crashing and restarting every few hours.

We added alerting on restart frequency itself not just on crashes so a service restarting more often than expected gets flagged.
