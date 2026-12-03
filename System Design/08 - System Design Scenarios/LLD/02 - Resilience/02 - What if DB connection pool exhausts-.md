# What if DB connection pool exhausts?

*LLD › Resilience*

Difficulty: **Hard** · Read: 8 min · Tags: connection-pool, pgbouncer, circuit-breaker

> Pool sizing, PgBouncer, circuit breaker on exhaustion, async DB drivers, and connection validation.

Source: https://algorithmxlr8.io/system-design-scenario/lld-db-connection-pool-exhausts

#### **Interviewer:**

What if the database connection pool gets exhausted?

#### **Himanshu:**

If the database connection pool gets exhausted, then new requests cannot get database connections to execute queries.

As a result, requests start waiting, API latency increases, and eventually some requests may timeout or fail completely.

This is a very common issue in high-traffic systems.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an API server with a database connection pool size of 100.

Normally, requests take a connection, execute queries quickly, and return the connection back to the pool.

Now suppose traffic suddenly increases or some database queries become very slow.

Connections stay occupied for a long time.

Eventually all connections become busy.

Now new incoming requests cannot get free connections and must wait.

Slowly:

- response time increases
- request queues grow
- APIs may start timing out

Even though the database itself is still running, the application becomes slow because connections are exhausted.

#### **Interviewer:**

Why does this happen?

#### **Himanshu:**

Usually because of:

- slow queries
- traffic spikes
- long-running transactions
- connection leaks

Sometimes applications forget to release connections properly, so the pool slowly gets exhausted over time.

#### **Interviewer:**

Why is this dangerous?

#### **Himanshu:**

Because most requests depend on database access.

If connections are unavailable, requests start blocking and the slowdown spreads across the system.

Eventually even healthy services may become slow because they are waiting for database resources.

#### **Interviewer:**

So how do companies solve this problem?

#### **Himanshu:**

The main focus is reducing database pressure.

Companies optimize queries, improve indexing, add caching, and tune connection pool settings carefully.

If traffic is very high, they may also use read replicas or scale services horizontally.

#### **Interviewer:**

Can connection leaks create this issue too?

#### **Himanshu:**

Yes, very commonly.

If connections are not closed properly after usage, they remain occupied forever.

Gradually the pool becomes exhausted even under normal traffic.

That is why proper connection cleanup is extremely important.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I once saw an API becoming very slow because some database queries were taking too long and connections stayed occupied.

As traffic increased, the connection pool became exhausted and requests started timing out.

We solved it by optimizing queries and tuning pool settings properly.

After that, system stability improved significantly.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Database connections are limited resources.

If they remain busy for too long, the entire application can slow down very quickly.

So systems should always focus on efficient query handling, proper connection management, and monitoring to avoid connection pool exhaustion.
