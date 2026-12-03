# What if third-party service fails randomly?

*LLD › Resilience*

Difficulty: **Hard** · Read: 9 min · Tags: circuit-breaker, retry, bulkhead

> Circuit breaker, retry with exponential backoff, bulkhead isolation, and fallback responses.

Source: https://algorithmxlr8.io/system-design-scenario/lld-third-party-fails-randomly

#### **Interviewer:**

What if a third-party service fails randomly?

#### **Himanshu:**

If a third-party service fails randomly, then our system may also start behaving unpredictably because many workflows depend on external APIs.

This is very common in distributed systems because external services are outside our control.

Sometimes they may:

- become slow
- timeout
- return errors
- fail intermittently

And even small instability in external dependencies can affect user experience significantly.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application using a third-party payment gateway.

Most of the time, payments work correctly.

But sometimes the payment API randomly:

- times out
- returns 500 errors
- responds very slowly

Now users may experience:

- failed payments
- delayed confirmations
- duplicate retries

Even though our own backend is healthy, the external dependency creates instability in the system.

#### **Interviewer:**

Why are random failures difficult to handle?

#### **Himanshu:**

Because they are inconsistent.

The service may work perfectly for some requests and fail for others.

This makes debugging difficult because:

- failures are not always reproducible
- logs may look normal sometimes
- traffic spikes may increase failure frequency

So systems must always assume external services are unreliable.

#### **Interviewer:**

So how do companies handle such failures?

#### **Himanshu:**

One important approach is retries with proper limits.

Sometimes failures are temporary, so retrying after a short delay can succeed.

But retries should be controlled carefully because excessive retries can overload the third-party service even more.

#### **Interviewer:**

Can timeouts help here?

#### **Himanshu:**

Absolutely.

The system should never wait forever for a third-party response.

If the dependency becomes slow, requests should fail fast after a timeout instead of blocking threads for too long.

This protects the overall system from cascading failures.

#### **Interviewer:**

What is the role of circuit breakers here?

#### **Himanshu:**

Circuit breakers help prevent repeated calls to an unhealthy service.

For example, if failures increase continuously, the circuit breaker temporarily stops sending requests to that service.

Instead of wasting resources waiting for failures again and again, the system fails fast and recovers later when the dependency becomes healthy again.

#### **Interviewer:**

Can fallback mechanisms help?

#### **Himanshu:**

Yes.

Sometimes systems provide fallback behavior instead of failing completely.

For example:

- return cached data
- queue requests for later processing
- disable non-critical features temporarily

This improves user experience during dependency failures.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I worked on systems where third-party APIs occasionally became slow or unstable during peak traffic.

Initially, this caused latency spikes and thread blocking issues.

We solved it by adding:

- proper timeouts
- retries with backoff
- circuit breakers
- fallback handling

After that, the system became much more resilient during external failures.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, third-party services will eventually fail or behave unpredictably.

So systems should never assume external dependencies are always reliable.

Good system design focuses on isolation, retries, timeouts, circuit breakers, and graceful degradation so failures in one dependency do not bring down the entire system.
