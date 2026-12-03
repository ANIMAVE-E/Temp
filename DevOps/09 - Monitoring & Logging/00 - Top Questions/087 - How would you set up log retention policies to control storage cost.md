# How would you set up log retention policies to control storage cost

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-set-up-log-retention-policies-to-control-storage-cost

#### **Interviewer:**

How would you set up log retention policies to control storage cost?

#### **Himanshu:**

Defining a retention window per log category based on how long that data needs to stay searchable.

Moving older data to cheaper archival storage before eventually deleting it once it crosses a final threshold.

#### **Interviewer:**

Why would different log categories deserve different retention windows rather than one blanket policy?

#### **Himanshu:**

- Debug logs rarely matter beyond a few days while audit logs might need months
- A single blanket policy would either waste money over retaining low value logs or delete something important too soon
- Category specific retention matches cost to the actual value of each kind of data

#### **Interviewer:**

How would you decide the right retention window for a specific log category?

#### **Himanshu:**

Looking at how far back investigations typically need to reach for that category historically.

A category that has never once needed data older than a week is a strong candidate for a short retention window.

#### **Interviewer:**

Would you ever need to override a retention policy for a specific investigation?

#### **Himanshu:**

Yes an active investigation sometimes needs data that would otherwise be scheduled for deletion soon.

Supporting a temporary hold on specific data prevents losing something mid investigation.

#### **Interviewer:**

Have you implemented tiered log retention for a real system and did it meaningfully reduce cost?

#### **Himanshu:**

Yes we moved from one flat retention policy to category specific tiers matching each log type's real value.

That change cut our log storage cost significantly without losing access to anything the team relied on.

Debug logs in particular had been consuming a disproportionate share of storage for data nobody ever queried.
