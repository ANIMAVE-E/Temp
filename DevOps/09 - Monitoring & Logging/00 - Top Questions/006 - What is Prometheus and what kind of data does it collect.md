# What is Prometheus and what kind of data does it collect

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-prometheus-and-what-kind-of-data-does-it-collect

#### **Interviewer:**

What is Prometheus and what kind of data does it collect?

#### **Himanshu:**

Prometheus is a metrics based monitoring system collecting time series numeric data from configured targets.

It scrapes metrics like request counts latency and resource usage exposed by applications and infrastructure components.

#### **Interviewer:**

Why would you choose Prometheus specifically rather than a generic logging or tracing tool for this kind of data?

#### **Himanshu:**

- Prometheus specializes in efficient storage and querying of numeric time series data
- Its query language is purpose built for aggregating and alerting on metric trends
- That specialization makes it far more efficient than trying to derive the same insight from raw logs

#### **Interviewer:**

What kind of data would Prometheus not be the right tool to collect?

#### **Himanshu:**

Full log content or detailed request traces since Prometheus is purpose built for numeric metrics rather than that kind of data.

Those other data types belong in dedicated logging and tracing tools that complement what Prometheus provides.

#### **Interviewer:**

Would you deploy a single Prometheus instance for an entire large organization?

#### **Himanshu:**

For a large organization a single instance often does not scale well and teams tend toward a federated or sharded setup.

That distributed approach avoids a single Prometheus instance becoming an actual bottleneck or single point of failure.

#### **Interviewer:**

Have you deployed Prometheus for a real system and what kind of data did it end up being most valuable for?

#### **Himanshu:**

Yes we deployed Prometheus scraping metrics across our services including request rate latency and error counts.

Those metrics became the backbone of our alerting since they gave fast reliable signal of actual system health.

It reinforced why Prometheus's focus on efficient metric collection made it the right tool for that specific job.
