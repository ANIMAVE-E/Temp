# What is the risk of autoscaling lag during a sudden traffic surge

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-risk-of-autoscaling-lag-during-a-sudden-traffic-surge

#### **Interviewer:**

What is the risk of autoscaling lag during a sudden traffic surge?

#### **Himanshu:**

Autoscaling lag means new capacity arrives too slowly leaving the existing capacity overwhelmed during the gap.

That gap can cause a full outage even though the system was theoretically designed to scale for exactly this kind of surge.

#### **Interviewer:**

Why can a system with properly configured autoscaling still fail during a surge despite that configuration being technically correct?

#### **Himanshu:**

- The configuration might be correct but simply too slow relative to how quickly the surge arrives
- Existing capacity can be overwhelmed and start failing before the new scaled capacity ever comes online
- Correct configuration and sufficiently fast configuration are two entirely different requirements

#### **Interviewer:**

What techniques would help reduce autoscaling lag for a service with truly unpredictable traffic surges?

#### **Himanshu:**

Faster instance startup times more aggressive scaling triggers and a modest standing buffer of pre warmed capacity.

Combining these techniques narrows the dangerous gap between demand arriving and new capacity becoming available.

#### **Interviewer:**

Would you accept some standing idle capacity as insurance against this lag risk even though it costs money?

#### **Himanshu:**

Yes for services with unpredictable surges a modest standing buffer is often a reasonable insurance cost worth paying.

The cost of that buffer is usually far smaller than the cost of an outage caused by scaling lag during a real surge.

#### **Interviewer:**

Have you seen autoscaling lag cause an outage despite the system technically being configured to scale?

#### **Himanshu:**

Yes a sudden traffic surge overwhelmed existing capacity minutes before new scaled instances finally came online.

Adding a standing buffer and faster instance startup afterward closed that gap for future similar surge events.

That incident taught the team that correct configuration alone is not enough without also being fast enough.
