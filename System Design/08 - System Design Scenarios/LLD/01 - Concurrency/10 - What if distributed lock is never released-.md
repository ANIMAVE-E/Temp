# What if distributed lock is never released?

*LLD › Concurrency*

Difficulty: **Hard** · Read: 10 min · Tags: redlock, ttl, fencing-token

> Lock TTL, Redlock algorithm, watchdog threads for lease renewal, and fencing tokens.

Source: https://algorithmxlr8.io/system-design-scenario/lld-distributed-lock-unreleased

#### Interviewer:

What if a distributed lock is never released?

#### Himanshu:

If a distributed lock is never released, then other services or threads waiting for that lock may get blocked forever.

This can create serious issues in distributed systems because one stuck lock can stop the entire workflow.

For example:

- orders may stop processing
- payments may remain pending
- scheduled jobs may never run
- resources may stay locked permanently

So handling lock failures properly is very important in distributed systems.

#### Interviewer:

Can you explain this with a simple real-world example?

#### Himanshu:

Sure.

Imagine multiple servers are trying to process the same order.

To avoid duplicate processing, the system uses a distributed lock.

Now Server A acquires the lock and starts processing the order.

But suddenly:

- the server crashes
- network connection breaks
- or the application hangs before releasing the lock

Now the lock still exists, but Server A is no longer working.

When Server B tries to process the same order, it cannot acquire the lock because the system still thinks Server A owns it.

As a result:

- order processing gets stuck
- other servers keep waiting
- the workflow stops completely

This is exactly the type of problem we must prevent.

#### Interviewer:

Why is this problem dangerous in distributed systems?

#### Himanshu:

Because distributed systems depend heavily on coordination between multiple services.

If one lock stays forever:

- resources remain blocked
- throughput decreases
- queues start growing
- requests may timeout
- some services may completely stop functioning

And in high-scale systems, one stuck lock can create cascading failures across multiple services.

#### Interviewer:

So how do we solve this problem?

#### Himanshu:

The most common solution is using lock expiration or lease time.

Instead of keeping the lock forever, the lock automatically expires after a fixed duration.

For example:

- Server A acquires the lock for 30 seconds
- if Server A crashes before releasing it
- the lock automatically disappears after 30 seconds

Now another server can acquire the lock safely.

This prevents permanent deadlocks in distributed systems.

#### Interviewer:

What if the task takes longer than the lock expiration time?

#### Himanshu:

That is another important edge case.

Suppose the lock expires after 30 seconds, but the actual processing takes 60 seconds.

Now another server may acquire the same lock while the first server is still working.

This can again create duplicate processing.

To solve this, systems use:

- lock renewal
- heartbeat mechanism
- lease extension

The server keeps extending the lock periodically while it is still alive and processing the task.

#### Interviewer:

Can Redis distributed locks face this problem?

#### Himanshu:

Yes.

Redis locks can also become stale if not managed properly.

That is why Redis distributed locks usually use:

- expiration time (TTL)
- unique lock owner IDs
- atomic lock release logic

For example, while releasing the lock, the system first verifies:

“Is this lock still owned by the same server?”

This prevents one server from accidentally releasing another server’s lock.

#### Interviewer:

What happens if we do not use lock expiration?

#### Himanshu:

Then the system can enter a permanent deadlock situation.

For example:

- one crashed server holds the lock forever
- all other servers keep waiting
- no new processing happens

Eventually:

- queues become large
- response time increases
- throughput drops
- users start facing failures

So automatic lock cleanup is extremely important.

#### Interviewer:

Have you seen this issue in real projects?

#### Himanshu:

Yes.

While working with scheduled background jobs, we used distributed locks to ensure only one server executed the same job at a time.

Initially, if a server crashed during execution, the lock sometimes remained stuck temporarily.

This caused the next scheduled jobs to stop running.

We solved it by:

- adding lock expiration
- implementing heartbeat-based renewal
- and ensuring safe lock release logic

After that, the system recovered automatically even if a server crashed unexpectedly.

#### Interviewer:

So what is the biggest learning here?

#### Himanshu:

The biggest learning is this:

In distributed systems, failures are always possible.

So whenever we use distributed locks, we should never assume the lock holder will always release the lock properly.

We must design the system in a way where locks can recover automatically even if servers crash, networks fail, or processes die unexpectedly.
