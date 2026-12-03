# What if pessimistic locking reduces throughput heavily?

*LLD › Concurrency*

Difficulty: **Hard** · Read: 9 min · Tags: pessimistic-locking, deadlock, throughput

> Lock granularity reduction, row-level vs table-level locks, MVCC, and optimistic locking migration path.

Source: https://algorithmxlr8.io/system-design-scenario/lld-pessimistic-locking-throughput

#### **Interviewer:**

What if pessimistic locking reduces throughput heavily?

#### **Himanshu:**

Pessimistic locking assumes conflicts are likely, so it locks a record before working on it. While one transaction holds the lock, everyone else who wants that record has to wait. This is safe, but if locks are held too long or too broadly, many transactions queue behind each other, so concurrency drops and throughput falls sharply.

Heavy throughput loss from pessimistic locking usually comes from:

- locks held for too long while a transaction does slow work
- locks taken on too much data, like a whole table instead of one row
- many transactions all needing the same hot record
- lock waits and timeouts piling up, and in the worst case deadlocks

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine a shared office printer that only one person can use at a time, and each person locks it for their entire break, not just while printing. Everyone else stands in line waiting, even though the actual printing takes seconds. The printer is idle most of the time, but it is locked, so no one else can use it.

The lock held longer than necessary is what destroys throughput, not the printing itself.

#### **Interviewer:**

Why does this hurt so much under load?

#### **Himanshu:**

Because locking turns parallel work into serial work. If a hot record is locked, all transactions that need it can only proceed one at a time, no matter how many servers or cores you have. The more transactions contend for that lock, the longer the queue, so latency and throughput get worse as load increases.

#### **Interviewer:**

How do you reduce the throughput loss?

#### **Himanshu:**

- hold locks for the shortest time possible by doing slow work before taking the lock and committing quickly
- lock at the finest granularity, a single row instead of a table or range
- always acquire multiple locks in a consistent order to avoid deadlocks
- add lock timeouts so a stuck transaction does not block others forever
- for low conflict cases, switch to optimistic locking so readers and writers do not block each other
- reduce contention by sharding or splitting a hot record so the load spreads across many locks

#### **Interviewer:**

How does lock granularity help?

#### **Himanshu:**

Granularity decides how much data one lock covers. A coarse lock, like locking an entire table, blocks far more transactions than necessary. A fine lock, like locking just the single row being changed, lets unrelated rows be updated in parallel. Choosing the finest granularity that still keeps the data correct is one of the most effective ways to recover throughput.

#### **Interviewer:**

When would you prefer optimistic locking instead?

#### **Himanshu:**

When conflicts are actually rare. If most transactions touch different records and collisions are uncommon, optimistic locking lets them all proceed without waiting and only retries the rare conflict. Pessimistic locking is better only when conflicts are frequent enough that retrying would cost more than waiting.

#### **Interviewer:**

How do you detect this?

#### **Himanshu:**

- monitor lock wait time and the number of transactions waiting on locks
- track lock timeouts and deadlock counts
- watch transaction latency rising as load increases
- find the records or tables with the highest lock contention

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

Pessimistic locking protects correctness but can crush throughput by forcing transactions to wait in line for locked records.

To recover throughput I would:

- hold locks for the shortest possible time
- lock at the finest granularity that stays correct
- acquire locks in a consistent order and use timeouts to avoid deadlocks
- switch to optimistic locking when conflicts are rare
- shard or split hot records to spread the contention

The key idea is to lock as little as possible for as short as possible, and to use pessimistic locking only where contention truly demands it.
