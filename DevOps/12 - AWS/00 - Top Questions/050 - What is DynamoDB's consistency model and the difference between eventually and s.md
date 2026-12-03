# What is DynamoDB's consistency model and the difference between eventually and strongly consistent reads

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-dynamodbs-consistency-model-and-the-difference-between-eventually-and-strongly-consistent-reads

#### **Interviewer:**

What is DynamoDB's consistency model and the difference between eventually and strongly consistent reads?

#### **Himanshu:**

DynamoDB replicates data across multiple locations and lets you choose between eventual and strong consistency per read request.

An eventually consistent read might return slightly stale data while a strongly consistent read always returns the latest committed write.

#### **Interviewer:**

Why would anyone choose the eventually consistent option given that strongly consistent reads sound strictly better?

#### **Himanshu:**

- Eventually consistent reads offer higher throughput and lower latency than strongly consistent ones
- They also cost less in terms of read capacity consumption for the same request
- Many workloads can tolerate brief staleness in exchange for that performance and cost benefit

#### **Interviewer:**

What kind of workload would specifically require strongly consistent reads despite the extra cost?

#### **Himanshu:**

A workload where reading stale data right after a write would cause a real correctness problem for the application.

A financial balance check right after a transaction is a good example of needing that stronger guarantee.

#### **Interviewer:**

Would you default to strongly consistent reads everywhere to avoid ever worrying about staleness?

#### **Himanshu:**

No defaulting to strong consistency everywhere wastes capacity and latency for the many cases that do not need it.

Choosing per request based on real requirements gives better overall performance than a blanket conservative default.

#### **Interviewer:**

Have you had to choose strongly consistent reads for a specific operation after eventual consistency caused a real problem?

#### **Himanshu:**

Yes a workflow read a record immediately after writing it and occasionally got a stale value under eventual consistency.

Switching that specific read to strongly consistent eliminated the intermittent bug while leaving other unaffected reads unchanged.

It reinforced why this choice should be made deliberately per access pattern rather than applied uniformly across a whole application.
