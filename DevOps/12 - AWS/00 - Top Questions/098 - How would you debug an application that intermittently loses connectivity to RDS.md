# How would you debug an application that intermittently loses connectivity to RDS

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-how-would-you-debug-an-application-that-intermittently-loses-connectivity-to-rds

#### **Interviewer:**

How would you debug an application that intermittently loses connectivity to RDS?

#### **Himanshu:**

Start with RDS performance metrics checking for CPU memory or connection count spikes correlating with the reported timing.

Also check whether a Multi AZ failover event occurred around the same time since that would explain a brief connectivity gap.

#### **Interviewer:**

Why would checking for a recent failover event specifically be an early step rather than diving straight into application logs?

#### **Himanshu:**

- A Multi AZ failover briefly interrupts connections which perfectly matches an intermittent connectivity symptom
- Ruling out that common known cause early prevents wasting time investigating an unrelated explanation
- It is a quick check against RDS event history before pursuing a deeper application level investigation

#### **Interviewer:**

If a failover event does not explain the pattern what would you investigate next?

#### **Himanshu:**

Connection pool exhaustion or a security group change that occasionally blocks traffic are common next suspects to rule out.

Reviewing recent changes to either the application's connection handling or the surrounding network configuration often reveals the cause.

#### **Interviewer:**

How would connection pool exhaustion specifically produce an intermittent rather than a constant connectivity failure?

#### **Himanshu:**

A pool that occasionally hits its maximum size under peak load would fail intermittently only during those specific peak moments.

That pattern matching peak traffic timing is a strong clue pointing toward pool exhaustion as the underlying cause.

#### **Interviewer:**

Have you debugged a real intermittent RDS connectivity issue and found a root cause that was not immediately obvious?

#### **Himanshu:**

Yes an intermittent connectivity issue turned out to be a connection pool set far too small for the application's actual peak load.

Reviewing the timing pattern against traffic metrics revealed the correlation before we even needed to dig into RDS itself.

Increasing the pool size resolved the issue completely and confirmed the root cause had never truly been an RDS problem.
