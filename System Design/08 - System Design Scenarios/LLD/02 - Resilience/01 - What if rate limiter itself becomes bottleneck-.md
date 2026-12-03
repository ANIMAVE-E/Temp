# What if rate limiter itself becomes bottleneck?

*LLD › Resilience*

Difficulty: **Hard** · Read: 8 min · Tags: rate-limiter, distributed, fail-open

> Distributed rate limiter with Redis, fail-open strategy, and local token bucket as first layer.

Source: https://algorithmxlr8.io/system-design-scenario/lld-rate-limiter-bottleneck

#### **Interviewer:**

What if the rate limiter itself becomes a bottleneck?

#### **Himanshu:**

If the rate limiter itself becomes a bottleneck, then instead of protecting the system, it can start slowing down the entire application.

This happens because every incoming request may first pass through the rate limiter before reaching the actual service.

So if the limiter becomes overloaded:

- request latency increases
- throughput decreases
- valid requests may get delayed or rejected

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a public API platform handling millions of requests per second.

Before processing requests, every API call checks Redis-based rate limiting.

Now suppose traffic suddenly spikes heavily.

If the Redis server handling rate limiting becomes overloaded:

- all requests wait for rate-limit checks
- API latency increases
- some requests timeout

Even though the actual backend services may still be healthy, the rate limiter itself becomes the bottleneck.

#### **Interviewer:**

Why does this happen?

#### **Himanshu:**

Because centralized systems can become overloaded under very high traffic.

If every request depends on one shared rate-limiter service or datastore, that component may receive massive load.

For example:

- too many Redis operations
- network contention
- lock contention
- synchronous validation delays

can slow down request processing significantly.

#### **Interviewer:**

So how do companies solve this problem?

#### **Himanshu:**

One common approach is distributing the rate limiter.

Instead of one central limiter, traffic is spread across multiple nodes or partitions.

This improves scalability and reduces single-point bottlenecks.

#### **Interviewer:**

Can local in-memory rate limiting help?

#### **Himanshu:**

Yes.

Some systems use local in-memory counters for faster decisions.

This reduces network calls and improves performance significantly.

But local rate limiting may sacrifice some global accuracy because different servers maintain separate counters.

#### **Interviewer:**

What other optimizations are commonly used?

#### **Himanshu:**

Companies often:

- use efficient algorithms like token bucket
- batch operations
- shard rate-limit data
- cache counters temporarily

The goal is reducing overhead while still controlling abuse properly.

#### **Interviewer:**

Can rate limiting fail open or fail closed?

#### **Himanshu:**

Yes.

If the limiter itself becomes unavailable:

- fail-open means requests continue without rate limiting
- fail-closed means requests get blocked completely

Different systems choose differently depending on security and business requirements.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I saw situations where centralized rate-limiting infrastructure started slowing down during traffic spikes because too many requests were hitting Redis simultaneously.

We improved scalability by optimizing request patterns, reducing unnecessary checks, and distributing load more efficiently.

After that, latency became much more stable.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Even protective systems like rate limiters must scale properly.

Otherwise the component designed to protect the system can itself become the bottleneck.

So distributed systems should always design rate limiting with scalability, fault tolerance, and low-latency performance in mind.
