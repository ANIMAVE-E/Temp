# How would you design a cost effective logging strategy for a high volume system

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-design-a-cost-effective-logging-strategy-for-a-high-volume-system

#### **Interviewer:**

How would you design a cost effective logging strategy for a high volume system?

#### **Himanshu:**

Combining structured logging with tiered retention and selective sampling of the highest volume log categories.

Reserving full retention for error and audit logs while sampling routine informational logs more aggressively.

#### **Interviewer:**

Why does sampling only the routine logs while keeping every error log make sense as a strategy?

#### **Himanshu:**

- Routine logs are useful in aggregate but rarely need every single instance retained
- Error logs are exactly the data most likely to matter during an investigation
- Sampling the high volume low value category delivers most of the cost savings with the least real risk

#### **Interviewer:**

What would you monitor to confirm this sampling strategy is not quietly hiding a real problem?

#### **Himanshu:**

Tracking the sampled versus total log volume ratio to catch an unexpected shift in what is getting dropped.

A sudden change in that ratio could signal the sampling logic itself needs review.

#### **Interviewer:**

Would you apply the same sampling rate across every service or vary it by service criticality?

#### **Himanshu:**

Varying it makes more sense since a critical service warrants a higher sampling rate than a low stakes internal tool.

Uniform sampling across every service ignores real differences in how much each service's logs matter.

#### **Interviewer:**

Have you designed this kind of tiered logging strategy for a real high volume system?

#### **Himanshu:**

Yes a high traffic service was generating far more log volume than our storage budget could reasonably support.

Sampling routine logs while keeping full retention for errors cut cost dramatically without losing meaningful visibility.

The one time we needed to investigate something in a sampled category we had enough data to still find the pattern.
