# What is a kernel panic and how do you investigate one from logs

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-a-kernel-panic-and-how-do-you-investigate-one-from-logs

#### **Interviewer:**

What is a kernel panic?

#### **Himanshu:**

The kernel hits an error it cannot recover from and it just stops everything entirely.

Rather than risk corrupting data even further by continuing to run in a broken state it halts the whole system immediately.

#### **Interviewer:**

How would you investigate one after it happens?

#### **Himanshu:**

Etc var log kern.log or journalctl -k for the kernel ring buffer.

You would look for the actual panic message along with the stack trace right before it happened.

That usually points at what the kernel was doing at the exact moment things went wrong.

#### **Interviewer:**

What if the system crashed so hard that logs never got written to disk?

#### **Himanshu:**

That is a real problem that does happen.

Sometimes the panic happens too fast for logs to flush to disk before the system halts completely.

That is part of why kdump exists. It captures a full memory dump specifically for post crash analysis in exactly that kind of scenario.

#### **Interviewer:**

What are common causes of a kernel panic in practice?

#### **Himanshu:**

Bad hardware is a common one. Failing RAM especially.

A buggy kernel module or driver is another frequent cause.

Less commonly a kernel bug itself though that tends to happen more with newer or less mature drivers.

#### **Interviewer:**

If you suspected failing hardware was causing repeated kernel panics how would you confirm that?

#### **Himanshu:**

Memory testing tools run outside the normal running system are a good first step for suspected bad RAM.

Checking whether the panics correlate with a specific piece of hardware is also useful.

A pattern pointing consistently at one component is a strong hint compared to panics that seem to happen randomly.
