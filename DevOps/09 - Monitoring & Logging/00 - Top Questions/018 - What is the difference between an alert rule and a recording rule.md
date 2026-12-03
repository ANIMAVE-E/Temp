# What is the difference between an alert rule and a recording rule

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-an-alert-rule-and-a-recording-rule

#### **Interviewer:**

What is the actual difference between an alert rule and a recording rule?

#### **Himanshu:**

An alert rule evaluates a condition and fires a notification when that condition becomes true.

A recording rule precomputes and stores a new derived metric rather than triggering any notification.

#### **Interviewer:**

Why would you want to precompute a metric with a recording rule rather than calculating it fresh every time?

#### **Himanshu:**

- A complex query run repeatedly across many dashboards wastes actual computation time
- Precomputing once and storing the result speeds up every dashboard using it
- That efficiency matters more as query complexity and dashboard usage grows

#### **Interviewer:**

Would you use a recording rule to feed into an alert rule rather than having the alert rule query raw data directly?

#### **Himanshu:**

Yes for a complex alert condition using a recording rule as the input keeps the alert evaluation itself simpler and faster.

That pattern separates the expensive computation from the actual alert evaluation logic cleanly.

#### **Interviewer:**

What would you watch out for when relying on a recording rule to feed an alert?

#### **Himanshu:**

Making sure the recording rule's own evaluation interval is frequent enough for the alert to stay timely.

A stale recording rule value could delay how quickly the dependent alert reacts to a real change.

#### **Interviewer:**

Have you used a recording rule in a real system and did it improve dashboard performance?

#### **Himanshu:**

Yes a complex aggregation query used across several dashboards was slowing down page loads noticeably.

Converting it into a recording rule precomputed that value once and every dashboard loaded much faster afterward.

It became a standard pattern anytime a query got reused heavily across multiple dashboards.
