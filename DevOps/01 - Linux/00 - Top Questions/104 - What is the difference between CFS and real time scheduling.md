# What is the difference between CFS and real time scheduling

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-cfs-and-real-time-scheduling

#### **Interviewer:**

What is the core difference between CFS and real time scheduling in Linux?

#### **Himanshu:**

CFS optimizes for fairness across many processes over time.

Real time scheduling optimizes for predictable latency for a specific process even at the cost of fairness to everyone else.

#### **Interviewer:**

Can you walk through how each one behaves when multiple processes are runnable?

#### **Himanshu:**

Under CFS every runnable process gets a turn based on virtual runtime. No single process can hog the CPU indefinitely.

Under SCHED_FIFO a real time process keeps running until it voluntarily blocks yields or a higher priority real time process becomes runnable.

It will not be interrupted by CFS processes at all no matter how long it runs.

#### **Interviewer:**

What happens to normal processes while a real time process is running under SCHED_FIFO?

#### **Himanshu:**

They simply wait.

If that real time process never blocks normal processes can be starved of CPU time entirely.

This is exactly why real time priorities have to be assigned carefully. A badly written real time process can effectively freeze the rest of the system.

#### **Interviewer:**

How does SCHED_RR differ from SCHED_FIFO then?

#### **Himanshu:**

SCHED_RR adds round robin time slicing among real time processes of the same priority.

So instead of one process running forever same priority real time processes take turns in fixed size slices.

It still preempts all normal CFS processes the same way SCHED_FIFO does though.

#### **Interviewer:**

In practice when have you had to reach for real time scheduling?

#### **Himanshu:**

Honestly almost never for typical backend infrastructure work.

The one case I have seen it matter was a low latency data capture process that could not tolerate being descheduled mid read.

Even there it was applied narrowly to just that one process not system wide.

For nearly everything else CFS with well chosen nice values and cgroup limits handles fairness well enough.
