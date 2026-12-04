# Spinlock

*Operating System › Synchronization & Concurrency*

Source: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/spinlock

*Not every lock puts a waiting thread to sleep. A spinlock keeps it running, burning CPU cycles in a tight loop until the lock becomes free.*

---

## 1. What a Spinlock Is

A spinlock is a lock where a thread that finds it already held does not go to sleep. Instead, it busy waits: it repeatedly checks the lock in a tight loop, spinning, until the lock is released.

![What a Spinlock Is](../images/spinlock/1785408560075-448701648.png)

---

## 2. The Critical Contrast With a Mutex

This is the single most important thing to understand about spinlocks. A mutex blocks a waiting thread, putting it to sleep so the OS scheduler can run something else useful on that CPU core in the meantime.

A spinlock keeps the waiting thread actively running the whole time it waits, consuming CPU the entire duration, whether or not it ends up doing anything useful with that time.

![The Critical Contrast With a Mutex](../images/spinlock/1785408560075-337955275.png)

---

## 3. Why Anyone Would Want Busy Waiting

Putting a thread to sleep and waking it back up later is not free, it costs a context switch. If the expected wait is very short, shorter than a context switch itself would take, spinning can actually finish faster overall than sleeping.

![Why Anyone Would Want Busy Waiting](../images/spinlock/1785408560075-469636006.png)

![Why Anyone Would Want Busy Waiting](../images/spinlock/1785408560075-282457996.png)

---

## 4. The Single Core Danger

Spinlocks are genuinely dangerous on a single core system. If a thread is spinning waiting for a lock, and the thread that holds it cannot run because the one available core is entirely occupied by the spinning thread, the lock can never be released.

![The Single Core Danger](../images/spinlock/1785408657684-433713175.png)

> **This is a guaranteed deadlock**
> 
> The spinning thread never yields the CPU, so the holder never gets scheduled, so the lock is held forever.

---

## 5. Where Spinlocks Are Actually Used

In practice, spinlocks live mostly deep inside operating system kernels, protecting very short, predictable critical sections like a small piece of kernel data.

![Where Spinlocks Are Actually Used](../images/spinlock/1785408657685-480394825.png)

Application level code almost never should reach for a spinlock directly. That decision is normally left to the kernel or a well tested library that already accounts for the risks above.

![Where Spinlocks Are Actually Used](../images/spinlock/1785408657686-104490406.png)

---

## 6. Comparison Table

|  | Spinlock | Mutex |
|---|---|---|
| CPU while waiting | 100 percent, actively spinning | 0 percent, thread sleeps |
| Best for | Very short, predictable critical sections | Any critical section, especially long or unpredictable ones |
| Single core safety | Risky, can deadlock | Safe |

---

## 7. A Minimal Implementation

The core building block is an atomic test and set instruction, one CPU operation that reads the old value and sets a new one without any other thread able to interleave in between.

![A Minimal Implementation](../images/spinlock/1785408657686-92259463.png)

**c**

```c
while (test_and_set(&lock) == locked) {
    // spin, keep checking
}
// lock acquired, proceed
// ... critical section ...
lock = unlocked;
```

---

## 8. Common Mistakes

- Using a spinlock for a long or unpredictable critical section, wasting enormous amounts of CPU time.
- Using a spinlock in ordinary application code where a standard mutex would be both simpler and safer.

---

## 9. Interview Angle

The busy wait versus sleep distinction is a common, sharp follow up question after discussing mutexes. Being able to explain when spinning is actually the right tradeoff, not just that it exists, is what signals real understanding.

