# What is a metric in the context of monitoring

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-a-metric-in-the-context-of-monitoring

#### **Interviewer:**

What is a metric in the context of monitoring?

#### **Himanshu:**

A metric is a numeric measurement of some system behavior sampled over time like request count or memory usage.

Metrics get stored as time series letting you see how a value changes across a given window.

#### **Interviewer:**

Why would you prefer a numeric metric over a log entry for tracking something like request rate?

#### **Himanshu:**

- A numeric metric aggregates cheaply across a huge volume of actual events
- Storing every individual log entry for that same volume would be far more expensive
- Metrics make trend visualization and alerting far more efficient than parsing raw logs

#### **Interviewer:**

What tradeoff do you give up by using a metric instead of a log for something like request rate?

#### **Himanshu:**

A metric loses the specific detail of any individual event since it only captures an aggregated number.

If you need to know exactly what one specific request did you would still need the corresponding log entry.

#### **Interviewer:**

Would you track every possible value as a metric or be selective about it?

#### **Himanshu:**

Being selective matters since every additional metric adds real storage and query cost over time.

I would focus metrics on values that matter for alerting or understanding system health trends.

#### **Interviewer:**

Have you designed a metric that turned out to be essential during a real incident?

#### **Himanshu:**

Yes a request latency metric we had been tracking immediately showed a clear spike right as an incident began.

That metric gave us the first concrete signal before any log based investigation had even started.

It reinforced why having the right metrics in place ahead of time matters so much during a real incident.
