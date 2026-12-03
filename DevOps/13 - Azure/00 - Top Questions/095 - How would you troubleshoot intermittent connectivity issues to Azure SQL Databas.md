# How would you troubleshoot intermittent connectivity issues to Azure SQL Database

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-how-would-you-troubleshoot-intermittent-connectivity-issues-to-azure-sql-database

#### **Interviewer:**

How would you troubleshoot intermittent connectivity issues to Azure SQL Database?

#### **Himanshu:**

Start with the database's performance metrics checking for DTU or vCore utilization spikes correlating with the reported timing.

Also check whether a failover event occurred around the same time since that would explain a brief connectivity gap.

#### **Interviewer:**

Why would checking for a recent failover event specifically be an early step rather than diving straight into application logs?

#### **Himanshu:**

- A failover briefly interrupts connections which perfectly matches an intermittent connectivity symptom
- Ruling out that common known cause early prevents wasting time investigating an unrelated explanation
- It is a quick check against the database's event history before pursuing a deeper application level investigation

#### **Interviewer:**

If a failover event does not explain the pattern what would you investigate next?

#### **Himanshu:**

Connection pool exhaustion or firewall rule changes that occasionally block traffic are common next suspects to rule out.

Reviewing recent changes to either the application's connection handling or the surrounding firewall configuration often reveals the cause.

#### **Interviewer:**

How would connection pool exhaustion specifically produce an intermittent rather than a constant connectivity failure?

#### **Himanshu:**

A pool that occasionally hits its maximum size under peak load would fail intermittently only during those specific peak moments.

That pattern matching peak traffic timing is a strong clue pointing toward pool exhaustion as the underlying cause.

#### **Interviewer:**

Have you debugged a real intermittent Azure SQL connectivity issue and found a root cause that was not immediately obvious?

#### **Himanshu:**

Yes an intermittent connectivity issue turned out to be a connection pool set far too small for the application's actual peak load.

Reviewing the timing pattern against traffic metrics revealed the correlation before we even needed to dig into the database itself.

Increasing the pool size resolved the issue completely and confirmed the root cause had never truly been a database problem.
