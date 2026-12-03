# What is a BigQuery slot and how does it relate to query performance

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-bigquery-slot-and-how-does-it-relate-to-query-performance

#### **Interviewer:**

What is a BigQuery slot and how does it relate to query performance?

#### **Himanshu:**

A slot is a unit of computational capacity BigQuery uses to execute queries with more slots enabling more parallel query processing.

It relates to query performance since a query with access to more slots can process data in parallel and complete faster.

#### **Interviewer:**

Why does understanding slot allocation matter for diagnosing a query performance problem under flat rate pricing specifically?

#### **Himanshu:**

- Insufficient available slots can bottleneck a query regardless of how well the query itself is written
- Multiple queries competing for a limited slot pool can slow each other down during periods of high concurrent usage
- That contention is a common source of unexpected performance degradation under a fixed capacity flat rate arrangement

#### **Interviewer:**

What would you check first when diagnosing a query that suddenly became slower under flat rate pricing?

#### **Himanshu:**

Review slot utilization metrics to see whether the query was competing with other concurrent queries for limited available capacity.

That investigation often reveals contention as the real cause rather than any change in the query itself.

#### **Interviewer:**

Would you always purchase more slots to solve a query performance problem or investigate the root cause first?

#### **Himanshu:**

Investigate first since the real bottleneck might be an inefficient query rather than truly insufficient slot capacity.

Purchasing more slots without understanding the actual cause risks masking a query efficiency problem rather than truly fixing it.

#### **Interviewer:**

Have you diagnosed a query performance problem that traced back to slot contention rather than a query design issue?

#### **Himanshu:**

Yes several queries running concurrently during a peak period were competing for a limited slot pool causing all of them to slow down.

Recognizing that contention rather than any individual query's design was the real cause led to purchasing additional slot capacity instead.

That diagnosis avoided the wasted effort of trying to optimize individual queries that were not the underlying problem.
