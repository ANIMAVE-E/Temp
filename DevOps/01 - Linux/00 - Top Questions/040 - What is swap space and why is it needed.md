# What is swap space and why is it needed

*Linux › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-swap-space-and-why-is-it-needed

#### **Interviewer:**

Why does a system need swap space at all?

#### **Himanshu:**

It is disk space used as overflow and once RAM fills up.

Pages that are not being actively used get moved there and freeing up real memory for whatever needs it right now.

#### **Interviewer:**

Is relying on swap heavily a good thing for performance?

#### **Himanshu:**

Not really and no.

Disk is dramatically slower than RAM. So heavy swapping tanks performance noticeably.

Swap is more of a safety net for occasional spikes.

It is not something you want a system leaning on constantly during normal operation.

#### **Interviewer:**

How would you know if swap usage has become a real problem?

#### **Himanshu:**

Watch it over time and rather than looking at one single snapshot.

Occasional small usage during a brief spike is completely fine and expected.

Consistently high and growing swap usage over time means the system needs more RAM and it is not something you can just tune your way around.

#### **Interviewer:**

Is there ever a case where you would deliberately want zero swap configured?

#### **Himanshu:**

Yes. And some setups do exactly that.

Certain latency sensitive workloads and like some real time or database systems and prefer to just fail fast and get OOM killed rather than silently degrading in performance because of heavy swapping.

It depends heavily on the workload though and most general purpose servers still benefit from having at least some swap configured as a safety buffer.

#### **Interviewer:**

How would you decide how much swap space to configure on a new server?

#### **Himanshu:**

It really depends on the workload and how much RAM the machine already has.

A common older rule of thumb was roughly equal to RAM. But that guidance mostly came from a time when total memory sizes were much smaller.

On a modern server with a large amount of RAM and a smaller fixed amount and just enough to absorb occasional spikes and tends to be more practical than trying to match RAM size exactly.
