# How would you identify a hidden dependency that could cause a cascading outage

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-identify-a-hidden-dependency-that-could-cause-a-cascading-outage

#### **Interviewer:**

How would you identify a hidden dependency that could cause a cascading outage?

#### **Himanshu:**

Trace real production traffic rather than relying only on documented architecture diagrams which often go stale.

Chaos experiments that deliberately fail a component also reveal hidden dependents that documentation never captured.

#### **Interviewer:**

Why does relying purely on documentation tend to miss these hidden dependencies so consistently?

#### **Himanshu:**

- Documentation is written once and rarely updated as the system evolves over time
- Engineers add new dependencies quickly without always updating the diagram to match
- Real traffic data reflects the current system while documentation reflects a past snapshot

#### **Interviewer:**

What tools would help automatically surface hidden dependencies from real production traffic?

#### **Himanshu:**

Distributed tracing systems and service mesh telemetry both reveal real call patterns between services.

Those tools build a far more accurate picture than any manually maintained architecture document ever could.

#### **Interviewer:**

Would you say hidden dependencies are more common in older systems or newer ones?

#### **Himanshu:**

Older systems tend to accumulate more since years of incremental changes rarely get fully documented along the way.

Newer systems benefit from starting with better tracing tooling built in from the very beginning.

#### **Interviewer:**

Have you discovered a hidden dependency that could have caused a serious cascading outage if left unnoticed?

#### **Himanshu:**

Yes tracing revealed an internal reporting job was quietly hitting the same production database as customer facing traffic.

A heavy reporting query nearly caused a real outage before we isolated that hidden dependency onto separate infrastructure.

Finding it through tracing rather than during an actual incident saved the team from what would have been a painful outage.
