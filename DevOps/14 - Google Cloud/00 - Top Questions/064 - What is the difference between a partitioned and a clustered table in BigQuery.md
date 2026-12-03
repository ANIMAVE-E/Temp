# What is the difference between a partitioned and a clustered table in BigQuery

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-a-partitioned-and-a-clustered-table-in-bigquery

#### **Interviewer:**

What is the difference between a partitioned and a clustered table in BigQuery?

#### **Himanshu:**

A partitioned table splits data into segments typically by date letting queries skip entire partitions irrelevant to the query.

A clustered table sorts data within storage by specified columns letting queries more efficiently scan only the relevant portion of each block.

#### **Interviewer:**

Why would a query benefit from both partitioning and clustering being applied together rather than just one alone?

#### **Himanshu:**

- Partitioning eliminates entire irrelevant time ranges from being scanned at all
- Clustering then further narrows the remaining data scanned within each relevant partition
- Combining both delivers a more efficient combined result than either technique alone would achieve

#### **Interviewer:**

What kind of query pattern would benefit most from partitioning a table by date?

#### **Himanshu:**

A query filtering on a specific date range benefits significantly since BigQuery can skip scanning every partition outside that range.

Without partitioning that same query would need to scan the entire table regardless of how narrow the actual date filter was.

#### **Interviewer:**

Would you partition and cluster every table in a BigQuery dataset regardless of how it gets queried?

#### **Himanshu:**

No matching partitioning and clustering to the table's real query patterns matters more than applying them universally without consideration.

A table rarely filtered by date or a specific column gets little benefit from partitioning or clustering on that dimension.

#### **Interviewer:**

Have you added partitioning or clustering to a real BigQuery table and seen a measurable improvement in query cost or speed?

#### **Himanshu:**

Yes a large table frequently queried by date range was scanning its entire history for every single query before partitioning was applied.

Partitioning by date dramatically cut both query cost and execution time since queries now skipped every irrelevant date range entirely.

That change was one of the highest leverage optimizations available for that specific table's real query pattern.
