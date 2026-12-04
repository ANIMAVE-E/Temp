# Mutex

*Operating System › Synchronization & Concurrency*

Source: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/mutex

*A mutex, short for mutual exclusion lock, is a lock that lets only one thread touch a piece of shared data at a time. It is the most common tool for fixing the race conditions that plague multithreaded programs. This chapter covers exactly how a mutex works, why waiting threads sleep instead of spin, and the mistakes that turn a simple lock into a deadlock.*

A mutex builds directly on the critical section problem: some section of code touches shared data and must run in isolation from every other thread. A spinlock protects that section by busy waiting, while a mutex protects it by putting waiting threads to sleep. This chapter covers the mutex object itself, its usage pattern, ownership rules, and the traps that cause real bugs.

---

## 1. What Is a Mutex

A mutex is a synchronization object with exactly two states: LOCKED and UNLOCKED. It exposes two core operations, acquire (also called lock) and release (also called unlock). At any moment at most one thread can hold the lock; every other thread that wants it must wait its turn.

![What Is a Mutex](../images/mutex/1785408416806-901597666.png)

| Operation | Effect |
|---|---|
| lock() / acquire() | Blocks until the mutex is UNLOCKED, then marks it LOCKED and owned by the caller |
| unlock() / release() | Marks the mutex UNLOCKED again; only the owning thread may call this |
| trylock() | Attempts to lock without blocking; returns immediately whether it succeeded or not |

> **In one sentence**
> 
> A mutex is a lock with two states and two operations that guarantees only one thread is ever inside the protected section.

---

## 2. Basic Usage: Lock, Critical Section, Unlock

Using a mutex follows one fixed pattern. A thread calls lock() before touching the shared data, does its work inside what is now a safe critical section, then calls unlock() to let others in. If no other thread holds the lock, all of this happens instantly.

![Basic Usage: Lock, Critical Section, Unlock](../images/mutex/1785408416806-713508105.png)

---

## 3. When the Lock Is Already Taken

If a second thread calls lock() while the mutex is already LOCKED, it does not get the lock immediately. The operating system blocks that thread, removing it from the processor entirely so it burns no CPU while it waits. This sleeping behavior is the defining trait of a mutex.

![When the Lock Is Already Taken](../images/mutex/1785408416806-983759602.png)

When the owning thread calls unlock(), the operating system wakes a waiting thread and lets it acquire the lock. This is different from a spinlock, which keeps checking the lock in a tight loop instead of sleeping. The sibling Spinlock topic covers that busy waiting approach in full.

![When the Lock Is Already Taken](../images/mutex/1785408416806-176611945.png)

---

## 4. Worked Example: Fixing a Race Condition

The sibling Race Conditions topic showed two threads incrementing a shared counter with no protection, corrupting the final result. A mutex fixes it by wrapping the read, modify, and write in a lock and unlock pair, so the steps can never interleave.

#### Before: no lock, racy

**c**

```c
int counter = 0;

void* increment(void* arg) {
    for (int i = 0; i < 100000; i++) {
        counter++;   /* read, modify, write: not atomic */
    }
    return NULL;
}
```

![Before: no lock, racy](../images/mutex/1785408416806-419183819.png)

#### After: locked, safe

**c**

```c
int counter = 0;
pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;

void* increment(void* arg) {
    for (int i = 0; i < 100000; i++) {
        pthread_mutex_lock(&lock);
        counter++;
        pthread_mutex_unlock(&lock);
    }
    return NULL;
}
```

![After: locked, safe](../images/mutex/1785408416806-187209775.png)

---

## 5. Ownership: Only the Owner May Unlock

A mutex is owned by whichever thread successfully locked it. In almost every implementation, only that same thread may call unlock(); any other thread that tries gets an error or undefined behavior.

![Ownership: Only the Owner May Unlock](../images/mutex/1785408416806-727749109.png)

> **Mutex versus semaphore**
> 
> Ownership is what separates a mutex from a semaphore. A semaphore has no owner, so any thread can signal it regardless of which thread waited. The sibling Semaphore topic explores that contrast fully.

---

## 6. The Danger of Deadlock

Mutexes remove races but introduce a new risk: deadlock. The classic case is two threads that each hold one mutex and then wait forever for the other thread's mutex, so neither ever proceeds.

![The Danger of Deadlock](../images/mutex/1785408416806-473576417.png)

> **Full topic ahead**
> 
> This circular wait is just one deadlock pattern. Detecting, preventing, and recovering from deadlocks gets an entire module of its own; this is only the seed.

---

## 7. Mutex in Real Code

Most languages and libraries expose a mutex with the same three operations under different names. The POSIX threads library uses pthread_mutex_lock and pthread_mutex_unlock, and nearly every implementation follows the same init, lock, unlock, destroy shape.

**c**

```c
pthread_mutex_t lock;
pthread_mutex_init(&lock, NULL);

pthread_mutex_lock(&lock);
/* critical section: touch shared data here */
pthread_mutex_unlock(&lock);

pthread_mutex_destroy(&lock);
```

---

## 8. Common Mistakes and the Interview Angle

The single most common mutex bug is forgetting to unlock on every exit path. If a function locks a mutex and then returns early on an error, or an exception skips past unlock(), every other thread that calls lock() on that mutex blocks forever.

![Common Mistakes and the Interview Angle](../images/mutex/1785408416992-590625921.png)

**c**

```c
pthread_mutex_lock(&lock);
if (error_condition) {
    return -1;   /* BUG: mutex is never unlocked here */
}
pthread_mutex_unlock(&lock);
```

The second common bug is calling lock() twice on the same mutex from the same thread. A plain mutex is not reentrant, so the second lock() call blocks waiting for a lock the thread itself already holds, an instant self deadlock. Only a reentrant, or recursive, mutex allows this safely, by tracking a lock count instead of a single owner.

![Common Mistakes and the Interview Angle](../images/mutex/1785408416992-19616594.png)

- Forgetting to call unlock() on every exit path, including error and exception paths
- Locking the same mutex twice from the same thread without a reentrant mutex
- Holding a mutex far longer than necessary, which increases contention for no reason
- Locking multiple mutexes in inconsistent orders across threads, inviting deadlock

> **Interview angle**
> 
> Interviewers often ask you to spot the bug in a locking snippet, explain why a mutex blocks instead of spins, or justify choosing a mutex over a semaphore. Being able to draw the lock and unlock states from memory, and to name ownership as the defining mutex property, covers most of what gets asked.

