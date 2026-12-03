# What if one API dependency becomes slow?

*LLD › Resilience*

Difficulty: **Medium** · Read: 8 min · Tags: timeout, circuit-breaker, fallback

> Timeouts, circuit breaker, bulkhead isolation, async fallback, and cached stale responses.

Source: https://algorithmxlr8.io/system-design-scenario/lld-api-dependency-slow

#### **Interviewer:**

What if one API dependency becomes slow?

#### **Himanshu:**

If one API dependency becomes slow, then it can slow down the entire system because many services may be waiting for that API response before continuing their work.

This is a very common problem in distributed systems because modern applications depend heavily on external APIs and microservices.

For example:

- payment gateways
- authentication services
- recommendation engines
- third-party APIs
- notification services

If even one important dependency becomes slow, response time across the system can increase significantly.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application.

When a user places an order, the backend may call multiple services:

- payment service
- inventory service
- delivery service
- notification service

Now suppose the payment API suddenly becomes very slow.

Even if all other services are healthy, the order API may still remain stuck waiting for the payment response.

As a result:

- users experience slow checkout
- requests start timing out
- retries increase
- system load becomes higher

And under heavy traffic, this problem can spread across the entire system.

#### **Interviewer:**

Why is one slow dependency so dangerous?

#### **Himanshu:**

Because in distributed systems, services are connected to each other.

If one service becomes slow:

- threads remain blocked
- request queues start growing
- CPU and memory usage increase
- retries create additional traffic

Eventually, this can create cascading failures where one slow service starts affecting many other services.

So even a single bottleneck can impact the whole application.

#### **Interviewer:**

So how do we handle slow APIs properly?

#### **Himanshu:**

The first important thing is using timeouts.

A service should never wait forever for another API response.

For example:

- if the API does not respond within a few seconds
- the request should fail fast instead of blocking resources indefinitely

This prevents thread exhaustion and reduces system pressure.

#### **Interviewer:**

What happens after timeout? Do we simply fail the request?

#### **Himanshu:**

Not always.

Sometimes we use fallback mechanisms.

For example:

- return cached data
- show partial results
- skip non-critical features temporarily

Suppose the recommendation service becomes slow.

Instead of failing the entire product page, the system may load the page without recommendations.

This improves user experience even during partial failures.

#### **Interviewer:**

Can retries help in this situation?

#### **Himanshu:**

Yes, but retries should be used carefully.

Retries are useful for temporary failures.

But if the dependency is already overloaded, excessive retries can make the situation worse.

This is called retry storm.

So systems usually use:

- limited retries
- exponential backoff
- jitter

to reduce additional pressure on the dependency.

#### **Interviewer:**

What is a circuit breaker and how does it help?

#### **Himanshu:**

A circuit breaker prevents the system from continuously calling an unhealthy service.

For example:

- if an API keeps failing or responding slowly
- the circuit breaker temporarily stops sending requests to it

Instead of wasting resources waiting for failures again and again, the system fails fast.

After some time, it checks whether the service has recovered.

This helps protect the overall system from cascading failures.

#### **Interviewer:**

Can asynchronous processing also help here?

#### **Himanshu:**

Yes.

Sometimes slow operations are moved to background queues instead of blocking user requests directly.

For example:

- sending emails
- generating reports
- analytics processing

This keeps the main user-facing APIs fast even if some background dependencies are slow.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I once worked on a system where a third-party API suddenly became very slow during peak traffic.

Because our service waited too long for responses, request queues started increasing and API latency became very high.

We solved it by:

- adding proper timeouts
- reducing retry count
- introducing circuit breakers
- using fallback responses in some cases

After that, the system became much more stable even when the dependency slowed down.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, dependencies will eventually become slow or fail.

So systems should always be designed assuming external services are unreliable.

Using:

- timeouts
- retries carefully
- circuit breakers
- fallbacks
- asynchronous processing

helps keep the system stable even during dependency failures.
