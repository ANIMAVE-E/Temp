# What if concurrent writes overwrite each other?

*LLD › Concurrency*

Difficulty: **Hard** · Read: 9 min · Tags: optimistic-locking, mvcc, cas

> Optimistic locking with version field, CAS operations, last-write-wins vs merge strategy.

Source: https://algorithmxlr8.io/system-design-scenario/lld-concurrent-writes-overwrite

#### **Interviewer:**

What if concurrent writes overwrite each other?

#### **Himanshu:**

If concurrent writes overwrite each other, then one user’s update may accidentally replace another user’s update.

This problem is called a race condition or lost update problem.

It usually happens when multiple users or services try to update the same data at the same time without proper concurrency control.

As a result, some data changes may get lost silently, which can create serious consistency issues.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a banking application.

Suppose an account balance is ₹10,000.

Now two requests come almost at the same time:

- User A withdraws ₹2,000
- User B withdraws ₹3,000

Both requests read the same initial balance of ₹10,000.

Now:

- Request A calculates new balance as ₹8,000
- Request B calculates new balance as ₹7,000

If both updates happen without coordination, one write may overwrite the other.

So the final balance may become ₹8,000 or ₹7,000 instead of the correct ₹5,000.

This is exactly the kind of issue concurrent writes can create.

#### **Interviewer:**

Why does this happen in distributed systems?

#### **Himanshu:**

Because multiple threads, servers, or services may access the same data simultaneously.

In high-traffic systems, many requests can hit the same database row or resource at nearly the same time.

Without proper synchronization:

- both requests read old data
- both make independent changes
- the last write overwrites the previous one

And one update gets lost.

#### **Interviewer:**

So how do we solve this problem?

#### **Himanshu:**

There are multiple ways depending on the system requirements.

One common solution is locking.

For example, while one request is updating a record, other requests must wait until the update completes.

This prevents simultaneous modification of the same data.

Databases support mechanisms like row-level locking for this purpose.

#### **Interviewer:**

Can locking reduce performance?

#### **Himanshu:**

Yes.

Locks improve consistency, but excessive locking can reduce concurrency and throughput.

If too many requests wait for locks:

- latency increases
- contention grows
- system scalability decreases

So locking should be used carefully, especially in high-scale systems.

#### **Interviewer:**

Are there alternatives to locking?

#### **Himanshu:**

Yes.

A very common approach is optimistic locking.

In optimistic locking, we assume conflicts are rare.

Instead of locking the data immediately, we use a version number or timestamp.

For example:

- a request reads data with version 5
- while updating, it checks whether the version is still 5
- if another request already changed the data, the version becomes 6

Now the update fails safely instead of overwriting someone else’s changes.

This prevents lost updates without heavy locking.

#### **Interviewer:**

What happens after optimistic locking failure?

#### **Himanshu:**

Usually the request retries using the latest data.

For example:

- fetch updated record again
- recalculate changes
- retry update safely

This approach works well when conflicts are not happening very frequently.

#### **Interviewer:**

Can databases help automatically here?

#### **Himanshu:**

Yes.

Databases provide several concurrency control mechanisms like:

- transactions
- isolation levels
- row locks
- MVCC (Multi-Version Concurrency Control)

These features help maintain consistency during concurrent operations.

But developers still need to design updates carefully because incorrect transaction handling can still create issues.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I once worked on a system where multiple requests were updating the same user-related data concurrently.

Initially, some updates were getting overwritten during heavy traffic.

We solved it using optimistic locking with version fields and proper retry handling.

After that, concurrent updates became much safer and data consistency improved significantly.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, concurrent updates are very common.

So whenever multiple requests can modify the same data, we must think carefully about consistency and concurrency control.

Otherwise, silent data corruption and lost updates can happen very easily.
