# What is a hot partition in DynamoDB and how would you avoid one

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-hot-partition-in-dynamodb-and-how-would-you-avoid-one

#### **Interviewer:**

What is a hot partition in DynamoDB and how would you avoid one?

#### **Himanshu:**

A hot partition occurs when traffic concentrates disproportionately on one partition due to a poorly distributed partition key.

Avoiding one means designing a partition key with high cardinality that spreads traffic evenly across the underlying partitions.

#### **Interviewer:**

Why does a hot partition cause throttling even when a table's overall provisioned capacity looks perfectly sufficient?

#### **Himanshu:**

- Each partition has its own individual throughput ceiling regardless of the table's total capacity
- A hot partition hits its own ceiling while other partitions remain comfortably underused
- That localized bottleneck causes throttling that a table wide capacity view would never predict

#### **Interviewer:**

What technique would you use to spread traffic more evenly when the natural partition key has low cardinality?

#### **Himanshu:**

Add a random or calculated suffix to the partition key creating artificial spread across multiple underlying partitions.

That technique sacrifices some query simplicity in exchange for meaningfully better traffic distribution.

#### **Interviewer:**

How would you detect a hot partition problem before it causes a visible production incident?

#### **Himanshu:**

Monitor per partition throttling metrics rather than only watching table level aggregate throughput numbers.

That deeper visibility catches a developing hot partition problem before it becomes a widespread user facing issue.

#### **Interviewer:**

Have you diagnosed and fixed a hot partition problem that was causing throttling despite sufficient overall table capacity?

#### **Himanshu:**

Yes a table throttled during peak hours despite having generous provisioned capacity that looked more than sufficient on paper.

Investigating revealed one partition key value was receiving the overwhelming majority of all traffic to the table.

Redesigning the key with better distribution resolved the throttling without needing any additional provisioned capacity at all.
