# What if database shard becomes hotspot?

*LLD › Storage*

Difficulty: **Hard** · Read: 9 min · Tags: sharding, hotspot, consistent-hashing

> Shard key redesign with salting, virtual nodes, adaptive partitioning, and read-replica offloading.

Source: https://algorithmxlr8.io/system-design-scenario/lld-shard-hotspot

#### **Interviewer:**

What if a database shard becomes a hotspot?

#### **Himanshu:**

If one database shard becomes a hotspot, then that shard starts receiving much more traffic or data compared to other shards.

As a result, even though the database is distributed, one shard becomes overloaded and turns into the bottleneck for the system.

This can cause:

- slow queries
- high CPU usage
- increased latency
- uneven resource utilization

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a social media platform using user ID based sharding.

Normally traffic is distributed across many shards.

Now suppose one celebrity suddenly becomes viral and millions of users continuously access:

- profile data
- posts
- comments
- notifications

All this traffic may hit the same shard because that user’s data exists there.

Now:

- one shard becomes overloaded
- response time increases
- queries slow down

while other shards remain mostly idle.

This is called a hotspot shard problem.

#### **Interviewer:**

Why do hotspot shards happen?

#### **Himanshu:**

Because real-world traffic is rarely evenly distributed.

Some users, products, or regions become much more active than others.

If the shard key is not chosen carefully, traffic may concentrate heavily on certain shards over time.

#### **Interviewer:**

Why is this dangerous for scalability?

#### **Himanshu:**

Because scalability becomes limited by the busiest shard.

Even if 9 shards are healthy, one overloaded shard can still slow down the overall system significantly.

This reduces the benefits of horizontal scaling.

#### **Interviewer:**

So how do companies solve hotspot shard problems?

#### **Himanshu:**

One important solution is choosing a better shard key.

The shard key should distribute both:

- data
- and traffic

as evenly as possible.

Sometimes hashing strategies are used to avoid concentrating requests on specific shards.

#### **Interviewer:**

Can caching help here?

#### **Himanshu:**

Yes, very effectively.

Highly popular data can be served from:

- Redis
- CDN
- in-memory cache

instead of repeatedly hitting the same shard.

This reduces database pressure significantly.

#### **Interviewer:**

Can resharding solve the issue?

#### **Himanshu:**

Yes.

If one shard grows too large, data may be redistributed across additional shards.

This is called resharding.

But moving large live datasets safely without downtime can be complex, so it must be planned carefully.

#### **Interviewer:**

Can read replicas help too?

#### **Himanshu:**

Definitely.

Read-heavy traffic can be distributed across replicas so the primary shard does not handle all requests alone.

This improves scalability for highly accessed data.

#### **Interviewer:**

Have you seen similar issues in real projects?

#### **Himanshu:**

Yes.

I saw situations where certain datasets became extremely popular and one partition started receiving much higher traffic than others.

Initially latency increased only for that partition, but eventually it affected dependent services too.

We improved distribution strategy and added caching to reduce pressure on the hotspot shard.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Sharding improves scalability only when load distribution remains balanced.

If one shard becomes overloaded, the entire system can still slow down even though multiple shards exist.

So choosing the right shard strategy, caching hot data, and monitoring traffic distribution are extremely important in large-scale distributed systems.
