# How would you know a system is approaching its capacity limit before users notice

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-know-a-system-is-approaching-its-capacity-limit-before-users-notice

#### **Interviewer:**

How would you know a system is approaching its capacity limit before users notice?

#### **Himanshu:**

Watch leading indicators like saturation and queue depth rather than waiting for user facing latency to degrade first.

Those leading signals typically move well before the lagging symptoms users would eventually start to experience directly.

#### **Interviewer:**

Why do leading indicators like saturation tend to move earlier than the lagging symptoms users eventually experience?

#### **Himanshu:**

- Queues and backlogs build up internally before that pressure translates into visible user facing delay
- By the time users notice slowness the underlying resource pressure has often already existed for some time
- Watching the earlier internal signal buys valuable time to react before user impact becomes visible

#### **Interviewer:**

What thresholds would you set on these leading indicators to trigger a proactive response before users are affected?

#### **Himanshu:**

Base thresholds on historical data showing where saturation levels have previously preceded real user facing degradation.

That historical grounding avoids setting an arbitrary threshold disconnected from what predicts trouble in practice.

#### **Interviewer:**

Would you automate a response to these leading indicators or always rely on a human to review and react?

#### **Himanshu:**

Automate the response where possible such as triggering autoscaling since speed matters more than human deliberation here.

A human review step can still exist for edge cases automation is not yet confident enough to handle alone.

#### **Interviewer:**

Have you caught a system approaching its capacity limit through leading indicators before users experienced any real impact?

#### **Himanshu:**

Yes rising queue depth on a checkout service triggered proactive scaling well before latency ever became noticeable to customers.

Without that leading signal the same underlying pressure would likely have caused a visible slowdown during peak traffic.

That save is exactly why I always push teams to build monitoring around leading rather than only lagging indicators.
