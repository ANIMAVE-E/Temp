# How would you diagnose a memory leak in a long running process

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-would-you-diagnose-a-memory-leak-in-a-long-running-process

#### **Interviewer:**

A long running process seems to leak memory over days. How would you diagnose it?

#### **Himanshu:**

First I would confirm it is a leak and not just normal growth like caching.

Ps or top over time watching RSS grow steadily with no plateau is the first signal.

#### **Interviewer:**

How would you tell the difference between a leak and something like an expanding cache?

#### **Himanshu:**

A cache usually plateaus once it hits its configured size limit.

A real leak keeps climbing indefinitely with no ceiling until it eventually triggers the OOM killer or crashes the process outright.

Watching the growth trend over a longer window hours or days makes that distinction much clearer than a single snapshot ever could.

#### **Interviewer:**

Once you have confirmed it is a real leak what is your next step?

#### **Himanshu:**

It depends heavily on the language the process is written in.

- For a native binary valgrind or a heap profiler attached to the process
- For something like Node or Python a language specific heap snapshot tool comparing snapshots taken minutes apart
- For Java a heap dump analyzed with a tool like Eclipse MAT

The goal in every case is the same. Find which object type keeps growing and trace it back to the code path that is allocating it without ever freeing it.

#### **Interviewer:**

What if you cannot easily attach a profiler to a live production process?

#### **Himanshu:**

Reproducing it in staging under similar load is the safer path when profiling in production carries risk.

If reproduction is not practical a lower overhead technique like periodic smaps snapshots can at least show which memory region is growing.

Native heap. Memory mapped files. Or something else. Without needing a full profiler attached.

#### **Interviewer:**

Can you describe a real leak you tracked down this way?

#### **Himanshu:**

Yes a background worker process was slowly growing over about three days before eventually getting OOM killed.

A heap snapshot comparison showed a specific event listener array that kept growing.

Listeners were being registered on every job run but never removed once the job finished.

The fix was to explicitly deregister the listener when the job completed. After that the memory usage stayed flat for weeks.
