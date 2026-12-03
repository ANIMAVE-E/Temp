# What is Athena and how does it let you query data directly in S3

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-athena-and-how-does-it-let-you-query-data-directly-in-s3

#### **Interviewer:**

What is Athena and how does it let you query data directly in S3?

#### **Himanshu:**

Athena is a serverless query service letting you run standard SQL directly against data stored in S3 without loading it elsewhere.

It works by scanning the relevant S3 objects at query time rather than requiring data to be pre loaded into a dedicated database.

#### **Interviewer:**

Why does querying data directly in place matter compared to first loading it into a traditional database?

#### **Himanshu:**

- Loading data into a database first requires additional pipeline infrastructure and ongoing maintenance
- Athena's direct query approach removes that loading step entirely for data already sitting in S3
- That simplicity is especially valuable for occasional or exploratory analysis rather than a permanent database need

#### **Interviewer:**

What would you do to improve query performance and reduce cost for a large dataset queried frequently through Athena?

#### **Himanshu:**

Partition the data and use a columnar format like Parquet since Athena charges based on the amount of data scanned.

Those optimizations can dramatically reduce both query cost and execution time for large frequently queried datasets.

#### **Interviewer:**

Would you use Athena for a workload requiring very fast interactive queries with strict latency requirements?

#### **Himanshu:**

Not ideally since Athena's query latency can vary and is generally higher than a purpose built low latency database.

A dedicated database better serves workloads needing consistently fast interactive response times.

#### **Interviewer:**

Have you optimized an Athena query workload by adjusting data format or partitioning strategy and seen a real improvement?

#### **Himanshu:**

Yes converting a dataset from raw JSON to partitioned Parquet cut both query cost and execution time dramatically.

That optimization made Athena a practical everyday query tool rather than something the team avoided due to cost and slowness.

It reinforced why understanding how Athena scans data matters for getting real value from the service.
