# What if one service causes cascading failures across system?

*LLD › Resilience*

Difficulty: **Hard** · Read: 10 min · Tags: cascading-failure, circuit-breaker, bulkhead

> Circuit breaker at every service boundary, bulkhead isolation, timeout propagation, and graceful degradation.

Source: https://algorithmxlr8.io/system-design-scenario/lld-cascading-failures

#### **Interviewer:**

What if one service causes cascading failures across the system?

#### **Himanshu:**

If one service starts failing and the failure spreads to other services, it is called a cascading failure.

This is very dangerous in distributed systems because services are interconnected.

When one critical service becomes slow or unavailable, dependent services may also start failing one after another.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application where:

- order service
- payment service
- inventory service

all communicate with each other.

Now suppose the payment service becomes very slow because of database issues.

The order service keeps waiting for payment responses.

As traffic increases:

- request queues grow
- threads remain blocked
- retries increase traffic further

Soon the order service also becomes slow.

Then inventory service starts waiting too.

Eventually the slowdown spreads across the platform even though the original issue started in only one service.

#### **Interviewer:**

Why does this happen in distributed systems?

#### **Himanshu:**

Because services depend on each other continuously.

If one dependency becomes unhealthy:

- requests wait longer
- retries increase load
- resources get exhausted

Without proper isolation, failures spread very quickly across connected services.

#### **Interviewer:**

Why are cascading failures dangerous?

#### **Himanshu:**

Because a small issue can eventually impact the entire platform.

Sometimes the original failure is small, but recovery mechanisms, retries, and blocked resources make the outage much larger over time.

#### **Interviewer:**

So how do companies prevent cascading failures?

#### **Himanshu:**

The main approach is failure isolation.

Systems use:

- timeouts
- circuit breakers
- retries with limits
- bulkhead isolation

to stop failures from spreading uncontrollably.

#### **Interviewer:**

How do circuit breakers help?

#### **Himanshu:**

If a service becomes unhealthy, circuit breakers temporarily stop sending requests to it.

Instead of continuously waiting for failures, the system fails fast and protects other services from overload.

#### **Interviewer:**

Can asynchronous processing help too?

#### **Himanshu:**

Yes.

Using queues and async communication reduces tight coupling between services.

This prevents one slow service from immediately blocking the entire request flow.

#### **Interviewer:**

Have you seen similar issues in real projects?

#### **Himanshu:**

Yes.

I saw situations where one slow dependency increased latency across multiple services during heavy traffic.

Retries and blocked threads worsened the situation initially.

We improved stability using proper timeout handling, circuit breakers, and workload isolation.

After that, failures became much more contained.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, failures are unavoidable.

The real challenge is preventing one failure from spreading across the entire platform.

Good system design focuses on isolation, graceful degradation, and controlled recovery so small issues do not become large-scale outages.
