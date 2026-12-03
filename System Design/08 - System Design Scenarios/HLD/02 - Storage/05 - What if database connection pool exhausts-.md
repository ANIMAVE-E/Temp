# What if database connection pool exhausts?

*HLD › Storage*

Difficulty: **Hard** · Read: 9 min · Tags: connection-pool, pgbouncer, proxysql

> Connection pool sizing, PgBouncer/ProxySQL pooling, circuit breaker on pool exhaustion, and async DB drivers.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-db-connection-pool-exhausts

#### **Interviewer:**

What if the database connection pool gets exhausted?

#### **Himanshu:**

If the database connection pool gets exhausted, then new requests cannot get database connections to execute queries.

As a result, requests start waiting in queues, API latency increases, and eventually some requests may timeout or fail completely.

This is a very common production issue in high-traffic systems.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an API server with a database connection pool size of 100.

Normally:

- requests borrow a connection
- execute queries quickly
- return the connection back to the pool

Now suppose suddenly heavy traffic arrives or some queries become very slow.

Connections stay occupied for a long time.

Eventually all 100 connections become busy.

Now new incoming requests cannot get free connections and must wait.

As traffic keeps increasing:

- request queues grow
- latency spikes
- APIs may start failing

Even though the database itself is still running, the application becomes slow because connections are exhausted.

#### **Interviewer:**

Why does connection pool exhaustion happen?

#### **Himanshu:**

There can be multiple reasons.

For example:

- slow database queries
- traffic spikes
- connection leaks
- long-running transactions
- too many concurrent requests

Sometimes applications forget to release connections properly, which slowly exhausts the pool over time.

#### **Interviewer:**

Why is this dangerous for the entire system?

#### **Himanshu:**

Because most application requests depend on database access.

If connections are unavailable:

- APIs start blocking
- thread pools become busy waiting
- retries increase system load further

Eventually the slowdown can spread across the entire application and create cascading failures.

#### **Interviewer:**

So how do companies handle this problem?

#### **Himanshu:**

The first step is identifying the root cause.

If queries are slow, they should be optimized properly.

If traffic is too high, systems may:

- scale application servers
- optimize database indexing
- add caching
- use read replicas

The goal is reducing unnecessary database pressure.

#### **Interviewer:**

Can connection leaks cause this issue?

#### **Himanshu:**

Yes, very commonly.

If the application does not close database connections properly after use, connections remain occupied forever.

Gradually the pool becomes exhausted even under normal traffic.

That is why proper connection cleanup is extremely important.

#### **Interviewer:**

How do teams monitor connection pool health?

#### **Himanshu:**

Teams usually monitor:

- active connections
- idle connections
- query execution time
- connection wait time
- timeout rates

If active connections continuously stay near maximum limits, it is usually a warning sign.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I once saw an API becoming very slow during peak traffic because some database queries were taking too long and connections remained occupied.

As a result, the connection pool became exhausted and new requests started timing out.

We solved it by optimizing queries, improving indexing, and tuning pool settings carefully.

After that, system stability improved significantly.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Database connections are limited and extremely valuable resources.

If connections remain occupied for too long, the entire application can slow down quickly.

So systems should always focus on efficient query design, proper connection management, monitoring, and caching to prevent connection pool exhaustion under heavy traffic.
