# What if optimistic locking fails repeatedly?

*LLD › Concurrency*

Difficulty: **Hard** · Read: 8 min · Tags: optimistic-locking, retry, contention

> Retry with jitter, fallback to pessimistic lock under high contention, and contention monitoring.

Source: https://algorithmxlr8.io/system-design-scenario/lld-optimistic-locking-fails-repeatedly

#### **Interviewer:**

What if optimistic locking fails repeatedly?

#### **Himanshu:**

Optimistic locking assumes conflicts are rare. Each record carries a version number. When you update, you check that the version still matches what you read, and if it does, you write and bump the version. If someone else updated it first, the version no longer matches and your update is rejected, so you must retry. If many users update the same record at once, these version checks keep failing, and the same request retries again and again without making progress.

Repeated optimistic lock failures usually mean:

- a hot record is being updated by many requests at the same time
- retries pile up and waste CPU and database work
- user requests slow down or eventually give up
- in the worst case throughput collapses under constant retrying

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine a shared online counter where every update must save based on the value it last read. If two people update at the same time, the second save sees that the version already changed and is rejected, so that person has to read again and retry. If a hundred people update at once, almost everyone keeps getting rejected and retrying.

The version check is doing its job of preventing lost updates, but under high contention it turns into constant retrying.

#### **Interviewer:**

Why does optimistic locking struggle here?

#### **Himanshu:**

Optimistic locking is built for low contention, where conflicts are rare and a retry almost always succeeds. When many writers fight over the same row, conflicts become the normal case, not the exception. Every retry has a good chance of colliding again, so the work is wasted and the system spins instead of progressing.

#### **Interviewer:**

How do you handle repeated optimistic lock failures?

#### **Himanshu:**

- add a bounded retry with backoff and jitter so retries spread out instead of colliding instantly
- cap the number of retries and return a clear error or queue the request instead of retrying forever
- for very hot records, switch to pessimistic locking so writers take turns instead of fighting
- reduce contention by splitting the hot value, for example sharding a counter into several sub counters that are summed later
- serialize updates to a hot record through a single owner or a queue so they apply one at a time

#### **Interviewer:**

When would you switch from optimistic to pessimistic locking?

#### **Himanshu:**

When conflicts stop being rare. If monitoring shows a record fails its version check frequently, optimistic locking is the wrong fit for that record. Taking a lock so each writer updates in turn avoids the wasted retries. The trade off is reduced concurrency on that record, but for a genuinely hot row that is usually better than endless retrying.

#### **Interviewer:**

How do you detect this?

#### **Himanshu:**

- track version conflict or retry counts per record or table
- watch for the same request retrying many times
- monitor write latency and the CPU spent on failed updates
- identify hot records that receive a disproportionate share of writes

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

Optimistic locking works well when conflicts are rare, but under high contention the version checks keep failing and requests retry endlessly.

To handle it I would:

- use bounded retries with backoff and jitter
- cap retries and fail or queue instead of spinning
- switch hot records to pessimistic locking
- reduce contention by splitting or sharding the hot value
- serialize updates to a hot record through one owner

The key is to match the locking strategy to the contention level, and to stop a hot record from causing infinite retries.
