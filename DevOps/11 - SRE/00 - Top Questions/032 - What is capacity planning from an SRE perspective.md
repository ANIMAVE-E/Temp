# What is capacity planning from an SRE perspective

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-capacity-planning-from-an-sre-perspective

#### **Interviewer:**

What is capacity planning from an SRE perspective?

#### **Himanshu:**

Capacity planning is forecasting future resource needs and ensuring infrastructure scales ahead of actual demand.

From an SRE perspective it directly protects reliability since under provisioned systems fail under real load.

#### **Interviewer:**

Why does capacity planning belong to reliability work rather than being purely a cost management concern?

#### **Himanshu:**

- Insufficient capacity is one of the most common root causes behind major outages
- Reliability targets cannot be met if the underlying infrastructure cannot handle real traffic
- Planning ahead avoids reactive scrambling that itself introduces new operational risk

#### **Interviewer:**

What data sources would you rely on to build a reasonable capacity forecast?

#### **Himanshu:**

Historical traffic growth planned product launches and seasonal patterns specific to that particular service.

Load testing results also help validate whether the forecasted capacity will hold under real conditions.

#### **Interviewer:**

How often would you revisit a capacity plan once it has been built?

#### **Himanshu:**

At minimum quarterly with an earlier review whenever a major product change is expected to shift traffic patterns.

Static plans go stale quickly in a fast growing system so regular revisits are essential.

#### **Interviewer:**

Have you built a capacity plan that prevented a real outage from under provisioned infrastructure?

#### **Himanshu:**

Yes forecasting a seasonal traffic spike let us scale infrastructure weeks ahead of a major sale event.

The event passed without incident while a competitor without similar planning suffered a well publicized outage that same week.

It was a clear demonstration of how much proactive capacity work protects reliability during predictable spikes.
