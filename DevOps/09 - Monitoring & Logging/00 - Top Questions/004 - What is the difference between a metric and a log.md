# What is the difference between a metric and a log

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-a-metric-and-a-log

#### **Interviewer:**

What is the actual difference between a metric and a log?

#### **Himanshu:**

A metric is an aggregated numeric value sampled over time while a log is a discrete timestamped event record.

Metrics answer how much or how often while logs answer what exactly happened at a specific moment.

#### **Interviewer:**

Why would you need both rather than just picking whichever seems more useful for a given situation?

#### **Himanshu:**

- A metric shows you a trend or spike exists
- A log shows you the actual detail behind that specific spike
- Neither alone gives the complete picture needed for a real investigation

#### **Interviewer:**

Could you give a concrete example of using both together during an investigation?

#### **Himanshu:**

A error rate metric spikes alerting the team then logs from that exact window reveal the actual specific error messages.

The metric tells you something is wrong while the log tells you exactly what is wrong.

#### **Interviewer:**

Would you ever derive a metric from log data rather than tracking it separately?

#### **Himanshu:**

Yes deriving a metric from aggregated log counts is common especially for something not already exposed as a native metric.

That derived approach lets you get metric like trending even from data that started as raw log entries.

#### **Interviewer:**

Have you used a metric to detect a problem and then logs to diagnose it in a real incident?

#### **Himanshu:**

Yes an error rate metric alerted us to a problem well before anyone had noticed anything manually.

Digging into the logs from that specific time window revealed the exact root cause behind that metric spike.

That combination turned a vague alert into an actionable diagnosis within minutes.
