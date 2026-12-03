# What is the difference between an SLI and a raw metric

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-an-sli-and-a-raw-metric

#### **Interviewer:**

What is the difference between an SLI and a raw metric?

#### **Himanshu:**

A raw metric is any number a system emits while an SLI is a specific metric chosen because it reflects user experience.

Every SLI starts as a raw metric but not every raw metric qualifies to become an SLI.

#### **Interviewer:**

What makes a raw metric worthy of being promoted to an SLI rather than staying a background number?

#### **Himanshu:**

- It must correlate with something users notice when it degrades
- It should be measurable consistently over time without gaps or noise
- Teams should be willing to set a target and be held accountable to it

#### **Interviewer:**

Could you give an example of a raw metric that never becomes an SLI in most systems?

#### **Himanshu:**

Something like garbage collection pause count on a single node rarely qualifies since users never see that number directly.

It might inform debugging but it fails the test of directly reflecting a user visible outcome.

#### **Interviewer:**

Would you say collecting too many raw metrics as candidate SLIs creates its own problem?

#### **Himanshu:**

Yes teams that track dozens of SLIs end up diluting focus and nobody watches all of them closely.

Picking a small handful that truly matter keeps the signal sharp and the response to degradation fast.

#### **Interviewer:**

Have you seen a team confuse a raw metric for a true SLI and suffer for it?

#### **Himanshu:**

Yes a team tracked request count as an SLI when what mattered was the failure rate within that request volume.

Traffic dropped during an outage which made the raw metric look calm while users were failing to even reach the service.

Replacing it with a proper success ratio metric gave a far more honest signal during the next incident.
