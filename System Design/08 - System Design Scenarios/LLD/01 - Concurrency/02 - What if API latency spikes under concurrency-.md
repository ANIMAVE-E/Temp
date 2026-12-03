# What if API latency spikes under concurrency?

*LLD › Concurrency*

Difficulty: **Hard** · Read: 9 min · Tags: lock-contention, thread-pool, backpressure

> Lock contention, thread pool tuning, async non-blocking I/O, and profiling under load.

Source: https://algorithmxlr8.io/system-design-scenario/lld-api-latency-spikes

#### **Interviewer:**

What if API latency spikes under concurrency?

#### **Himanshu:**

If API latency spikes under concurrency, it usually means the API works fine under normal traffic but becomes slow when many users hit it at the same time.

This is a very common scalability problem in distributed systems.

Under heavy concurrency, response time increases because too many requests start competing for limited resources like CPU, memory, database connections, threads, and network bandwidth.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a ticket booking application.

Normally, when a small number of users access the system, the API responds quickly.

But suppose a concert ticket sale starts and suddenly lakhs of users hit the booking API at the same time.

Now:

- database connections increase heavily
- request queues start building
- threads become busy
- external services also slow down

As a result, an API that normally responds in 100ms may suddenly start taking several seconds.

This is called latency spike under concurrency.

#### **Interviewer:**

Why does latency increase when concurrency increases?

#### **Himanshu:**

Because system resources are limited.

Every request needs some resources to complete its work.

Under normal traffic, resources are usually enough.

But under high concurrency, many requests start waiting for the same resources.

For example:

- threads may wait for database connections
- queries may wait for locks
- requests may wait inside queues

This waiting time slowly increases overall response time.

#### **Interviewer:**

Can databases become the bottleneck here?

#### **Himanshu:**

Yes, very often.

Databases are one of the biggest bottlenecks during high concurrency.

Sometimes:

- slow queries
- missing indexes
- too many concurrent connections
- lock contention

can increase latency significantly.

Even if application servers are healthy, a slow database can affect the entire API.

#### **Interviewer:**

So how do you solve this problem?

#### **Himanshu:**

The first step is identifying the actual bottleneck.

Sometimes the issue is in the database, sometimes in thread pools, caching, external APIs, or network calls.

Once identified, we optimize that specific layer.

For example, we may:

- optimize queries
- add caching
- reduce blocking operations
- scale services horizontally
- tune connection pools properly

The solution depends on where the slowdown is happening.

#### **Interviewer:**

How does caching help in this situation?

#### **Himanshu:**

Caching reduces repeated work.

For example, if thousands of users request the same product data, instead of hitting the database every time, the system can return data directly from Redis or in-memory cache.

This reduces database load and improves response time significantly.

Caching is one of the most effective ways to handle high concurrency.

#### **Interviewer:**

Can thread exhaustion also increase latency?

#### **Himanshu:**

Yes.

If all server threads become busy waiting for slow operations like database calls or external APIs, then new incoming requests must wait until threads become free.

This increases queue waiting time and overall latency becomes much higher.

That is why asynchronous and non-blocking processing become very important in high-scale systems.

#### **Interviewer:**

How do companies monitor these issues in production?

#### **Himanshu:**

Companies usually monitor metrics like API latency, CPU usage, database query time, thread pool usage, and request queue size.

They also track metrics like P95 and P99 latency because average latency may look normal even when some users experience huge delays.

These metrics help identify real bottlenecks during heavy traffic.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

During high traffic periods, I noticed one API becoming very slow only under concurrent load.

After investigation, we found that database connection pools were getting exhausted and some queries were taking too long.

We optimized the queries, improved caching, and tuned connection pool settings.

After that, latency became much more stable even during traffic spikes.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

A system that performs well under low traffic may still struggle under high concurrency.

So while designing APIs, we should always think about scalability, resource contention, database performance, caching, and concurrency handling.

Because scalability is not only about handling more requests.

It is about handling more requests while still keeping latency stable.
