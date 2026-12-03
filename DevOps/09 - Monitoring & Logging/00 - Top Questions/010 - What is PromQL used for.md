# What is PromQL used for

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-promql-used-for

#### **Interviewer:**

What is PromQL used for?

#### **Himanshu:**

PromQL is Prometheus's own query language for selecting and aggregating stored time series metric data.

It powers dashboards alert rules and any ad hoc investigation into actual metric behavior over time.

#### **Interviewer:**

Why would you need a dedicated query language rather than something like plain SQL for this kind of data?

#### **Himanshu:**

- Time series data has patterns like rate calculation that a specialized language expresses naturally
- PromQL handles label based filtering across many dimensions efficiently by design
- A generic query language would need much more verbose syntax to express the same actual operations

#### **Interviewer:**

What kind of common operation would you express in PromQL during a real investigation?

#### **Himanshu:**

Calculating a rate of increase for a counter metric over a rolling time window is a very common actual operation.

That rate calculation turns a raw cumulative counter into something meaningful like requests per second.

#### **Interviewer:**

Would you expect every engineer on a team to be fluent in PromQL or just a few specialists?

#### **Himanshu:**

Broad basic fluency helps everyone debug their own services rather than depending entirely on a few specialists.

Deeper advanced PromQL skill for complex queries can reasonably stay concentrated in a smaller group.

#### **Interviewer:**

Have you written a PromQL query that revealed something important during a real incident?

#### **Himanshu:**

Yes a PromQL query aggregating error rate by specific endpoint revealed one endpoint accounting for nearly all the errors.

That specificity let us focus the investigation immediately rather than treating the error spike as spread evenly.

Without that targeted query we would have spent much longer narrowing down which actual endpoint was the problem.
