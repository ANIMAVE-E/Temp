# What if retry mechanism causes cascading failures?

*HLD › Scalability*

Difficulty: **Hard** · Read: 10 min · Tags: retry-storm, circuit-breaker, backoff

> Retry storm prevention, exponential backoff, circuit breakers, jitter, and retry budgets per request.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-retry-causes-cascading-failure

#### **Interviewer:**

What if a retry mechanism causes cascading failures?

#### **Himanshu:**

If retries are not controlled properly, they can increase system load instead of helping recovery.

When one service becomes slow or unhealthy, excessive retries from multiple services can create even more traffic and pressure.

Eventually the failure spreads across the system.

This is called a cascading failure.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a payment service becoming slow because of database issues.

Now other services trying to call the payment API start retrying automatically.

Suppose:

- each request retries 3–5 times
- thousands of requests arrive every second

Now the already slow payment service suddenly receives many more requests because of retries.

As a result:

- latency increases further
- thread pools become exhausted
- queues start growing
- more services begin timing out

Eventually the slowdown spreads to the entire platform.

So the retry mechanism itself worsens the outage.

#### **Interviewer:**

Why are retries dangerous during failures?

#### **Himanshu:**

Because retries multiply traffic.

If one failed request creates several additional retry requests, system load increases very quickly under heavy traffic.

Instead of helping recovery, retries can overload already struggling services.

#### **Interviewer:**

So how do companies prevent this problem?

#### **Himanshu:**

Retries should always be controlled carefully.

Companies usually use:

- retry limits
- exponential backoff
- jitter

Instead of retrying immediately again and again, requests wait before retrying.

This reduces sudden traffic spikes.

#### **Interviewer:**

What is exponential backoff?

#### **Himanshu:**

It means retry delay increases gradually after every failure.

For example:

- first retry after 1 second
- next after 2 seconds
- then 4 seconds

This gives the unhealthy service time to recover instead of overwhelming it continuously.

#### **Interviewer:**

Can circuit breakers help too?

#### **Himanshu:**

Yes.

Circuit breakers stop requests temporarily when failures become too high.

Instead of sending endless retries to an already failing service, the system fails fast and protects overall stability.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I saw situations where aggressive retries increased pressure on already slow services during peak traffic.

Initially the retries were meant to improve reliability, but they actually worsened latency and resource exhaustion.

We solved it using controlled retries, exponential backoff, and circuit breakers.

After that, failures became much more contained.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Retries are useful, but uncontrolled retries can become dangerous during failures.

So distributed systems should always use smart retry strategies with limits, backoff, and failure isolation to prevent one problem from spreading across the entire system.
