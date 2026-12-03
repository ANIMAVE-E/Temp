# How would you monitor the health of the monitoring system itself

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-monitor-the-health-of-the-monitoring-system-itself

#### **Interviewer:**

How would you monitor the health of the monitoring system itself?

#### **Himanshu:**

Running a separate independent check that confirms the monitoring stack itself is up and receiving data.

That check should live outside the primary monitoring stack so it does not go blind at the same time the stack fails.

#### **Interviewer:**

Why does that independence from the primary stack matter so much here specifically?

#### **Himanshu:**

- If monitoring alerts on itself using its own pipeline it cannot warn anyone once that pipeline is the thing that is down
- An independent external check keeps working even during a full monitoring outage
- Without that independence a monitoring outage could go completely unnoticed

#### **Interviewer:**

What would this independent check look like in practice?

#### **Himanshu:**

A simple external service periodically confirming metrics are still flowing into the primary system.

It does not need to be sophisticated. It only needs to catch the primary monitoring stack going dark.

#### **Interviewer:**

Would you alert through a completely separate channel for this specific check?

#### **Himanshu:**

Yes routing it through a different notification path avoids the alert itself depending on the system it is checking.

That separation closes the same blind spot the independent check was built to catch in the first place.

#### **Interviewer:**

Have you caught a real monitoring outage using this kind of independent watchdog check?

#### **Himanshu:**

Yes our primary monitoring stack went down during a maintenance window and stopped sending any signal.

The independent watchdog caught the gap and alerted the team through a separate channel within minutes.

Without that watchdog the outage could have gone unnoticed until someone happened to check a dashboard manually.
