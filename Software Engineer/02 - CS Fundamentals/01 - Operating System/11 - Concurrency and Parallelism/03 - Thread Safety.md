# Thread Safety

*Operating System › Concurrency and Parallelism*

Source: https://algorithmxlr8.io/software-engineer/cs-core/operating-system/thread-safety

*Thread safety is the property of code that behaves correctly no matter how many threads call it concurrently, and no matter how their execution happens to interleave. This chapter is deliberately the practical, applied conclusion of both the synchronization module and the multithreading versus multiprocessing chapter just before it, a direct answer to the question those chapters raised: given that threads share memory, how does code actually earn the right to be called safe.*

Nothing in this chapter is a new synchronization primitive, mutexes and semaphores were already covered in complete depth in the synchronization module. This chapter is instead about the discipline and the specific patterns for actually applying those tools correctly and consistently.

![thread-safety](../images/thread-safety/1785419199844-720274620.png)

---

## 1. What Thread Safety Actually Means

Code is thread safe if it produces correct results regardless of how many threads call it at the same time, and regardless of the specific, unpredictable order their individual instructions happen to interleave in. This is a genuinely strong requirement, it has to hold for every possible interleaving, not just the ones that happen to show up during testing.

This is precisely why concurrency bugs have an infamous reputation for being difficult to catch: code that is not actually thread safe can still appear to work correctly the overwhelming majority of the time, only failing on a specific, rare interleaving that testing happened not to trigger, exactly the same underlying race condition idea covered in full in the synchronization module.

---

## 2. The Lost Update: A Concrete, Minimal Example

The clearest possible illustration is the classic lost update on a shared counter, already introduced conceptually in the synchronization module race condition discussion, worth tracing here in full concrete detail one more time. Two threads both read a shared counter current value, both independently compute the same incremented value, and both write that same value back, silently losing one of the two increments entirely.

![The Lost Update: A Concrete, Minimal Example](../images/thread-safety/1785419199844-856230241.png)

**c**

```c
// NOT thread safe
counter = counter + 1;

// Thread A: reads counter (5)
// Thread B: reads counter (5), before A's write lands
// Thread A: writes 6
// Thread B: writes 6
// Correct result should have been 7, one increment was silently lost
```

---

## 3. The Fix: Synchronization, Applied Correctly

The fix is exactly the mutual exclusion material from the synchronization module, applied here specifically: wrapping access to the shared counter in a mutex ensures only one thread can read, modify, and write it at a time, eliminating the interleaving that caused the lost update entirely.

![The Fix: Synchronization, Applied Correctly](../images/thread-safety/1785419199844-709052305.png)

**c**

```c
// thread safe version
pthread_mutex_lock(&lock);
counter = counter + 1;
pthread_mutex_unlock(&lock);
```

> **This chapter is not introducing anything new here**
> 
> The mutex itself, and the mutual exclusion principle behind it, were already covered in complete depth in the synchronization module. Thread safety is specifically about correctly and consistently applying exactly that existing material to every piece of shared, mutable state a program actually has.

---

## 4. Stateless Code Is Automatically Thread Safe

Not every function needs synchronization at all, and recognizing this clearly avoids unnecessary, wasted locking overhead. A pure function, one that only reads its own input parameters and local variables, touching no shared mutable state whatsoever, is automatically thread safe, with genuinely nothing there for concurrent calls to corrupt.

A function that does touch shared mutable state, a global variable, a shared data structure, a file, needs deliberate synchronization to be made thread safe. This distinction, stateless versus stateful, is often the single fastest, most useful first question to ask when actually assessing whether a specific piece of code needs any locking at all.

![Stateless Code Is Automatically Thread Safe](../images/thread-safety/1785419199845-808473662.png)

---

## 5. Immutability as a Genuine Alternative to Locking

A second, often underused strategy avoids the problem entirely rather than solving it with locks: making shared data immutable, never modified after it is created. If data genuinely never changes once created, there is no concurrent modification for any number of threads to ever race on, any number of threads can safely read it simultaneously with zero synchronization needed at all.

![Immutability as a Genuine Alternative to Locking](../images/thread-safety/1785419199845-425861250.png)

---

## 6. Thread Local Storage as Another Alternative

A third strategy sidesteps sharing altogether rather than managing it. Thread local storage gives each individual thread its own private copy of a piece of data, with no sharing across threads at all, meaning no synchronization is needed for that specific piece of data, since no other thread can ever touch it in the first place.

![Thread Local Storage as Another Alternative](../images/thread-safety/1785419199845-524220961.png)

| Strategy | How it avoids the problem |
|---|---|
| Synchronization, a mutex | Serializes access, only one thread touches the shared state at a time |
| Immutability | Removes the possibility of concurrent modification entirely |
| Thread local storage | Removes sharing entirely, each thread gets its own private copy |

---

## 7. Reentrancy: A Related but Distinct Property

Reentrancy is closely related to thread safety but is worth naming precisely as its own distinct property. A reentrant function is safe to call again before a prior call to it has finished, whether from a different thread or recursively from within itself, typically because it relies on no hidden, persistent shared state between separate calls at all.

A non reentrant function relies on some hidden shared state carried between calls, a static or global variable it silently depends on, and calling it again before a prior call finishes can corrupt that shared state, producing genuinely incorrect results even under seemingly reasonable usage patterns.

![Reentrancy: A Related but Distinct Property](../images/thread-safety/1785419199846-981007107.png)

| Property | What it guarantees |
|---|---|
| Thread safe | Correct behavior under any concurrent calling pattern from multiple threads |
| Reentrant | Safe to call again before a prior call finishes, no reliance on hidden persistent state |

---

## 8. A Practical Thread Safety Checklist

Assessing whether a piece of code is genuinely thread safe comes down to three concrete, practical questions worth asking explicitly rather than relying on intuition alone: is any state actually shared and mutable at all, is every single access to that state properly synchronized or otherwise protected, and could any possible interleaving of two threads instructions break an invariant the code depends on being true.

![A Practical Thread Safety Checklist](../images/thread-safety/1785419199846-638362750.png)

---

## 9. Common Mistakes and Interview Angle

- Assuming code is thread safe simply because it worked correctly during testing, when a genuine race condition can remain latent for a long time before a specific rare interleaving actually triggers it in production.
- Locking indiscriminately out of caution, even around genuinely stateless code with nothing shared to protect, adding real, unnecessary overhead for no actual safety benefit.
- Confusing thread safety with reentrancy, treating them as the exact same property, when a function can be reentrant without being fully thread safe under every possible concurrent access pattern, and vice versa in some cases.

> **Interview angle**
> 
> Be ready to trace a concrete lost update scenario step by step, explain the fix using a mutex, and name at least one alternative to locking, immutability or thread local storage, along with when each specific alternative is the more appropriate choice.

With thread safety covered as the practical discipline for correctly sharing state across threads, the final chapter in this module, and in the entire Operating Systems course, covers thread pools, the standard, practical pattern for actually managing a group of threads efficiently in real, production code.

