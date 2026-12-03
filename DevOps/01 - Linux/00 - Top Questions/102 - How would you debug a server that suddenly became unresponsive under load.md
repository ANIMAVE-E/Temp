# How would you debug a server that suddenly became unresponsive under load

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-would-you-debug-a-server-that-suddenly-became-unresponsive-under-load

#### **Interviewer:**

A server suddenly becomes unresponsive under load. What is your process?

#### **Himanshu:**

If SSH still works check load average and top first.

See whether it is CPU memory or disk that is maxed out.

#### **Interviewer:**

What if SSH itself is unresponsive?

#### **Himanshu:**

That usually points at something more severe.

Resource exhaustion bad enough that the kernel itself is struggling to schedule anything SSH included.

Console access if available becomes the fallback at that point since a remote SSH session may simply never respond.

#### **Interviewer:**

What would you check first once you manage to get in?

#### **Himanshu:**

Dmesg first.

Sometimes the OOM killer already fired and that is the real story right there in the kernel log.

Top right after that to see the current state even if the actual crisis has already passed by the time you get access.

#### **Interviewer:**

How would you prevent this exact situation from happening again?

#### **Himanshu:**

Set proper resource limits so one single runaway process cannot take the entire box down with it.

Also make sure alerting fires well before things get this bad not only after the server has already become unresponsive.

Ideally you want to know about a resource problem while it is still developing not discover it only once the server has stopped responding entirely.

#### **Interviewer:**

Have you dealt with a real incident like this before and what was the actual root cause?

#### **Himanshu:**

Yes one that stands out was a memory leak in a long running background worker.

It ran fine for days then very slowly consumed more and more memory until it finally pushed the whole box into heavy swapping.

That made everything including SSH painfully slow to respond.

Since then I pay much closer attention to memory trends over time not just a single point in time snapshot.
