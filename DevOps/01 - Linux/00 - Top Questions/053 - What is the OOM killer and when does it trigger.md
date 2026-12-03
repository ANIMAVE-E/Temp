# What is the OOM killer and when does it trigger

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-oom-killer-and-when-does-it-trigger

#### **Interviewer:**

What is the OOM killer?

#### **Himanshu:**

When the system runs out of memory and swap included and the kernel has to kill something in order to survive.

That mechanism is the OOM killer and out of memory killer.

#### **Interviewer:**

How does it pick what to kill?

#### **Himanshu:**

It scores every process and mostly based on how much memory it is using.

Then it kills whichever process has the worst score and the biggest offender.

#### **Interviewer:**

Is that always the right process to kill though?

#### **Himanshu:**

Not always and no.

It might kill something important simply because it happened to be using a lot of memory and even if it was not the root cause of the memory pressure.

That unpredictability is exactly why memory limits on individual services matter so much. So the whole box never gets pushed into that situation in the first place.

#### **Interviewer:**

How would you confirm the OOM killer fired and after the fact?

#### **Himanshu:**

Dmesg or journalctl -k and both show the kernel ring buffer.

You would look for a line explicitly mentioning Out of memory and killed process and along with the process ID and name that got terminated.

That confirms it definitively and rather than just guessing based on a process mysteriously disappearing.

#### **Interviewer:**

Can you set a preference so the OOM killer avoids killing a specific critical process?

#### **Himanshu:**

Yes..

Each process has an oom_score_adj value you can set. This biases the kernel's scoring either toward or away from killing it.

Setting it very negative makes that process much less likely to be picked.

It is a useful tool. But it does not eliminate memory pressure and it only shifts which process gets sacrificed if things get bad enough.
