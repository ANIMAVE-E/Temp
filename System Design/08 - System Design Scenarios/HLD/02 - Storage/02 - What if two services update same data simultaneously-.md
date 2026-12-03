# What if two services update same data simultaneously?

*HLD › Storage*

Difficulty: **Hard** · Read: 12 min · Tags: mvcc, cas, optimistic-locking

> Optimistic vs pessimistic locking, MVCC, CAS operations, saga pattern, and event sourcing for conflict resolution.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-concurrent-data-updates

#### **Interviewer:**

What if two services update the same data simultaneously?

#### **Himanshu:**

If two services update the same data at the same time, then one update may overwrite the other, which can create inconsistent or incorrect data.

This is a very common concurrency problem in distributed systems and is often called a race condition or lost update problem.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a banking system where two different services are updating the same account balance simultaneously.

Suppose the current balance is ₹10,000.

Now:

- Service A deducts ₹2,000
- Service B deducts ₹3,000

Both services read the same initial balance of ₹10,000 at almost the same time.

Now Service A calculates the new balance as ₹8,000.

At the same time, Service B calculates the balance as ₹7,000.

If both updates happen without proper coordination, one write may overwrite the other.

So instead of the correct final balance ₹5,000, the system may store ₹7,000 or ₹8,000.

This creates data inconsistency.

#### **Interviewer:**

Why does this happen in distributed systems?

#### **Himanshu:**

Because multiple services, threads, or servers may access the same data concurrently.

Under high traffic, many requests can reach the same database record at nearly the same time.

Without proper concurrency control:

- both services read old data
- both make independent changes
- the last write overwrites the previous one

And one update gets lost silently.

#### **Interviewer:**

So how do we solve this problem?

#### **Himanshu:**

There are multiple approaches depending on system requirements.

One common solution is locking.

While one service updates the data, other services must wait until the update completes.

This prevents simultaneous modification of the same record.

Databases support mechanisms like row-level locking for this purpose.

#### **Interviewer:**

Can locking affect performance?

#### **Himanshu:**

Yes.

Locks improve consistency, but too much locking can reduce concurrency and scalability.

If many requests wait for locks:

- latency increases
- throughput decreases
- contention grows

So locking should be used carefully in high-scale systems.

#### **Interviewer:**

Are there alternatives to locking?

#### **Himanshu:**

Yes.

A very common approach is optimistic locking.

Instead of locking immediately, the system uses a version number or timestamp.

For example:

- Service A reads version 5
- while updating, it checks whether the version is still 5
- if another service already modified the data, the version becomes 6

Now the update fails safely instead of overwriting another update.

This prevents lost updates without heavy locking.

#### **Interviewer:**

What happens after optimistic locking failure?

#### **Himanshu:**

Usually the service retries the operation using the latest data.

It fetches the updated record again, recalculates the changes, and then retries safely.

This approach works well when conflicts are not happening very frequently.

#### **Interviewer:**

Can databases help automatically with concurrency?

#### **Himanshu:**

Yes.

Databases provide features like:

- transactions
- isolation levels
- row-level locks
- MVCC (Multi-Version Concurrency Control)

These mechanisms help maintain consistency during concurrent updates.

But developers still need to design workflows carefully because incorrect transaction handling can still create issues.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I once worked on a system where multiple services were updating the same user-related data during heavy traffic.

Initially, some updates were getting overwritten because concurrent requests were arriving almost together.

We solved it using optimistic locking and proper retry handling.

After that, concurrent updates became much safer and data consistency improved significantly.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, concurrent updates are very common.

So whenever multiple services can modify the same data, we must think carefully about concurrency control and consistency.

Otherwise, silent data corruption and lost updates can happen very easily.
