# What is cardinality in metrics and why can high cardinality cause problems

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-cardinality-in-metrics-and-why-can-high-cardinality-cause-problems

#### **Interviewer:**

What is cardinality in metrics and why can high cardinality cause problems?

#### **Himanshu:**

Cardinality refers to how many unique label combinations a metric generates in the underlying storage.

High cardinality explodes storage and query cost since each unique combination becomes its own separate time series.

#### **Interviewer:**

Why would something like a user id as a metric label be a dangerous cardinality mistake?

#### **Himanshu:**

- Every unique user id creates an entirely new separate time series
- That could multiply into millions of series for a system with many actual users
- Prometheus was never designed to efficiently handle that scale of unique series

#### **Interviewer:**

How would you detect that a metric had developed a cardinality problem?

#### **Himanshu:**

Monitoring the total series count itself and watching for an unexpected sudden growth in that actual number.

A sharp unexpected spike in series count usually points directly at a specific metric with a bad label choice.

#### **Interviewer:**

What would you do once you identified the specific metric causing a cardinality explosion?

#### **Himanshu:**

Removing or replacing the offending high cardinality label with something bounded like a category instead.

That fix immediately stops the series count from continuing to grow uncontrollably going forward.

#### **Interviewer:**

Have you dealt with a real cardinality explosion and what caused it?

#### **Himanshu:**

Yes a metric accidentally included a raw request path as a label which generated countless unique actual series.

Prometheus started struggling under that load until we identified and removed that specific offending label.

It became a standard review point to check any new metric's labels for potential cardinality risk before deploying it.
