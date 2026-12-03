# What if one API starts timing out?

*HLD › API*

Difficulty: **Medium** · Read: 8 min · Tags: timeout, retry, slo

> Timeout budgets, deadline propagation, retry with exponential backoff, fallback responses, and SLO alerting.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-api-timeout

#### **Interviewer:**

What if one API in your system starts timing out?

#### **Himanshu:**

An API timing out means it is not returning a response within the expected time, so callers are left waiting. The real danger is not just that one slow API, it is that the slowness can spread. Callers hold their threads and connections while waiting, those resources get exhausted, and services that depend on the slow API start failing too. This is called a cascading failure.

When an API starts timing out we usually see:

- callers pile up waiting for responses
- thread pools and connection pools fill up
- latency rises across every service that depends on it
- the failure spreads upstream until large parts of the system are affected

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine a checkout service that calls a payment API. If the payment API becomes slow, every checkout request waits on it. Soon all the checkout threads are stuck waiting, so the checkout service cannot serve anyone, even users who only want to browse. One slow dependency froze the whole flow.

The timeout in one place quietly turned into an outage everywhere that depends on it.

#### **Interviewer:**

How do you stop one timing out API from taking down everything?

#### **Himanshu:**

- set strict timeouts on every call so a caller never waits forever
- use a circuit breaker that stops calling a failing dependency for a while and fails fast instead
- retry with backoff and jitter, but cap the retries so they do not pile on more load
- isolate dependencies with separate thread pools, called bulkheads, so one slow call cannot consume everything
- return a fallback or degraded response when the dependency is unavailable

#### **Interviewer:**

Can you explain the circuit breaker idea?

#### **Himanshu:**

Yes. A circuit breaker watches calls to a dependency. When failures or timeouts cross a threshold, it opens, and for a cooldown period all calls fail immediately instead of waiting and timing out. This protects the caller from wasting resources on a dependency that is clearly unhealthy. After the cooldown it lets a few test calls through, and if they succeed it closes again and resumes normal traffic.

The breaker turns slow, resource draining failures into fast, cheap failures, which keeps the rest of the system alive.

#### **Interviewer:**

Why are timeouts and bulkheads so important together?

#### **Himanshu:**

A timeout bounds how long any single call can hurt you, and a bulkhead bounds how much of your capacity a single dependency can consume. Together they make sure that even a completely dead dependency only degrades the features that need it, instead of freezing the entire service.

#### **Interviewer:**

How do you detect it?

#### **Himanshu:**

- monitor latency percentiles and timeout counts per dependency
- track thread pool and connection pool saturation
- watch error rates climbing across dependent services
- alert when circuit breakers open

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

A timing out API is dangerous because the slowness can cascade and exhaust the resources of everything that calls it.

To contain it I would:

- put strict timeouts on every external call
- use circuit breakers to fail fast on unhealthy dependencies
- retry carefully with backoff, jitter, and a hard limit
- isolate dependencies with bulkheads so one cannot starve the rest
- serve fallbacks so the user still gets a degraded but working experience

The goal is to make one slow dependency a small, contained problem instead of a full outage.
