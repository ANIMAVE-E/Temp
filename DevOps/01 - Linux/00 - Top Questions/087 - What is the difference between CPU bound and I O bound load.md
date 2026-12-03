# What is the difference between CPU bound and I O bound load

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-cpu-bound-and-i-o-bound-load

#### **Interviewer:**

What is the difference between CPU bound and I O bound load?

#### **Himanshu:**

CPU bound means the process is crunching numbers and doing real computation and the CPU itself is the bottleneck holding it back.

I O bound means it is mostly waiting.

- Waiting on disk
- Waiting on network
- Waiting on a database

The CPU is often mostly idle in that case and just sitting there while the process waits for a response.

#### **Interviewer:**

How would you tell which one you are dealing with in a real situation?

#### **Himanshu:**

Check CPU usage alongside load average together and not just one alone.

High load average paired with low actual CPU usage usually points at I O bound and processes waiting rather than computing.

High load average paired with high CPU usage across most cores points more clearly at CPU bound work.

#### **Interviewer:**

Would the fix for a CPU bound problem look different from the fix for an I O bound one?

#### **Himanshu:**

Yes. Quite different.

CPU bound usually means you need more CPU and faster CPU or more efficient code that does less unnecessary computation.

I O bound usually means you need faster storage and better caching or reducing the number of round trips a process makes to disk and network or a database.

Throwing more CPU at a I O bound problem generally does not help much at all. Since the CPU was never the constraint.

#### **Interviewer:**

How would strace help you figure out which one you are dealing with?

#### **Himanshu:**

If strace shows the process is constantly stuck inside system calls and waiting on reads or network operations and that strongly points at I O bound behavior.

If it barely makes any system calls at all. But CPU usage stays consistently high and that points more toward CPU bound computation happening inside the application code itself.
