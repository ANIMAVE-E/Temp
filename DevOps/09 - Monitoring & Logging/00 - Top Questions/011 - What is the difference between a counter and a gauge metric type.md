# What is the difference between a counter and a gauge metric type

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-a-counter-and-a-gauge-metric-type

#### **Interviewer:**

What is the actual difference between a counter and a gauge metric type?

#### **Himanshu:**

A counter only ever increases or resets to zero while a gauge can go up or down freely.

Request count fits a counter while something like current memory usage fits a gauge instead.

#### **Interviewer:**

Why would you pick a counter over a gauge for something like total requests handled?

#### **Himanshu:**

- Total requests naturally only ever accumulates rather than decreasing
- A counter lets you calculate a rate of increase over any given time window
- Using a gauge for this would lose that natural cumulative accumulating behavior

#### **Interviewer:**

What would go wrong if you mistakenly used a gauge for something that should be a counter?

#### **Himanshu:**

Rate calculations that assume monotonic increase would behave incorrectly against a value that can decrease.

That mismatch could produce misleading graphs or broken alerting logic built around the wrong actual metric type.

#### **Interviewer:**

Would you ever convert a counter's raw value directly into a dashboard panel without any transformation?

#### **Himanshu:**

Rarely useful on its own. A raw counter value keeps growing forever so a rate transformation is usually needed.

Showing the raw cumulative number alone rarely tells you anything meaningful about current actual system behavior.

#### **Interviewer:**

Have you caught a real metric type mistake like using a gauge where a counter was needed?

#### **Himanshu:**

Yes a metric tracking total errors was mistakenly implemented as a gauge that got reset periodically rather than a counter.

That mistake broke our rate based alerting since the value would drop unexpectedly rather than accumulating correctly.

Fixing it to use a proper counter restored correct rate calculations and reliable alerting behavior.
