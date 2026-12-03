# What is Cloud SQL and how does it differ from Cloud Spanner

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-cloud-sql-and-how-does-it-differ-from-cloud-spanner

#### **Interviewer:**

What is Cloud SQL and how does it differ from Cloud Spanner?

#### **Himanshu:**

Cloud SQL is a fully managed traditional relational database supporting MySQL PostgreSQL and SQL Server for typical application workloads.

Cloud Spanner is a globally distributed horizontally scalable relational database designed for workloads exceeding what a single instance database can handle.

#### **Interviewer:**

Why would a team accept Spanner's added complexity and cost over Cloud SQL's simpler more familiar relational model?

#### **Himanshu:**

- Cloud SQL eventually hits a ceiling on vertical scaling that Spanner's horizontal architecture was specifically built to avoid
- Spanner provides strong consistency at global scale which Cloud SQL was never designed to offer across regions
- That capability matters specifically for workloads with truly massive scale or global distribution requirements

#### **Interviewer:**

What kind of workload would be a poor fit for Spanner given its added cost relative to Cloud SQL?

#### **Himanshu:**

A typical application with modest scale needs gets little value from Spanner's global horizontal scaling capability.

Paying Spanner's cost premium for that kind of modest workload wastes money without any real corresponding benefit.

#### **Interviewer:**

Would you recommend starting a new application on Spanner or Cloud SQL by default?

#### **Himanshu:**

Default to Cloud SQL unless a specific known requirement for massive scale or global distribution clearly points toward Spanner instead.

Starting with the simpler more familiar option and upgrading only when truly needed avoids unnecessary cost and complexity upfront.

#### **Interviewer:**

Have you migrated a workload from Cloud SQL to Spanner after hitting a real scaling limitation Cloud SQL could not address?

#### **Himanshu:**

Yes an application's database was hitting consistent vertical scaling limits on Cloud SQL despite significant instance size increases.

Migrating to Spanner's horizontal architecture resolved that scaling ceiling and gave the application room to grow well beyond what Cloud SQL could support.

That migration was driven by a concrete measured limitation rather than a preemptive guess about future scale.
