# What is a Multi AZ RDS deployment and what does it protect against

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-multi-az-rds-deployment-and-what-does-it-protect-against

#### **Interviewer:**

What is a Multi AZ RDS deployment and what does it protect against?

#### **Himanshu:**

A Multi AZ RDS deployment maintains a synchronously replicated standby database in a separate availability zone.

It protects against availability zone level failures by automatically failing over to the standby when the primary becomes unavailable.

#### **Interviewer:**

Why does the synchronous nature of this replication matter for the protection it provides?

#### **Himanshu:**

- Synchronous replication ensures the standby always has the most recent committed data
- Asynchronous replication could lose recent transactions during a failover event
- That data consistency guarantee is central to why Multi AZ protects against real data loss during failover

#### **Interviewer:**

What would trigger an automatic failover in a Multi AZ deployment?

#### **Himanshu:**

Loss of the primary instance a zone level outage or certain maintenance events that require the standby to take over.

RDS handles that detection and switch automatically without any manual intervention from the team.

#### **Interviewer:**

Would Multi AZ alone protect against a full region wide outage affecting both availability zones?

#### **Himanshu:**

No Multi AZ only protects against a zone level failure and a full region outage would require a separate cross region strategy.

Understanding that boundary matters for correctly scoping what Multi AZ does and does not protect against.

#### **Interviewer:**

Have you seen Multi AZ RDS protect a production database during a real zone level failure?

#### **Himanshu:**

Yes an availability zone outage triggered an automatic RDS failover and the application recovered within a couple of minutes.

Without Multi AZ that same outage would likely have meant significant downtime until someone manually restored the database.

It was a clear real world validation of exactly the protection Multi AZ is designed to provide.
