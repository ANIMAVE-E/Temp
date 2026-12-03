# What is the difference between horizontal scaling in Spanner versus vertical scaling in Cloud SQL

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-horizontal-scaling-in-spanner-versus-vertical-scaling-in-cloud-sql

#### **Interviewer:**

What is the difference between horizontal scaling in Spanner versus vertical scaling in Cloud SQL?

#### **Himanshu:**

Spanner scales horizontally by adding more nodes to distribute load across an expanding cluster.

Cloud SQL scales vertically by increasing the size of a single instance until it hits a hard ceiling on available machine capacity.

#### **Interviewer:**

Why does horizontal scaling avoid the hard ceiling that vertical scaling eventually hits on Cloud SQL?

#### **Himanshu:**

- Vertical scaling is fundamentally limited by the largest available machine size a single instance can run on
- Horizontal scaling adds capacity by adding more machines rather than growing one machine indefinitely
- That architectural difference means horizontal scaling has no equivalent hard upper limit the way vertical scaling does

#### **Interviewer:**

What tradeoff comes with horizontal scaling's architecture compared to the simpler vertical scaling model?

#### **Himanshu:**

Horizontal scaling requires more complex underlying coordination to maintain consistency across the distributed set of nodes.

That added architectural complexity is exactly why Spanner is a more specialized and more expensive option than Cloud SQL.

#### **Interviewer:**

Would you say every workload eventually needs horizontal scaling or does vertical scaling remain sufficient for most cases?

#### **Himanshu:**

Vertical scaling remains sufficient for the vast majority of workloads that never approach the scale where its ceiling becomes a real problem.

Horizontal scaling matters specifically for the smaller set of workloads that truly exceed what vertical scaling can support.

#### **Interviewer:**

Have you seen a workload hit Cloud SQL's vertical scaling ceiling and require migration to Spanner's horizontal model?

#### **Himanshu:**

Yes an application's database had grown to the point where even the largest available Cloud SQL instance could not keep up with real demand.

Migrating to Spanner's horizontal architecture resolved that ceiling and gave the application a scaling path with no equivalent hard limit.

That migration was driven by a concrete measured limitation rather than a preemptive guess about future scale needs.
