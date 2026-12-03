# What is the difference between Redshift and RDS for analytical versus transactional workloads

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-redshift-and-rds-for-analytical-versus-transactional-workloads

#### **Interviewer:**

What is the difference between Redshift and RDS for analytical versus transactional workloads?

#### **Himanshu:**

RDS is optimized for fast individual row transactions typical of application workloads while Redshift is optimized for large scale analytical aggregation.

Choosing between them means matching the database to the actual access pattern rather than assuming one tool fits every use case.

#### **Interviewer:**

Why does using RDS for a heavy analytical workload typically produce poor performance despite RDS being a perfectly capable database?

#### **Himanshu:**

- RDS's row based storage was never optimized for the column heavy scanning analytical queries require
- Heavy analytical queries can also compete for resources with the transactional workload RDS is meant to serve
- That resource contention and architectural mismatch together produce poor performance for analytical use on RDS

#### **Interviewer:**

What would happen if a team tried to run their core transactional application workload directly on Redshift instead of RDS?

#### **Himanshu:**

Redshift's architecture is poorly suited for the frequent small transactions a typical application generates leading to poor performance.

That mismatch is exactly why Redshift was never designed to serve as a general purpose transactional application database.

#### **Interviewer:**

Would you ever move data from RDS into Redshift specifically to serve analytical reporting needs?

#### **Himanshu:**

Yes a common pattern replicates or exports data from RDS into Redshift specifically to serve analytical workloads separately.

That separation lets each database excel at the specific workload type it was originally designed to handle well.

#### **Interviewer:**

Have you separated a transactional and analytical workload between RDS and Redshift after seeing performance problems from combining them?

#### **Himanshu:**

Yes a team ran heavy reporting queries directly against their production RDS instance and it was noticeably degrading application performance.

Separating the analytical workload into a dedicated Redshift warehouse resolved that contention and improved both workloads simultaneously.

That separation reinforced why matching database type to workload matters as much as simply having enough raw capacity.
