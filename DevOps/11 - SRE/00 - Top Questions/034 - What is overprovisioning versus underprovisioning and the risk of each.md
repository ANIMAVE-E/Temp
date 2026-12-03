# What is overprovisioning versus underprovisioning and the risk of each

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-overprovisioning-versus-underprovisioning-and-the-risk-of-each

#### **Interviewer:**

What is overprovisioning versus underprovisioning and the risk of each?

#### **Himanshu:**

Overprovisioning means running more capacity than needed while underprovisioning means running less than needed.

Overprovisioning wastes money while underprovisioning risks outages when real demand exceeds available capacity.

#### **Interviewer:**

Why do teams often lean toward overprovisioning even knowing it wastes money?

#### **Himanshu:**

- The visible cost of wasted spend is easier to tolerate than the visible cost of a public outage
- Outage risk feels more urgent and personal to an engineer than a line item on a budget report
- Without good forecasting tools teams default to a safety margin that is often larger than necessary

#### **Interviewer:**

How would you find the right balance between these two risks for a given service?

#### **Himanshu:**

Use real load testing and historical data to set a margin that covers realistic spikes without excessive waste.

Autoscaling also helps by letting capacity flex with real demand instead of committing to a fixed static buffer.

#### **Interviewer:**

Would you accept some overprovisioning as a reasonable tradeoff for a critical revenue generating service?

#### **Himanshu:**

Yes for critical paths a deliberate safety margin is often worth the extra cost given the downside of an outage.

The key is making that tradeoff a conscious decision rather than an accidental result of poor forecasting.

#### **Interviewer:**

Have you seen underprovisioning cause a real outage that could have been avoided with better planning?

#### **Himanshu:**

Yes a service scaled to handle expected traffic but a marketing campaign drove far more demand than anyone forecasted.

The resulting outage cost more in lost revenue and reputation than the extra capacity would have cost for months.

That incident is a big reason I now push for closer collaboration between marketing and capacity planning teams.
