# What is log aggregation and why is it needed in distributed systems

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-log-aggregation-and-why-is-it-needed-in-distributed-systems

#### **Interviewer:**

What is log aggregation and why is it needed in distributed systems?

#### **Himanshu:**

Log aggregation collects logs from many hosts and services into one central searchable location.

It is needed because a single request in a distributed system can touch dozens of separate processes each with its own logs.

#### **Interviewer:**

What would investigating an issue look like without any log aggregation in place?

#### **Himanshu:**

- An engineer would need to log into each individual host to check its local logs
- Correlating events across hosts by hand would be slow and error prone
- A short investigation could stretch into hours simply hunting for the relevant log lines

#### **Interviewer:**

Would you aggregate every single log line a system produces or filter before aggregating?

#### **Himanshu:**

Aggregating everything is simpler operationally but can get expensive at high volume.

Some teams filter or sample less valuable logs before shipping them to keep aggregation cost under control.

#### **Interviewer:**

What would you watch for once log aggregation becomes the primary way a team investigates issues?

#### **Himanshu:**

The aggregation pipeline itself becoming a single point of failure worth monitoring like any other critical system.

If the pipeline goes down during an incident the team loses its main investigation tool at the worst possible time.

#### **Interviewer:**

Have you relied on log aggregation during a real multi service investigation?

#### **Himanshu:**

Yes a slow request touched six separate services and aggregated logs let us trace it end to end in one search.

Without aggregation we would have needed to check each service's logs separately and stitch the timeline together by hand.

That single search cut what would have been an hour of manual correlation down to a few minutes.
