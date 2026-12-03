# What is the difference between availability and latency as SLIs

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-availability-and-latency-as-slis

#### **Interviewer:**

What is the difference between availability and latency as SLIs?

#### **Himanshu:**

Availability measures whether a request succeeded at all while latency measures how fast a successful request completed.

A service can be perfectly available yet still frustratingly slow which is why both are commonly tracked together.

#### **Interviewer:**

Why would tracking only availability leave a real gap in understanding user experience?

#### **Himanshu:**

- A slow but technically successful response still frustrates a real user
- Availability alone would show a healthy service while users quietly suffer through slow responses
- Latency captures a whole class of user pain availability never surfaces

#### **Interviewer:**

Would you weight availability and latency equally when defining reliability targets?

#### **Himanshu:**

It depends on the service. A payment system might weight availability heavier while a search feature weights latency heavier.

The right balance follows from what matters most to the people using that specific service.

#### **Interviewer:**

What would you do if availability and latency SLOs started conflicting with each other?

#### **Himanshu:**

Investigating whether a fix for one is quietly degrading the other such as a retry masking availability at the cost of latency.

That kind of hidden tradeoff is exactly why tracking both together matters rather than optimizing either in isolation.

#### **Interviewer:**

Have you seen a real case where optimizing availability quietly hurt latency?

#### **Himanshu:**

Yes an aggressive retry policy improved our availability numbers while quietly making the average response noticeably slower.

Users experienced that slowdown even though our availability dashboard looked perfectly healthy.

Tuning the retry policy to balance both metrics together fixed the real user experience the dashboard alone had missed.
