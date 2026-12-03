# What is sampling in distributed tracing and why is it necessary

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-sampling-in-distributed-tracing-and-why-is-it-necessary

#### **Interviewer:**

What is sampling in distributed tracing and why is it necessary?

#### **Himanshu:**

Sampling records only a subset of requests as traces rather than every single one.

It is necessary because recording every request at high traffic volume would be prohibitively expensive to store.

#### **Interviewer:**

What tradeoff does sampling introduce that a team needs to accept?

#### **Himanshu:**

- A rare failure might not get captured if it falls outside the sampled subset
- Investigating a specific request requires that request to have been sampled in the first place
- Lower sample rates save cost but reduce the chance of catching an infrequent issue on trace

#### **Interviewer:**

How would a team decide what sample rate strikes the right balance?

#### **Himanshu:**

Balancing storage cost against how often a rare issue needs a captured trace to diagnose.

A service prone to intermittent failures may warrant a higher sample rate than a stable low risk one.

#### **Interviewer:**

Would you sample every request the same way or vary the rate by request type?

#### **Himanshu:**

Varying it makes sense. Always sampling error responses while sampling successful ones at a lower rate.

That approach keeps storage cost down while still capturing the traces most likely to matter for debugging.

#### **Interviewer:**

Have you tuned a sample rate for a real system and what drove that decision?

#### **Himanshu:**

Yes our default sample rate was too low to reliably catch an intermittent failure we were investigating.

We temporarily raised sampling for the affected service until we captured enough traces to diagnose it.

Afterward we set a permanently higher rate for error traces specifically rather than raising it everywhere.
