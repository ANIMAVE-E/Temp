# What is an SLA and how is it different from an SLO

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-an-sla-and-how-is-it-different-from-an-slo

#### **Interviewer:**

What is an SLA and how is it different from an SLO?

#### **Himanshu:**

An SLA is a service level agreement meaning a contractual commitment often with financial consequences for missing it.

An SLO is an internal target while an SLA is the external promise made to a customer or partner.

#### **Interviewer:**

Why would a team typically set their SLO stricter than their public SLA?

#### **Himanshu:**

- Missing an internal SLO gives early warning before ever approaching the SLA threshold
- That buffer gives time to react before a contractual breach happens
- Without that gap a team would only notice a problem once the SLA itself was already broken

#### **Interviewer:**

What would happen operationally if a team set their SLO and SLA at the exact same value?

#### **Himanshu:**

Any dip below target would immediately count as a contractual breach with no room to respond first.

That leaves no early warning buffer and turns every minor incident into a potential financial consequence.

#### **Interviewer:**

Would you ever make your SLO looser than your SLA?

#### **Himanshu:**

No that removes the whole purpose of having an internal target as an early warning system.

The SLO should always sit ahead of the SLA to give the team a real chance to react in time.

#### **Interviewer:**

Have you seen a real SLA breach and did having a stricter internal SLO help avoid it?

#### **Himanshu:**

Yes our internal SLO alert fired well before performance ever approached the contractual SLA threshold.

That early alert gave the team time to fix the underlying issue before it became a real breach.

Without that buffer we likely would have crossed the SLA before anyone even noticed the problem.
