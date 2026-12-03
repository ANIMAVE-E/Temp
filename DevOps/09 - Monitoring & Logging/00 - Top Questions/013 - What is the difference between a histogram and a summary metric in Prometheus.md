# What is the difference between a histogram and a summary metric in Prometheus

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-a-histogram-and-a-summary-metric-in-prometheus

#### **Interviewer:**

What is the actual difference between a histogram and a summary metric in Prometheus?

#### **Himanshu:**

A histogram stores bucketed counts letting percentiles be calculated later at query time across any set of instances.

A summary calculates percentiles at the client itself which cannot be meaningfully aggregated across multiple instances.

#### **Interviewer:**

Why would that inability to aggregate across instances matter for a summary metric?

#### **Himanshu:**

- A summary's percentile is calculated locally on one specific instance only
- Averaging those separate local percentiles across instances does not produce a mathematically valid result
- A histogram avoids this entirely since raw bucket counts can be summed correctly across instances

#### **Interviewer:**

Given that limitation why would summary metrics still exist as an option at all?

#### **Himanshu:**

A summary can be cheaper to compute client side and still useful when you only care about a single instance.

For anything needing cross instance aggregation though a histogram is almost always the actual better choice.

#### **Interviewer:**

Would you default to histograms for most latency style metrics given this tradeoff?

#### **Himanshu:**

Yes defaulting to histograms makes sense since most real systems run multiple instances needing aggregated actual percentiles.

I would only reach for a summary in the rare case where single instance local percentiles are sufficient.

#### **Interviewer:**

Have you run into a real problem caused by trying to aggregate summary metrics across instances incorrectly?

#### **Himanshu:**

Yes a dashboard averaged summary based percentiles across instances producing a number that looked plausible but was meaningless.

Switching that metric to a histogram fixed it by allowing correct aggregation directly from the raw bucket data.

It reinforced why understanding this distinction matters before choosing a metric type for anything running at scale.
