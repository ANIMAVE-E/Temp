# What if hot partition issue happens?

*HLD › Storage*

Difficulty: **Hard** · Read: 11 min · Tags: partition-key, salting, cassandra

> Partition key design, salting/hashing keys, split-partition strategies, and adaptive partitioning in DynamoDB/Cassandra.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-hot-partition

#### **Interviewer:**

What if a hot partition issue happens?

#### **Himanshu:**

A hot partition happens when one database partition or shard starts receiving much more traffic than others.

As a result, one partition becomes overloaded while the rest of the system remains underutilized.

This can cause:

- slow queries
- high latency
- increased CPU usage
- uneven load distribution

Even though the database is distributed, one overloaded partition can still become the bottleneck.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a social media platform using user ID based partitioning.

Normally traffic is distributed across many partitions.

Now suppose one celebrity suddenly becomes viral and millions of users continuously access that account’s:

- posts
- comments
- profile data

All these requests hit the same partition because the celebrity’s data exists there.

Now that partition becomes overloaded while other partitions remain mostly idle.

This is called a hot partition problem.

#### **Interviewer:**

Why does this happen?

#### **Himanshu:**

Because real-world traffic is rarely evenly distributed.

Some users, products, or regions become much more popular than others.

If partitioning strategy does not distribute traffic properly, certain partitions receive disproportionately high load.

#### **Interviewer:**

Why is this dangerous for scalability?

#### **Himanshu:**

Because scalability becomes limited by the busiest partition.

Even if most partitions are healthy, one overloaded partition can still slow down the overall system significantly.

#### **Interviewer:**

So how do companies solve hot partition problems?

#### **Himanshu:**

The first step is choosing a better partition key.

A good partition key should distribute both data and traffic evenly.

Sometimes hashing techniques are used to avoid concentrating requests on a single partition.

#### **Interviewer:**

Can caching help here too?

#### **Himanshu:**

Yes.

Highly popular data is often cached using Redis or CDN so repeated requests do not continuously hit the same database partition.

This reduces pressure significantly.

#### **Interviewer:**

Can repartitioning solve the issue?

#### **Himanshu:**

Yes, but it can be complex.

Data may need to be redistributed across new partitions to rebalance load.

At very large scale, moving live data safely without downtime becomes challenging.

#### **Interviewer:**

Have you seen similar issues in real projects?

#### **Himanshu:**

Yes.

I saw situations where certain datasets received much heavier traffic than others, causing one partition to slow down significantly.

We improved the system by optimizing partition strategy and adding caching for highly accessed data.

After that, load distribution became much more balanced.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Distributing data alone is not enough.

Traffic distribution also matters.

If one partition becomes overloaded, the benefits of horizontal scaling reduce significantly.

So partition strategy, caching, and continuous traffic monitoring are extremely important in large-scale distributed systems.
