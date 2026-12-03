# What if a counter is incremented by many threads?

*LLD › Concurrency*

Difficulty: **Easy** · Read: 10 min · Tags: atomic, concurrency, counter

> Making a shared counter correct under concurrency with atomic operations, locks, or sharded counters.

Source: https://algorithmxlr8.io/system-design-scenario/lld-thread-safe-counter

#### **Interviewer:**

What if a single counter is incremented by many threads at once?

#### **Himanshu:**

Incrementing a counter looks like one step, but it is really three: read the current value, add one, and write it back. When many threads do this at the same time on a shared counter without protection, two threads can read the same value, both add one, and both write back the same result, so one increment is lost. This is a classic race condition.

The hidden problem is that increment is not atomic:

- two threads read the same starting value
- both add one to it independently
- both write back the same number, so one update vanishes

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine two people updating the same scoreboard that shows 10. Both look and see 10, both mentally add one, and both write 11. Two points were scored but the board only moved by one. A point was lost because they did not take turns.

The scoreboard is the shared counter, and the two people overwriting each other is the lost increment.

#### **Interviewer:**

How do you make the counter correct?

#### **Himanshu:**

The fix is to make the read, add, and write happen as one indivisible step.

- use an atomic increment operation provided by the language or runtime, which does the whole update in one safe step
- or guard the increment with a lock so only one thread updates at a time
- atomic operations are usually faster than locks for a simple counter
- the key is that no two threads can be midway through an increment at the same moment

#### **Interviewer:**

What if the counter is extremely hot and even atomics become a bottleneck?

#### **Himanshu:**

When a single counter is hammered by huge numbers of threads, even atomic updates on one memory location contend with each other. In that case I would use a sharded counter: keep several separate sub counters, have each thread update one of them, and sum them all when the total is needed. This spreads the contention across many locations and only pays the cost of adding them up at read time, which is usually rare compared to increments.

#### **Interviewer:**

How do you decide which approach to use?

#### **Himanshu:**

- for normal load, a single atomic counter is simple and correct
- use a lock if the update involves more than a plain increment
- use a sharded counter only when one counter is a proven hot spot
- always make sure the value is visible to all threads, not cached per thread

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

A shared counter loses updates under concurrency because increment is really a read, add, and write that can interleave.

My approach is to:

- use an atomic increment so the whole update is one safe step
- use a lock when the update is more than a simple increment
- use a sharded counter when one counter becomes a hot spot
- ensure the value is visible across all threads

The key idea is to make each increment indivisible, and to spread the load when a single counter gets too hot.
