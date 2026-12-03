# What is backpressure and why does a system need it

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-backpressure-and-why-does-a-system-need-it

#### **Interviewer:**

What is backpressure and why does a system need it?

#### **Himanshu:**

Backpressure is a mechanism where a system signals upstream producers to slow down when it cannot keep up.

A system needs it because without any signal an overwhelmed component just keeps accepting work until it collapses.

#### **Interviewer:**

Why is an explicit slow down signal better than simply letting the overwhelmed component queue everything internally?

#### **Himanshu:**

- Unbounded internal queues eventually exhaust memory and crash the component entirely
- A slow down signal lets the producer adapt instead of blindly sending more work
- Explicit backpressure keeps the whole pipeline stable rather than just delaying the eventual failure

#### **Interviewer:**

What would a concrete implementation of backpressure look like in a message queue system?

#### **Himanshu:**

A consumer that pulls messages at its own pace rather than having messages pushed onto it faster than it can process.

Bounded queue sizes that reject or pause new writes once a threshold is reached also implement backpressure.

#### **Interviewer:**

Is backpressure only relevant for message queues or does it apply more broadly across a system?

#### **Himanshu:**

It applies broadly anywhere one component produces work faster than another can consume it.

APIs with rate limiting and TCP flow control are both other common forms of the same underlying idea.

#### **Interviewer:**

Have you added backpressure to a system that was previously collapsing under unbounded load?

#### **Himanshu:**

Yes a processing pipeline had no limit on queued work and would crash whenever upstream traffic spiked suddenly.

Adding a bounded queue with backpressure to the upstream producer kept the pipeline stable through the same spikes afterward.

That change turned a recurring crash into a predictable and manageable slowdown instead.
