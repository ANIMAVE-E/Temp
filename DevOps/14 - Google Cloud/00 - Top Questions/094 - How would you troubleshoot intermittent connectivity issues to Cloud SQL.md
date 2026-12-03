# How would you troubleshoot intermittent connectivity issues to Cloud SQL

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-how-would-you-troubleshoot-intermittent-connectivity-issues-to-cloud-sql

#### **Interviewer:**

How would you troubleshoot intermittent connectivity issues to Cloud SQL?

#### **Himanshu:**

Check connection pool exhaustion first since intermittent failures often trace back to the application running out of available connections.

Also review Cloud SQL's own connection limits and any recent maintenance events that could explain a brief interruption.

#### **Interviewer:**

Why would connection pool exhaustion specifically produce an intermittent rather than a constant connectivity failure pattern?

#### **Himanshu:**

- The pool only runs out during periods of unusually high concurrent connection demand
- Outside those peak periods connections succeed normally which produces that intermittent pattern
- Recognizing that pattern points investigation toward pool sizing rather than a constant infrastructure problem

#### **Interviewer:**

What would you check if connection pool sizing looked fine but intermittent failures still continued to happen?

#### **Himanshu:**

Cloud SQL's own maximum connection limit and whether a maintenance window or automatic failover event coincided with the failures.

A brief Cloud SQL side event can produce the same intermittent symptom even when the application's own pool configuration is correct.

#### **Interviewer:**

Would you increase the connection pool size immediately as a first response to intermittent Cloud SQL connectivity issues?

#### **Himanshu:**

Not without first confirming pool exhaustion is truly the cause since increasing pool size blindly could mask a different underlying issue.

Diagnosing the real pattern first avoids treating a symptom without understanding whether it is truly the root cause.

#### **Interviewer:**

Have you diagnosed a real intermittent Cloud SQL connectivity issue that traced back to connection pool exhaustion under peak load?

#### **Himanshu:**

Yes an application saw connectivity failures only during its daily peak traffic window while the rest of the day looked completely normal.

Reviewing connection pool metrics confirmed the pool was maxing out exactly during that same peak window matching the failure pattern.

Resizing the pool appropriately for that peak load resolved the intermittent failures without needing any change on the Cloud SQL side.
