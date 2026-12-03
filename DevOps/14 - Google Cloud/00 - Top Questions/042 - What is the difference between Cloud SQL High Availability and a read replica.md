# What is the difference between Cloud SQL High Availability and a read replica

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-cloud-sql-high-availability-and-a-read-replica

#### **Interviewer:**

What is the difference between Cloud SQL High Availability and a read replica?

#### **Himanshu:**

High Availability maintains a synchronously replicated standby ready for automatic failover during a zone level failure.

A read replica is an asynchronously replicated copy used to offload read traffic rather than to protect against failure.

#### **Interviewer:**

Why does this distinction between availability protection and read scaling matter for how a team designs their database architecture?

#### **Himanshu:**

- Confusing the two can lead to a mistaken assumption that High Availability also helps scale read traffic
- High Availability's standby staying inaccessible for reads surprises teams that assumed otherwise
- Understanding the distinction leads to correctly combining both for full availability and scaling coverage

#### **Interviewer:**

Could a team use both High Availability and read replicas together on the same database for different purposes?

#### **Himanshu:**

Yes a common pattern uses High Availability for failover protection while separate read replicas handle read scaling needs.

Combining both addresses two distinctly different problems that neither one alone fully solves.

#### **Interviewer:**

Would a read replica automatically take over as primary during a failure the way a High Availability standby does?

#### **Himanshu:**

Not automatically a read replica can be manually promoted to primary but that is a distinct process from High Availability's automatic failover.

That manual promotion step is an important difference to understand when planning disaster recovery around read replicas.

#### **Interviewer:**

Have you had to explain the difference between High Availability and read replicas to a team that had conflated the two?

#### **Himanshu:**

Yes a team assumed their High Availability standby was also handling their reporting query load which was not happening at all.

Clarifying that High Availability's standby stays inaccessible for reads led them to properly add a dedicated read replica instead.

That conversation resolved confusion that had been quietly causing unnecessary load contention on their primary database.
