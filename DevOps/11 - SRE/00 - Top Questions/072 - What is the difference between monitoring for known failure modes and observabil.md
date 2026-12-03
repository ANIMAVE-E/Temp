# What is the difference between monitoring for known failure modes and observability for unknown ones

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-monitoring-for-known-failure-modes-and-observability-for-unknown-ones

#### **Interviewer:**

What is the difference between monitoring for known failure modes and observability for unknown ones?

#### **Himanshu:**

Monitoring answers questions defined in advance while observability lets you explore questions nobody thought to ask beforehand.

Known failure modes get a dashboard built specifically for them while unknown ones require flexible investigative tooling.

#### **Interviewer:**

Why is it impossible to rely purely on predefined monitoring for every failure mode a complex system might encounter?

#### **Himanshu:**

- Complex systems produce novel failure combinations that no team could fully predict in advance
- Building a dashboard for every conceivable failure mode is simply not feasible at scale
- Some failures only reveal their nature through open ended investigation during the incident itself

#### **Interviewer:**

What tooling investment would help most when facing a completely unknown failure mode for the first time?

#### **Himanshu:**

High cardinality structured logging and distributed tracing that support flexible ad hoc querying during an incident.

Rigid predefined dashboards are far less useful than tools built for open ended exploration in that situation.

#### **Interviewer:**

Would you say monitoring becomes less important once a team invests heavily in observability tooling?

#### **Himanshu:**

No monitoring stays essential for fast detection of known issues while observability handles the unfamiliar ones.

The two complement each other rather than one replacing the need for the other entirely.

#### **Interviewer:**

Have you faced an unknown failure mode that only observability tooling was able to help diagnose?

#### **Himanshu:**

Yes a memory leak with no known pattern was only diagnosed through detailed heap traces nobody had a dashboard for.

Standard monitoring showed rising memory usage but gave no insight into what was causing the growth.

That investigation directly convinced our team to invest further in deeper observability tooling afterward.
