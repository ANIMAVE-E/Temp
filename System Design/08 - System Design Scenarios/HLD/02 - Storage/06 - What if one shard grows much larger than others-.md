# What if one shard grows much larger than others?

*HLD › Storage*

Difficulty: **Hard** · Read: 10 min · Tags: shard, rebalancing, virtual-nodes

> Shard rebalancing, consistent hashing with virtual nodes, range vs hash sharding trade-offs.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-shard-imbalance

#### **Interviewer:**

What if one shard grows much larger than others?

#### **Himanshu:**

If one shard becomes much larger or receives much more traffic than other shards, then that shard can become a bottleneck for the entire system.

This problem is called a hot shard or uneven sharding problem.

Even though data is distributed across multiple shards, one overloaded shard may still experience:

- high CPU usage
- slow queries
- increased latency
- storage pressure

while other shards remain mostly underutilized.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a social media platform using user ID based sharding.

Suppose one celebrity suddenly becomes extremely popular and millions of users continuously access that celebrity’s data.

Now all requests related to that user may go to the same shard.

As a result:

- one shard receives massive traffic
- queries become slower
- response time increases

Meanwhile other shards are handling very little traffic.

So overall distribution becomes unbalanced.

#### **Interviewer:**

Why does uneven shard growth happen?

#### **Himanshu:**

Usually because data or traffic distribution is not perfectly uniform.

For example:

- some users are much more active
- some regions generate more traffic
- some keys become extremely popular

If sharding strategy does not distribute load evenly, certain shards may become overloaded over time.

#### **Interviewer:**

Why is this dangerous for scalability?

#### **Himanshu:**

Because scalability becomes limited by the busiest shard.

Even if 9 shards are healthy, one overloaded shard can still slow down the system significantly.

This creates:

- uneven resource utilization
- poor performance
- scaling inefficiency

So balanced distribution is very important in distributed databases.

#### **Interviewer:**

So how do companies solve hot shard problems?

#### **Himanshu:**

One common solution is better shard key design.

The shard key should distribute traffic and data as evenly as possible.

Sometimes companies use:

- hashing
- composite shard keys
- dynamic partitioning

to avoid concentrating too much load on a single shard.

#### **Interviewer:**

Can resharding help?

#### **Himanshu:**

Yes.

If one shard grows too large, data may be redistributed across additional shards.

This process is called resharding.

But resharding can be complex because moving large amounts of live data without downtime is difficult.

#### **Interviewer:**

Can caching reduce hot shard pressure?

#### **Himanshu:**

Definitely.

For highly popular data, caching can reduce direct database load significantly.

For example, frequently accessed celebrity profiles or trending content may be served from Redis or CDN instead of hitting the same shard repeatedly.

#### **Interviewer:**

Have you seen similar scaling issues in real projects?

#### **Himanshu:**

Yes.

I saw situations where certain datasets received disproportionately high traffic compared to others.

Initially, one database partition started becoming slower under load while others remained healthy.

We improved distribution strategy and added caching for hot data, which reduced pressure significantly.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Sharding improves scalability only when data and traffic are distributed properly.

If one shard becomes overloaded, the benefits of horizontal scaling reduce significantly.

So choosing the right shard strategy and continuously monitoring traffic distribution are extremely important for large-scale systems.
