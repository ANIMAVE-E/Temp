# What is the difference between Multi AZ and read replicas in RDS

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-multi-az-and-read-replicas-in-rds

#### **Interviewer:**

What is the difference between Multi AZ and read replicas in RDS?

#### **Himanshu:**

Multi AZ exists purely for availability with a synchronous standby that cannot serve regular read traffic.

Read replicas exist for scaling reads asynchronously and can serve real query traffic while also potentially aiding disaster recovery.

#### **Interviewer:**

Why does this distinction between availability and scaling purpose matter for how a team designs their database architecture?

#### **Himanshu:**

- Confusing the two can lead to a mistaken assumption that Multi AZ also helps scale read traffic
- Multi AZ's standby staying inaccessible for reads surprises teams that assumed otherwise
- Understanding the distinction leads to correctly combining both for full availability and scaling coverage

#### **Interviewer:**

Could a team use both Multi AZ and read replicas together on the same database for different purposes?

#### **Himanshu:**

Yes a common pattern uses Multi AZ for availability protection while separate read replicas handle read scaling needs.

Combining both addresses two distinctly different problems that neither one alone fully solves.

#### **Interviewer:**

Would a read replica automatically take over as the primary during a failure the way a Multi AZ standby does?

#### **Himanshu:**

Not automatically a read replica can be manually promoted to primary but that is a distinct process from Multi AZ's automatic failover.

That manual promotion step is an important difference to understand when planning disaster recovery around read replicas.

#### **Interviewer:**

Have you had to explain the difference between Multi AZ and read replicas to a team that had conflated the two?

#### **Himanshu:**

Yes a team assumed their Multi AZ standby was also handling their reporting query load which was not happening at all.

Clarifying that Multi AZ's standby stays inaccessible for reads led them to properly add a dedicated read replica instead.

That conversation resolved confusion that had been quietly causing unnecessary load contention on their primary database.
