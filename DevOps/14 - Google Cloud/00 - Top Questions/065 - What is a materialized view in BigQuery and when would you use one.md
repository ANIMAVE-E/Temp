# What is a materialized view in BigQuery and when would you use one

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-materialized-view-in-bigquery-and-when-would-you-use-one

#### **Interviewer:**

What is a materialized view in BigQuery and when would you use one?

#### **Himanshu:**

A materialized view precomputes and stores the result of a query automatically refreshing as the underlying data changes.

You would use one when the same expensive aggregation query runs repeatedly and could benefit from being precomputed rather than recalculated each time.

#### **Interviewer:**

Why does precomputing a query result matter so much for reducing both cost and latency of repeated identical queries?

#### **Himanshu:**

- Recalculating the same expensive aggregation repeatedly wastes both time and query processing cost
- A materialized view answers that same query from precomputed storage almost instantly
- That precomputation directly translates into lower latency and lower cost for frequently repeated queries

#### **Interviewer:**

What would happen to a materialized view's freshness if the underlying base table changed frequently?

#### **Himanshu:**

BigQuery automatically incrementally refreshes the materialized view keeping it reasonably current without a full recomputation each time.

That incremental refresh is far more efficient than recalculating the entire view from scratch after every underlying data change.

#### **Interviewer:**

Would you create a materialized view for a query that only ever runs once or rarely?

#### **Himanshu:**

No the benefit of a materialized view comes specifically from amortizing the precomputation cost across many repeated executions.

A rarely run query gets little value from that precomputation investment compared to simply running the query directly each time.

#### **Interviewer:**

Have you created a materialized view to solve a real performance problem caused by a repeatedly executed expensive query?

#### **Himanshu:**

Yes a dashboard repeatedly ran the same expensive aggregation query which was both slow and costly every time it loaded.

Creating a materialized view for that exact query made the dashboard load almost instantly while also reducing the ongoing query cost significantly.

That change turned a recurring performance and cost problem into a one time precomputation investment that paid off continuously.
