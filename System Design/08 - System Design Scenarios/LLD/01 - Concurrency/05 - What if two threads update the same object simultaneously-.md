# What if two threads update the same object simultaneously?

*LLD › Concurrency*

Difficulty: **Hard** · Read: 9 min · Tags: thread-safety, synchronized, cas

> Thread safety via synchronized blocks, ReentrantLock, volatile, and CAS operations.

Source: https://algorithmxlr8.io/system-design-scenario/lld-two-threads-same-object

#### **Interviewer:**

What if two threads update the same object simultaneously?

#### **Himanshu:**

If two threads update the same object at the same time without proper synchronization, then data can become inconsistent or corrupted.

This problem is called a race condition.

Because both threads try to read and modify shared data simultaneously, the final result may become unpredictable.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine a bank account object with balance ₹10,000.

Now:

- Thread A tries to withdraw ₹2,000
- Thread B tries to withdraw ₹3,000

Both threads read the same initial balance at almost the same time.

Now:

- Thread A calculates new balance as ₹8,000
- Thread B calculates new balance as ₹7,000

If both update the object simultaneously without coordination, one update may overwrite the other.

So instead of the correct balance ₹5,000, the final value may become ₹7,000 or ₹8,000.

This creates incorrect data because updates happened concurrently.

#### **Interviewer:**

Why does this happen?

#### **Himanshu:**

Because threads share memory inside the same process.

If multiple threads access and modify the same object together, operations may interleave unpredictably.

For example:

- one thread may read old data
- another thread may modify it meanwhile
- the first thread may overwrite newer changes

Without synchronization, execution order becomes unsafe.

#### **Interviewer:**

So how do we prevent this problem?

#### **Himanshu:**

One common solution is synchronization or locking.

Only one thread is allowed to modify the shared object at a time.

Other threads must wait until the current update finishes.

In Java, this can be handled using:

- synchronized blocks
- locks
- atomic classes

This ensures updates happen safely.

#### **Interviewer:**

Can excessive locking affect performance?

#### **Himanshu:**

Yes.

Locks improve consistency, but too much locking can reduce concurrency and system performance.

If many threads wait for the same lock:

- throughput decreases
- latency increases
- thread contention grows

So synchronization should be designed carefully.

#### **Interviewer:**

Are there alternatives to heavy locking?

#### **Himanshu:**

Yes.

For simple operations, atomic classes like `AtomicInteger` can help.

Some systems also use immutable objects or thread-safe collections to reduce concurrency problems.

The goal is to minimize shared mutable state wherever possible.

#### **Interviewer:**

Can race conditions be difficult to debug?

#### **Himanshu:**

Very difficult.

Because race conditions may not happen consistently.

The application may work perfectly most of the time and fail only under specific timing conditions or heavy concurrency.

That is why concurrency bugs are often tricky to reproduce and debug.

#### **Interviewer:**

Have you seen this issue in real projects?

#### **Himanshu:**

Yes.

I once worked on a system where concurrent updates on shared user-related data caused inconsistent values during heavy traffic.

Initially, the issue appeared randomly and was difficult to reproduce.

We solved it using proper synchronization and safer concurrent handling mechanisms.

After that, the data became consistent even under high concurrency.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Whenever multiple threads share and modify the same data, concurrency problems can happen very easily.

So systems should always use proper synchronization, thread-safe design, and minimal shared mutable state to avoid race conditions and inconsistent data.
