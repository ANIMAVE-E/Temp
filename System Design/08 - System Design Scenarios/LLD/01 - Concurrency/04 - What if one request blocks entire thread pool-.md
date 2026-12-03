# What if one request blocks entire thread pool?

*LLD › Concurrency*

Difficulty: **Hard** · Read: 9 min · Tags: thread-isolation, bulkhead, async

> Bulkhead pattern, separate thread pools per downstream, reactive/async I/O, and timeout guards.

Source: https://algorithmxlr8.io/system-design-scenario/lld-one-request-blocks-thread-pool

#### **Interviewer:**

What if one request blocks the entire thread pool?

#### **Himanshu:**

If one request blocks the entire thread pool, then new incoming requests may stop getting processed properly.

This can slow down the whole application even though only a small part of the system is actually problematic.

Thread pools are limited resources.

So if threads remain blocked for too long, the server may eventually run out of free threads to handle new requests.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an API server with a thread pool of 100 threads.

Normally, requests are processed quickly and threads become free again.

Now suppose one API makes a slow external API call that takes 30–40 seconds to respond.

If many such requests arrive together, all threads may become busy waiting for those slow responses.

Now new incoming requests cannot get free threads.

As a result:

- API latency increases
- requests start timing out
- users experience failures

Even though CPU usage may still look normal, the system becomes unresponsive because threads are blocked.

#### **Interviewer:**

Why is blocking threads dangerous?

#### **Himanshu:**

Because blocked threads cannot do any other work.

While waiting for:

- database responses
- external APIs
- file operations
- network calls

the thread stays occupied.

If too many threads remain blocked simultaneously, thread exhaustion happens.

And once the thread pool is exhausted, the application cannot process requests efficiently anymore.

#### **Interviewer:**

So how do we prevent this problem?

#### **Himanshu:**

The first important thing is using proper timeouts.

A request should never wait forever for another service.

If a dependency becomes slow, the thread should fail fast instead of remaining blocked indefinitely.

Another important approach is asynchronous or non-blocking processing.

Instead of blocking threads while waiting, the system can continue handling other requests efficiently.

#### **Interviewer:**

Can one slow dependency affect the entire system?

#### **Himanshu:**

Yes, very easily.

Suppose one external payment API becomes slow.

Now all threads waiting for payment responses may remain blocked.

Eventually:

- request queues grow
- thread pools become exhausted
- other unrelated APIs also become slow

This creates cascading failures across the system.

#### **Interviewer:**

How do companies protect systems from this situation?

#### **Himanshu:**

Companies usually use:

- timeouts
- circuit breakers
- bulkheads
- async processing

For example, bulkhead isolation separates critical workloads into different thread pools.

So even if one service becomes slow, it does not block the entire application.

#### **Interviewer:**

Can monitoring help detect thread pool problems?

#### **Himanshu:**

Absolutely.

Teams usually monitor:

- active thread count
- queue waiting time
- request latency
- timeout rates

If thread usage suddenly spikes and requests start waiting, it often indicates blocking operations or slow dependencies.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I once worked on a service where a slow third-party API caused request threads to remain blocked for a long time.

Under heavy traffic, the thread pool became exhausted and even healthy APIs started responding slowly.

We solved it by adding proper timeouts, reducing blocking calls, and introducing circuit breakers.

After that, the system became much more stable under load.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In high-scale systems, threads are extremely valuable resources.

Even a small blocking operation can create large system-wide impact under heavy traffic.

So systems should always be designed with proper timeout handling, isolation, and non-blocking processing to prevent thread exhaustion and cascading failures.
