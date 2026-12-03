# What is the difference between SIGTERM and SIGKILL

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-sigterm-and-sigkill

#### **Interviewer:**

SIGTERM versus SIGKILL and what is the real difference?

#### **Himanshu:**

SIGTERM is a polite request.

The process can catch it and close files and save state and then exit on its own terms.

SIGKILL is not a request at all.

The kernel kills the process immediately and with no chance to clean up anything.

#### **Interviewer:**

How would you use both together in something like a deployment script?

#### **Himanshu:**

Send SIGTERM first and then wait a few seconds.

If the process is still running after that grace period and send SIGKILL as a fallback.

That gives the application a real chance to shut down cleanly. But still guarantees it eventually stops and one way or another.

#### **Interviewer:**

Can a process ignore SIGTERM if it wants to?

#### **Himanshu:**

Yes. It can.

A process can install a signal handler for SIGTERM and choose to do something custom or even ignore it entirely.

SIGKILL cannot be caught and ignored or handled in any way and that is exactly why it is the guaranteed last resort.

#### **Interviewer:**

Why does Docker specifically care so much about this distinction?

#### **Himanshu:**

Because docker stop follows exactly this same pattern.

It sends SIGTERM to the container's main process and waits for a configurable grace period and usually ten seconds by default and only sends SIGKILL if the container has not stopped by then.

If your application does not handle SIGTERM properly and every single container stop ends up hitting that forced SIGKILL timeout. This slows down deploys and can cause dropped requests along the way.
