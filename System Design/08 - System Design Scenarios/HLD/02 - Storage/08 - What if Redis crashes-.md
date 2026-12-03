# What if Redis crashes?

*HLD › Storage*

Difficulty: **Medium** · Read: 8 min · Tags: redis, sentinel, failover

> Redis persistence (RDB/AOF), Redis Sentinel, Redis Cluster failover, and fallback to origin DB.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-redis-crashes

#### **Interviewer:**

What if Redis crashes?

#### **Himanshu:**

If Redis crashes, then applications may temporarily lose access to cached data, sessions, rate limits, or queues depending on how Redis is being used.

This can increase pressure on backend systems because requests that were earlier handled by Redis may suddenly hit databases directly.

As a result:

- API latency may increase
- databases may become overloaded
- some requests may fail temporarily

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application using Redis for product caching.

Normally product details are served quickly from Redis instead of querying the database every time.

Now suppose Redis suddenly crashes.

Immediately all requests start hitting the database directly.

Under high traffic:

- database load increases heavily
- queries become slower
- API response time increases

Even though the database itself is healthy, the sudden cache loss creates extra pressure on the system.

#### **Interviewer:**

What if Redis stores sessions?

#### **Himanshu:**

Then users may get logged out suddenly if session data is lost.

This can affect user experience badly, especially in large applications with millions of active users.

#### **Interviewer:**

So how do companies handle Redis failures?

#### **Himanshu:**

The main solution is high availability.

Companies usually use:

- Redis replication
- Redis Sentinel
- Redis Cluster

so if one Redis node fails, another replica can take over automatically.

#### **Interviewer:**

Can Redis recover data after restart?

#### **Himanshu:**

Yes.

Redis supports persistence mechanisms like snapshots and append-only logs.

These help recover data after crashes.

Without persistence, in-memory data may be lost completely.

#### **Interviewer:**

Can Redis recovery also create problems?

#### **Himanshu:**

Yes.

When Redis comes back online, many requests may try rebuilding cache together.

This can overload the database temporarily.

This situation is called cache stampede.

#### **Interviewer:**

Have you seen Redis-related issues in real projects?

#### **Himanshu:**

Yes.

I saw situations where Redis latency increased heavily during traffic spikes, which indirectly increased database load and API latency.

We improved stability by adding replication, better monitoring, and safer cache handling strategies.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Redis improves performance significantly, but systems should never assume cache will always be available.

Applications should always be designed so they can survive cache failures safely without completely depending on Redis.
