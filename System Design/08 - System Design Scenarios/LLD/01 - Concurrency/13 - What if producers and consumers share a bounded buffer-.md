# What if producers and consumers share a bounded buffer?

*LLD › Concurrency*

Difficulty: **Medium** · Read: 10 min · Tags: producerconsumer, blockingqueue, concurrency

> Coordinating producers and consumers over a bounded buffer using a blocking queue with proper waiting.

Source: https://algorithmxlr8.io/system-design-scenario/lld-producer-consumer-buffer

#### **Interviewer:**

What if producers and consumers share a bounded buffer?

#### **Himanshu:**

In the producer consumer pattern, some threads produce items and others consume them, with a shared buffer in between. The buffer is bounded, meaning it has a maximum size. The challenge is coordination: producers must wait when the buffer is full, consumers must wait when it is empty, and the shared buffer must never be corrupted by two threads touching it at once.

Three things must hold:

- a producer blocks when the buffer is full instead of overflowing it
- a consumer blocks when the buffer is empty instead of reading nothing
- adding and removing items are safe under concurrent access

#### **Interviewer:**

Can you explain this with a simple real world example?

#### **Himanshu:**

Sure.

Imagine a kitchen with a small counter that holds a limited number of plates. Cooks place finished dishes on the counter, and waiters pick them up. If the counter is full, cooks pause until a waiter takes a plate. If the counter is empty, waiters wait until a cook adds one.

The counter is the bounded buffer, the cooks are producers, and the waiters are consumers. The pausing is exactly the blocking we need.

#### **Interviewer:**

How would you implement the coordination?

#### **Himanshu:**

The cleanest tool is a blocking queue, which builds all of this in.

- use a thread safe queue with a fixed capacity as the shared buffer
- producers call put, which blocks automatically when the queue is full
- consumers call take, which blocks automatically when the queue is empty
- the queue handles the locking and the waiting internally, so the code stays simple

#### **Interviewer:**

What if you had to build it yourself without a ready made queue?

#### **Himanshu:**

Then I would use a lock plus condition variables. A single lock protects the buffer. There are two conditions, one for not full and one for not empty. A producer takes the lock, and while the buffer is full it waits on the not full condition. After adding an item it signals the not empty condition to wake a consumer. A consumer does the mirror image. The important detail is to wait in a loop that rechecks the condition, because a thread can wake up and find the situation already changed.

#### **Interviewer:**

Why wait in a loop rather than a single check?

#### **Himanshu:**

Because waking up does not guarantee the condition is still true. Another thread might have been woken first and already taken the item. By rechecking the condition in a loop after waking, the thread only proceeds when it is genuinely safe, which avoids reading from an empty buffer or writing to a full one. This is a common and important correctness detail in concurrent code.

#### **Interviewer:**

Can you summarize your approach?

#### **Himanshu:**

The producer consumer problem needs a bounded buffer where producers wait when it is full and consumers wait when it is empty, all safely.

My approach is to:

- use a bounded blocking queue as the shared buffer when one is available
- let put block on full and take block on empty
- if building it by hand, use a lock with not full and not empty conditions
- always recheck the condition in a loop after waking

The key idea is to make threads wait politely at the boundaries of the buffer instead of overrunning or starving it.
