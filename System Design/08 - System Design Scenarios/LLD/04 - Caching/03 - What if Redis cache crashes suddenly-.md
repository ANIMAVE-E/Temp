# What if Redis cache crashes suddenly?

*LLD › Caching*

Difficulty: **Medium** · Read: 7 min · Tags: redis, sentinel, fallback

> Fallback to DB, Redis persistence (RDB/AOF), Sentinel for HA, and graceful degradation patterns.

Source: https://algorithmxlr8.io/system-design-scenario/lld-redis-crashes

#### **Interviewer:**

What if Redis cache crashes suddenly?

#### **Himanshu:**

If Redis crashes suddenly, then applications may temporarily lose access to cached data, session storage, rate-limiting counters, or queued information depending on how Redis is being used.

This can increase pressure on backend systems because traffic that was previously handled by Redis may suddenly hit databases or APIs directly.

As a result:

- API latency may increase
- database load may spike
- sessions may get affected
- some requests may fail temporarily

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application using Redis for product caching.

Normally, product details are fetched quickly from Redis instead of querying the database every time.

Now suppose Redis crashes suddenly.

Immediately:

- cache becomes unavailable
- all requests start hitting the database directly
- database query load increases massively

If traffic is high, the database may also start slowing down because it was never designed to handle all requests directly.

So one Redis failure can indirectly affect the whole system.

#### **Interviewer:**

Why is Redis so commonly used in distributed systems?

#### **Himanshu:**

Because Redis is extremely fast.

It is commonly used for:

- caching
- session management
- rate limiting
- pub-sub messaging
- distributed locks
- queues

It helps reduce load on databases and improves overall system performance significantly.

#### **Interviewer:**

What problems can happen if Redis stores sessions?

#### **Himanshu:**

If Redis stores user sessions and crashes without persistence or replication, users may get logged out suddenly because session data disappears.

This can affect user experience badly, especially in large applications with millions of active sessions.

#### **Interviewer:**

So how do companies handle Redis failures safely?

#### **Himanshu:**

One important approach is Redis replication and high availability.

Companies usually run:

- primary-replica setups
- Redis Sentinel
- Redis Cluster

So if one Redis node fails, another replica can take over automatically.

#### **Interviewer:**

Can persistence help?

#### **Himanshu:**

Yes.

Redis supports persistence mechanisms like:

- RDB snapshots
- AOF logs

These help recover data after crashes.

Without persistence, in-memory data may be lost completely after restart.

#### **Interviewer:**

How do systems prevent database overload during cache crashes?

#### **Himanshu:**

Systems often use:

- rate limiting
- graceful degradation
- fallback strategies
- request throttling

to prevent sudden traffic spikes from overwhelming databases when cache becomes unavailable.

#### **Interviewer:**

Can cache rebuilding create problems too?

#### **Himanshu:**

Yes.

When Redis recovers, many requests may try rebuilding cache simultaneously.

This is called a cache stampede.

If not handled carefully, it can overload databases again.

That is why systems often use staggered cache rebuilding and locking mechanisms.

#### **Interviewer:**

Have you seen Redis-related failures in real projects?

#### **Himanshu:**

Yes.

I saw situations where Redis latency increased heavily during traffic spikes, which indirectly increased database load and API response time.

We improved resilience by adding replication, better monitoring, fallback handling, and optimized cache strategies.

After that, the system became much more stable during cache-related issues.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Redis improves performance significantly, but systems should never assume cache will always be available.

Distributed systems should always be designed so the application can survive cache failures safely without completely depending on Redis for core stability.
