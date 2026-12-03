# What is an SLO

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-an-slo

#### **Interviewer:**

What is an SLO?

#### **Himanshu:**

An SLO is a service level objective meaning a target value or range set for one of your SLIs.

If the SLI is latency the SLO might state ninety nine percent of requests should complete under two hundred milliseconds.

#### **Interviewer:**

Why does an SLI need a defined target to become useful for decision making?

#### **Himanshu:**

- A raw metric without a target gives no clear signal for when action is needed
- An SLO turns that metric into a pass or fail condition everyone can align around
- That clear line is what makes an SLO usable for things like release decisions

#### **Interviewer:**

How would you decide where to set an SLO's target rather than picking an arbitrary number?

#### **Himanshu:**

Looking at historical performance and what level of reliability users have come to expect.

An unrealistically strict target creates constant false alarms while a loose one hides real problems entirely.

#### **Interviewer:**

Would you set the same SLO target permanently or revisit it over time?

#### **Himanshu:**

Revisiting it periodically makes sense as the system and its usage patterns evolve.

A target set years ago might no longer reflect what the system or its users need today.

#### **Interviewer:**

Have you adjusted a real SLO target after seeing it consistently fail to reflect reality?

#### **Himanshu:**

Yes an overly strict latency SLO kept triggering false alarms despite users reporting no real complaints.

Reviewing historical data showed the original target had been set without enough evidence behind it.

Adjusting it to a more realistic value stopped the noise while still catching real regressions.
