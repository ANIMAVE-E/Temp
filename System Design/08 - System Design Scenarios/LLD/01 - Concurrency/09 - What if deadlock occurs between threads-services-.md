# What if deadlock occurs between threads/services?

*LLD › Concurrency*

Difficulty: **Hard** · Read: 10 min · Tags: deadlock, lock-ordering, timeout

> Deadlock detection, lock ordering, timeout-based lock acquisition, and tryLock patterns.

Source: https://algorithmxlr8.io/system-design-scenario/lld-deadlock

#### **Interviewer:**

What if deadlock occurs between threads or services?

#### **Himanshu:**

If deadlock happens, then two or more threads or services keep waiting for each other forever, and none of them can move forward.

As a result, parts of the system become stuck even though the application itself is still running.

This can slow down requests, block workflows, and eventually affect the entire system.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine two services in an e-commerce system.

Service A holds a lock on inventory data and waits for payment confirmation from Service B.

At the same time, Service B holds a payment-related lock and waits for inventory confirmation from Service A.

Now both services are waiting for each other.

Neither releases its resource, so the workflow becomes permanently stuck.

The same thing can happen inside applications with threads and shared resources.

#### **Interviewer:**

Why does deadlock happen?

#### **Himanshu:**

Usually because multiple threads or services acquire resources in different orders.

If each one holds one resource while waiting for another, circular dependency gets created.

Once this cycle forms, progress stops completely.

#### **Interviewer:**

Why is deadlock dangerous?

#### **Himanshu:**

Because requests may hang forever.

Over time:

- thread pools become blocked
- queues start growing
- system throughput decreases

In high-traffic systems, even a small deadlock can eventually impact many users.

#### **Interviewer:**

So how do companies prevent deadlocks?

#### **Himanshu:**

One common approach is maintaining consistent lock ordering.

If all threads acquire resources in the same order, circular waiting situations become much less likely.

Timeouts are also important.

Instead of waiting forever, operations fail after a certain duration and release resources safely.

#### **Interviewer:**

Can distributed systems make deadlocks harder?

#### **Himanshu:**

Yes.

Because distributed systems involve:

- multiple services
- network delays
- distributed locks
- asynchronous communication

Debugging becomes much more difficult compared to local thread deadlocks.

#### **Interviewer:**

How do teams detect deadlocks in production?

#### **Himanshu:**

Usually through monitoring and thread analysis.

If requests suddenly stop progressing while resources remain locked, it may indicate deadlock situations.

Teams also monitor blocked threads and long-running transactions carefully.

#### **Interviewer:**

Have you seen similar issues in real projects?

#### **Himanshu:**

Yes.

I saw situations where multiple services waited on shared resources in conflicting order, causing workflows to stall under heavy traffic.

We solved it by improving lock ordering, reducing lock duration, and adding timeout handling.

After that, system stability improved significantly.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Deadlocks are dangerous because systems may appear alive while actual work stops progressing.

So applications should always use careful lock management, timeout handling, and minimal shared resource dependency to avoid deadlock situations in large distributed systems.
