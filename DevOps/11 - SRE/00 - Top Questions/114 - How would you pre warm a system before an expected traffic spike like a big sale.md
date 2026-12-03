# How would you pre warm a system before an expected traffic spike like a big sale event

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-pre-warm-a-system-before-an-expected-traffic-spike-like-a-big-sale-event

#### **Interviewer:**

How would you pre warm a system before an expected traffic spike like a big sale event?

#### **Himanshu:**

Scale up capacity ahead of the event manually rather than waiting for reactive autoscaling to catch up during the actual surge.

Warm up caches and establish connection pools in advance so the system starts the event already primed rather than cold.

#### **Interviewer:**

Why is manual pre scaling preferable to trusting reactive autoscaling for a known upcoming event like a scheduled sale?

#### **Himanshu:**

- A known future spike removes the uncertainty that autoscaling is designed to react to
- Reactive scaling always carries some lag which is unnecessary risk for a predictable event
- Pre scaling ahead of time guarantees capacity is ready the instant the spike begins

#### **Interviewer:**

What would happen if a system relied purely on reactive autoscaling for a predictable event like this instead?

#### **Himanshu:**

The initial minutes of the spike could overwhelm existing capacity before autoscaling has time to fully catch up.

For a high visibility event like a major sale that early degradation could be especially costly and visible to customers.

#### **Interviewer:**

How far in advance would you typically start the pre warming process before a major expected traffic event?

#### **Himanshu:**

Enough lead time for caches to fully populate and new capacity to stabilize which often means several hours beforehand.

The exact timing depends on how long the system's caches and connections typically take to reach a steady healthy state.

#### **Interviewer:**

Have you pre warmed a system for a major sale event and seen it handle the resulting spike smoothly as a result?

#### **Himanshu:**

Yes pre scaling and cache warming ahead of a major sale kept the platform stable through a traffic spike far above normal levels.

A prior sale without pre warming had suffered a brief slowdown during the very first minutes of that earlier event.

The contrast between those two events made a clear case for pre warming becoming standard practice before every major sale.
