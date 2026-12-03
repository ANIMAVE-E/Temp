# What is Cloud Spanner and what problem does it solve that Cloud SQL cannot

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-cloud-spanner-and-what-problem-does-it-solve-that-cloud-sql-cannot

#### **Interviewer:**

What is Cloud Spanner and what problem does it solve that Cloud SQL cannot?

#### **Himanshu:**

Cloud Spanner is a globally distributed relational database offering strong consistency and horizontal scaling across regions.

It solves the problem of relational databases needing to scale beyond a single instance while still maintaining strong consistency guarantees.

#### **Interviewer:**

Why is combining strong consistency with horizontal scaling across regions such a difficult problem for a traditional database to solve?

#### **Himanshu:**

- Distributing data across regions typically forces a tradeoff toward eventual rather than strong consistency
- Spanner uses specialized underlying infrastructure to maintain strong consistency despite that distribution
- That combination is truly rare among database systems which is exactly what makes Spanner distinctive

#### **Interviewer:**

What kind of workload would specifically justify Spanner's capability rather than being adequately served by Cloud SQL?

#### **Himanshu:**

A globally distributed application needing strongly consistent transactional data across multiple regions simultaneously fits Spanner's design well.

Cloud SQL's single instance architecture was never designed to support that kind of global strongly consistent scale.

#### **Interviewer:**

Would you say Spanner makes Cloud SQL obsolete for relational database needs given its more advanced capability?

#### **Himanshu:**

No most applications never need Spanner's scale and Cloud SQL remains the simpler more cost effective choice for typical workloads.

Spanner's value is specifically unlocking a scale and consistency combination most workloads simply never require.

#### **Interviewer:**

Have you adopted Spanner for a real workload that truly needed its global strong consistency capability?

#### **Himanshu:**

Yes a globally distributed financial application needed strongly consistent transactions across regions that Cloud SQL could not provide.

Spanner gave that application exactly the consistency and scale guarantee its core business requirement demanded.

That adoption reflected a real technical necessity rather than choosing the more advanced option without a real underlying need.
