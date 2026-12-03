# What is the difference between RED and USE monitoring methodologies

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-red-and-use-monitoring-methodologies

#### **Interviewer:**

What is the difference between RED and USE monitoring methodologies?

#### **Himanshu:**

RED focuses on request driven services tracking rate errors and duration.

USE focuses on resources like CPU or disk tracking utilization saturation and errors for the underlying infrastructure.

#### **Interviewer:**

Why would a team need both methodologies rather than picking just one?

#### **Himanshu:**

- RED answers how the service is performing from a request perspective
- USE answers how the underlying resources are holding up
- A problem visible in one framework often has its root cause visible only in the other

#### **Interviewer:**

Could a service look healthy under RED while its underlying resources are struggling under USE?

#### **Himanshu:**

Yes a service might still be meeting its latency and error targets while quietly running near its resource limits.

That gap is exactly why relying on RED alone can miss a problem about to become visible to users.

#### **Interviewer:**

Would you apply RED to infrastructure components or USE to request driven services?

#### **Himanshu:**

Not really. Each methodology fits its intended layer and forcing the wrong one onto a component adds little value.

Using the right framework for the right layer keeps monitoring focused rather than spread thin.

#### **Interviewer:**

Have you used RED and USE together to diagnose a real problem neither would have caught alone?

#### **Himanshu:**

Yes RED metrics looked fine while USE metrics showed a specific host approaching memory saturation.

That host was minutes away from degrading request performance once memory pressure hit its limit.

Catching it through USE gave us time to act before it ever showed up as a problem in RED.
