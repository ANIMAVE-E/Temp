# What is the difference between reliability and resilience

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-reliability-and-resilience

#### **Interviewer:**

What is the difference between reliability and resilience?

#### **Himanshu:**

Reliability measures how consistently a system works correctly while resilience measures how well it recovers from disruption.

A reliable system rarely fails while a resilient system handles failure gracefully when it inevitably does happen.

#### **Interviewer:**

Why does a team need both qualities rather than optimizing purely for one or the other?

#### **Himanshu:**

- Even a highly reliable system will eventually face an unexpected failure at some point
- A resilient system without underlying reliability still fails far too often to be trustworthy
- Together they cover both preventing failure and handling it well when prevention is not enough

#### **Interviewer:**

Could you give an example of a system that is reliable but not particularly resilient?

#### **Himanshu:**

A system that almost never fails but has no fallback plan and collapses completely the one time it does.

It looks great on a dashboard most of the time but that one rare failure becomes disproportionately damaging.

#### **Interviewer:**

How would you measure resilience separately from the standard reliability metrics a team already tracks?

#### **Himanshu:**

Chaos experiments and game days are good ways to directly test resilience rather than inferring it from uptime alone.

Recovery time and blast radius during those exercises give a more direct signal of true resilience.

#### **Interviewer:**

Have you worked on a system that was reliable on paper but turned out not to be resilient in practice?

#### **Himanshu:**

Yes a service had excellent uptime numbers for years but had never been tested against a real dependency failure.

When that dependency finally did fail the service had no fallback and went down completely for the first time ever.

That gap between paper reliability and real resilience is exactly why testing failure paths matters so much.
