# What is log sampling and when would you apply it

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-log-sampling-and-when-would-you-apply-it

#### **Interviewer:**

What is log sampling and when would you apply it?

#### **Himanshu:**

Log sampling records only a subset of log entries rather than every single one similar to trace sampling.

It applies well to high volume routine logs where the aggregate pattern matters more than any single entry.

#### **Interviewer:**

What kind of log would be a poor candidate for sampling despite high volume?

#### **Himanshu:**

- Anything tied to a security relevant event that needs a complete record
- Audit logs required for compliance purposes
- Both need every entry rather than a representative subset

#### **Interviewer:**

How would you decide the right sample rate for a log category that is a good candidate for it?

#### **Himanshu:**

Balancing storage savings against how confident the team needs to be when reconstructing a pattern from the sample.

A lower sample rate saves more but risks missing a rare but meaningful pattern hidden in the unsampled remainder.

#### **Interviewer:**

Would you sample consistently or adjust the rate dynamically based on current volume?

#### **Himanshu:**

A dynamic rate that increases sampling during unusually high volume periods can control cost spikes automatically.

Fixed sampling is simpler to reason about but does not adapt to a sudden unexpected traffic surge.

#### **Interviewer:**

Have you applied log sampling to a real system and did it hold up during an investigation later?

#### **Himanshu:**

Yes we sampled a high volume debug log category at a modest rate to control storage growth.

A later investigation into that category still had enough sampled data to identify the pattern we needed.

That outcome validated the sample rate we had chosen rather than us just hoping it would be sufficient.
