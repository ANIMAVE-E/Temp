# What if one microservice becomes slow?

*HLD › Scalability*

Difficulty: **Medium** · Read: 9 min · Tags: circuit-breaker, bulkhead, tracing

> Timeouts, bulkhead pattern, circuit breakers, async fallbacks, and distributed tracing to isolate slow services.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-microservice-slow

#### **Interviewer:**

What if one microservice becomes slow?

#### **Himanshu:**

If one microservice becomes slow, then it can affect many other services that depend on it.

In microservice architecture, services are connected to each other through APIs or messaging systems.

So even if only one service becomes slow, the delay can spread across the system and increase overall response time.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application.

When a user places an order, multiple services work together:

- order service
- payment service
- inventory service
- notification service

Now suppose the inventory service becomes very slow because of database issues.

Even though other services are healthy, the order service may still wait for inventory confirmation before completing the request.

As a result:

- checkout becomes slow
- API latency increases
- users may experience timeouts

So one slow microservice can affect the entire user flow.

#### **Interviewer:**

Why is this dangerous in distributed systems?

#### **Himanshu:**

Because delays can create cascading failures.

For example:

- threads remain blocked waiting for slow responses
- request queues start growing
- retries increase traffic further
- dependent services also become overloaded

Eventually, the slowdown spreads through the system even though the original issue started in only one service.

#### **Interviewer:**

So how do companies handle slow microservices?

#### **Himanshu:**

One important approach is using proper timeouts.

A service should never wait forever for another service response.

If a dependency becomes too slow, the request should fail fast instead of blocking resources indefinitely.

#### **Interviewer:**

Can circuit breakers help here?

#### **Himanshu:**

Yes.

Circuit breakers temporarily stop requests to unhealthy services when failure or latency becomes too high.

Instead of repeatedly waiting for slow responses, the system fails fast and protects overall stability.

After some time, it checks whether the service has recovered.

#### **Interviewer:**

Can fallback mechanisms help too?

#### **Himanshu:**

Definitely.

Sometimes systems return:

- cached data
- partial responses
- degraded functionality

instead of failing completely.

For example, if recommendation service becomes slow, the product page may still load without recommendations.

This improves user experience during partial failures.

#### **Interviewer:**

Can asynchronous communication reduce this issue?

#### **Himanshu:**

Yes.

Some operations are moved to queues or background processing instead of blocking user requests directly.

For example:

- sending notifications
- analytics updates
- report generation

This keeps core APIs responsive even if some services are slower temporarily.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I once saw a third-party dependency causing one microservice to respond very slowly during peak traffic.

Because other services depended on it, API latency increased across the system.

We solved it using:

- proper timeouts
- circuit breakers
- retries with limits
- fallback responses

After that, the system became much more resilient during dependency slowdowns.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In microservice architecture, every service can potentially affect others.

So systems should always assume dependencies may become slow or fail unexpectedly.

Good distributed system design focuses on isolation, timeout handling, circuit breakers, retries, and graceful degradation to prevent one slow service from impacting the entire platform.
