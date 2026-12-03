# What is a Proximity Placement Group and when would you use one

*Azure › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-proximity-placement-group-and-when-would-you-use-one

#### **Interviewer:**

What is a Proximity Placement Group and when would you use one?

#### **Himanshu:**

A Proximity Placement Group forces VMs to be physically located close together to minimize network latency between them.

You would use one when a workload has extremely latency sensitive communication between its component VMs like a tightly coupled distributed application.

#### **Interviewer:**

Why would VMs physically located close together provide meaningfully lower latency than a normal Azure deployment already offers?

#### **Himanshu:**

- Normal Azure placement can spread VMs across a wider physical area within a data center by default
- A Proximity Placement Group forces them into a tighter physical footprint minimizing network hop distance
- That reduced physical distance directly translates into lower and more consistent inter VM latency

#### **Interviewer:**

What tradeoff comes with using a Proximity Placement Group compared to letting Azure place VMs normally?

#### **Himanshu:**

Forcing tight physical placement can sometimes limit available VM sizes or capacity in that specific constrained physical location.

That constraint means Proximity Placement Groups should be reserved for cases where the latency benefit truly justifies the tradeoff.

#### **Interviewer:**

Would you use a Proximity Placement Group for a typical web application without any extreme latency sensitivity between components?

#### **Himanshu:**

No a typical web application rarely needs this level of latency optimization and the added placement constraint provides little real benefit.

Reserve it specifically for workloads where inter VM latency is a proven measurable bottleneck worth solving this way.

#### **Interviewer:**

Have you used a Proximity Placement Group to solve a real latency sensitive workload's performance problem?

#### **Himanshu:**

Yes a high frequency trading style application needed the tightest possible latency between its tightly coupled component VMs.

Using a Proximity Placement Group measurably reduced inter VM latency and directly improved that application's core performance metric.

It was a specialized tool applied specifically to a workload where that level of latency optimization truly mattered.
