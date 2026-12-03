# What if one service retries infinitely and floods another service?

*LLD › Resilience*

Difficulty: **Hard** · Read: 9 min · Tags: retry-storm, circuit-breaker, backoff

> Exponential backoff, retry budgets, circuit breaker pattern, and jitter to prevent retry storms.

Source: https://algorithmxlr8.io/system-design-scenario/lld-service-retries-flood

#### **Interviewer:**

What if one service retries infinitely and floods another service?

#### **Himanshu:**

If one service retries infinitely, it can overload another already struggling service and make the situation much worse.

Instead of helping recovery, uncontrolled retries increase traffic continuously and may create cascading failures across the system.

This is a very common problem in distributed systems.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a payment service becoming slow because of database issues.

Now another service trying to call the payment API starts retrying automatically whenever requests fail.

Suppose thousands of requests are already coming every second.

If every failed request retries endlessly, the payment service suddenly receives massive extra traffic on top of its existing load.

Now:

- latency increases further
- queues start growing
- thread pools become exhausted
- more requests begin failing

Eventually the payment service may completely collapse, and other dependent services may also start failing.

#### **Interviewer:**

Why is infinite retry dangerous?

#### **Himanshu:**

Because retries multiply traffic very quickly.

A failing service usually needs less pressure and recovery time.

But infinite retries do the opposite they continuously send more requests to an already unhealthy system.

So failures spread instead of recovering.

#### **Interviewer:**

So how do companies prevent this problem?

#### **Himanshu:**

Retries should always have limits.

Systems usually use retry count limits, exponential backoff, and timeout handling.

Instead of retrying continuously, requests wait before retrying again.

This reduces pressure on the unhealthy service.

#### **Interviewer:**

What is exponential backoff?

#### **Himanshu:**

It means retry delay increases gradually after every failure.

For example, instead of retrying immediately again and again, the system waits longer between retries.

This gives the failing service time to recover.

#### **Interviewer:**

Can circuit breakers help too?

#### **Himanshu:**

Yes.

Circuit breakers stop sending requests temporarily when failures become too high.

Instead of endlessly retrying a failing dependency, the system fails fast and protects overall stability.

#### **Interviewer:**

Have you seen similar issues in real projects?

#### **Himanshu:**

Yes.

I saw situations where aggressive retries increased load on already slow services during peak traffic.

Initially retries were added to improve reliability, but they actually worsened the outage.

We solved it by adding retry limits, backoff strategies, and circuit breakers.

After that, failures became much more controlled.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Retries are useful, but uncontrolled retries can become dangerous.

In distributed systems, recovery mechanisms themselves should be designed carefully.

Otherwise one small failure can quickly spread across the entire platform because of excessive retry traffic.
