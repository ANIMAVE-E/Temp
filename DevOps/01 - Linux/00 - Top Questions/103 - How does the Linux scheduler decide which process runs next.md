# How does the Linux scheduler decide which process runs next

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-does-the-linux-scheduler-decide-which-process-runs-next

#### **Interviewer:**

How does the Linux scheduler decide which process runs next on a CPU?

#### **Himanshu:**

The default scheduler for normal processes is called CFS the Completely Fair Scheduler.

It tries to give every runnable process a fair share of CPU time over a window rather than strict fixed time slices.

#### **Interviewer:**

What does fair mean in that context?

#### **Himanshu:**

Each process gets a virtual runtime value.

The scheduler always picks whichever runnable process has the smallest virtual runtime so far.

A process that has already run a lot accumulates a higher virtual runtime so it naturally waits longer before it gets picked again.

#### **Interviewer:**

How does nice value factor into this?

#### **Himanshu:**

Nice value changes the weight applied to a process's virtual runtime growth.

A higher nice value means lower priority so its virtual runtime grows faster relative to others.

A lower or negative nice value does the opposite. It grows more slowly so that process gets picked more frequently.

#### **Interviewer:**

Is this the same scheduler used for every kind of workload?

#### **Himanshu:**

No. CFS is specifically for normal non real time processes.

Linux also has real time scheduling classes SCHED_FIFO and SCHED_RR for processes that need much stricter latency guarantees.

- SCHED_FIFO runs a real time process until it blocks or yields with no time slicing at all
- SCHED_RR is similar but adds a fixed time slice between same priority real time processes
- Real time processes always preempt normal CFS processes when runnable

#### **Interviewer:**

Would you ever use real time scheduling in production?

#### **Himanshu:**

Rarely and only for specific latency sensitive workloads. Audio processing or certain industrial control software for example.

For a typical web backend or database CFS with sane nice values is almost always the right choice.

Real time scheduling done carelessly can starve the rest of the system if the real time process never blocks.
