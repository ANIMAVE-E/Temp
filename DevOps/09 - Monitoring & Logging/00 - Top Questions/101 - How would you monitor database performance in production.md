# How would you monitor database performance in production

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-monitor-database-performance-in-production

#### **Interviewer:**

How would you monitor database performance in production?

#### **Himanshu:**

Tracking query latency connection pool usage replication lag and resource utilization together as a set.

Each of those signals covers a different way a database can start struggling before it becomes a real outage.

#### **Interviewer:**

Why would you track replication lag specifically alongside query latency?

#### **Himanshu:**

- Rising replication lag can mean read replicas are serving increasingly stale data
- That staleness might not show up as slow queries at all making it easy to miss
- Watching lag directly catches a problem query latency alone would never reveal

#### **Interviewer:**

What would rising connection pool usage without rising query latency typically indicate?

#### **Himanshu:**

Traffic volume is growing even though individual queries are still completing quickly.

That combination is often an early warning that pool capacity should scale before it becomes a real bottleneck.

#### **Interviewer:**

Would you alert directly on raw query latency or on a specific percentile of it?

#### **Himanshu:**

A high percentile like the ninety ninth reveals the worst experienced queries an average would hide.

Alerting purely on average latency risks missing a meaningful slow tail affecting a real subset of users.

#### **Interviewer:**

Have you caught a real database problem through this kind of combined monitoring before it caused an outage?

#### **Himanshu:**

Yes replication lag crept up gradually while query latency stayed completely normal the whole time.

Investigating that lag revealed a replica falling behind due to a resource constraint nobody had noticed yet.

Fixing it before lag grew further avoided read replicas eventually serving badly outdated data to real users.
