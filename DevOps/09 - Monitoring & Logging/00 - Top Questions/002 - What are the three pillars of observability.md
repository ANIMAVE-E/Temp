# What are the three pillars of observability

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-are-the-three-pillars-of-observability

#### **Interviewer:**

What are the actual three pillars of observability?

#### **Himanshu:**

- Metrics giving numeric measurements of system behavior over time
- Logs giving discrete timestamped records of specific events
- Traces giving the actual path a request takes across a distributed system

Together these three give a fuller picture than any single one could provide alone.

#### **Interviewer:**

Why would you need all three rather than just picking the one that seems most useful?

#### **Himanshu:**

Each answers a different kind of question. Metrics show trends logs show detail traces show request flow.

Relying on just one leaves real blind spots the other two would have covered.

#### **Interviewer:**

Could you give an example of a problem that needs all three pillars together to fully diagnose?

#### **Himanshu:**

A latency spike a metric shows would need logs to see what happened and a trace to see where time was spent.

Using just one pillar alone would leave you with only part of the actual picture during that investigation.

#### **Interviewer:**

Would you prioritize investing in one pillar over the others for a team just getting started?

#### **Himanshu:**

Metrics first since they are cheapest to collect and give the fastest actual signal something is wrong.

Logs and traces follow once the team has bandwidth to invest in deeper actual investigation capability.

#### **Interviewer:**

Have you used all three pillars together to resolve a real production incident?

#### **Himanshu:**

Yes a latency alert from metrics pointed us toward a specific service experiencing the actual problem.

Logs from that service revealed a specific error pattern and a trace showed exactly where the actual delay occurred.

Without all three working together that investigation would have taken far longer to resolve.
