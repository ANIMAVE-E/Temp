# What does USE stand for in the USE method

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-does-use-stand-for-in-the-use-method

#### **Interviewer:**

What does USE stand for in the USE method?

#### **Himanshu:**

Utilization tracks how busy a resource is over time.

Saturation tracks how much extra work is queued waiting for that resource and errors tracks the count of resource errors.

#### **Interviewer:**

Why does utilization alone often fail to capture the full picture of resource health?

#### **Himanshu:**

- A resource can show moderate utilization while already queuing significant extra work
- Utilization measures busyness while saturation measures actual strain
- Watching only utilization can miss a resource that is already struggling under load

#### **Interviewer:**

What would rising saturation with stable utilization typically indicate?

#### **Himanshu:**

A resource nearing a hard limit even though it does not look overloaded by utilization numbers alone.

That combination is a common early warning sign worth investigating before it turns into real degradation.

#### **Interviewer:**

Would you apply USE to every kind of resource in a system?

#### **Himanshu:**

It fits physical or logical resources with a defined capacity like CPU memory disk and connection pools well.

It fits less naturally for something like a request driven service where RED is a better match.

#### **Interviewer:**

Have you used USE metrics to catch a resource problem before it caused a real outage?

#### **Himanshu:**

Yes rising saturation on a connection pool warned us well before utilization numbers looked concerning.

We increased pool size proactively before that saturation turned into actual connection failures.

Watching saturation specifically rather than just utilization made that early catch possible.
