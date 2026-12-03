# What if distributed lock never releases?

*HLD › Storage*

Difficulty: **Hard** · Read: 10 min · Tags: redlock, ttl, deadlock

> Lock TTL, Redlock algorithm, watchdog renewal, lease-based locks, and deadlock detection with fencing.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-distributed-lock-unreleased

#### **Interviewer:**

What if a distributed lock never releases?

#### **Himanshu:**

If a distributed lock never releases, then other services or processes waiting for that lock may remain blocked indefinitely.

This can slow down the entire workflow and sometimes even stop critical operations completely.

In distributed systems, locks are often used to ensure only one process performs a sensitive operation at a time.

So if the lock gets stuck, many requests may start waiting behind it.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an inventory service during flash sale processing.

Suppose one service acquires a distributed lock for a product before updating stock quantity.

Now while holding the lock:

- the server crashes
- network connection breaks
- or the process hangs unexpectedly

If the lock never gets released, then all other services trying to update that product inventory remain blocked.

As a result:

- orders may stop processing
- inventory updates freeze
- users may face failures or delays

Even though the system itself is still running, progress becomes blocked because of the stuck lock.

#### **Interviewer:**

Why is this especially difficult in distributed systems?

#### **Himanshu:**

Because distributed systems involve:

- multiple servers
- network communication
- process failures
- partial outages

Unlike local locks, distributed locks depend on external coordination systems like Redis or ZooKeeper.

If failures happen while holding the lock, cleanup becomes much harder.

#### **Interviewer:**

So how do companies prevent locks from getting stuck forever?

#### **Himanshu:**

One very important solution is lock expiration or TTL (Time To Live).

The lock automatically expires after a fixed duration if it is not released manually.

So even if a server crashes, the lock eventually gets removed automatically.

#### **Interviewer:**

Can automatic expiration create problems too?

#### **Himanshu:**

Yes.

If the TTL is too short, the lock may expire while the process is still working.

Now another process may acquire the same lock simultaneously, which can create data inconsistency.

So choosing proper timeout values is very important.

#### **Interviewer:**

What happens if multiple services try acquiring the same lock repeatedly?

#### **Himanshu:**

Then contention increases.

Services may:

- wait longer
- retry aggressively
- increase load on coordination systems

That is why lock scope should be as small and short-lived as possible.

#### **Interviewer:**

Can deadlock-like situations happen here?

#### **Himanshu:**

Yes.

If different services wait on each other’s locks improperly, distributed deadlock situations can happen.

That is why lock ordering and timeout strategies are important in distributed coordination systems.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I saw situations where background jobs held distributed locks longer than expected because processes became slow or crashed unexpectedly.

Initially, other jobs started waiting indefinitely.

We solved it by adding:

- lock expiration
- monitoring
- retry handling
- safer cleanup logic

After that, stuck locks became much easier to recover from.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Distributed locks are useful, but they must always be designed assuming failures can happen while holding the lock.

So systems should include lock expiration, monitoring, retries, and careful timeout handling to prevent the entire workflow from getting blocked because of one stuck lock.
