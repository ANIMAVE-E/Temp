# Mutex and Locks

*C++ › Multithreading*

Source: https://algorithmxlr8.io/languages/cpp/module-24-multithreading/cpp-mutex-and-locks

The previous topic ended with two threads incrementing the same counter and producing an unpredictable final result. That happened because sharedCounter++ is really three separate steps and two threads can interleave those steps in a way that loses an update. A mutex is the standard tool for making a group of steps like that run as one uninterruptible unit.

This topic covers std::mutex itself and the RAII wrappers built around it and the specific deadlock risks that come with using more than one mutex at a time.

---

## 1. What This Topic Means By A Mutex

A mutex is short for mutual exclusion. It is an object that only one thread can hold locked at a time. Any other thread that tries to lock it while it is already held simply waits until the thread holding it unlocks it. Wrapping a shared piece of code in a lock and unlock on the same mutex guarantees only one thread executes that code at once.

---

## 2. The Manual Way And Why It Is Risky

std::mutex offers lock() and unlock() member functions directly. Using them by hand works but creates the exact same risk covered for raw resources back in the RAII topic. Any early return or thrown exception between lock and unlock leaves the mutex locked forever.

```cpp
#include <iostream>
#include <mutex>

std::mutex m;
int sharedCounter = 0;

void incrementUnsafe() {
    m.lock();
    sharedCounter++;
    m.unlock(); // must remember this on every possible exit path
}

int main() {
    incrementUnsafe();
    std::cout << sharedCounter << std::endl;
    return 0;
}
```

> **A forgotten unlock is a permanent deadlock**
>
> If an exception were thrown between lock() and unlock() above the mutex would stay locked forever and every future attempt to lock it from any thread would block indefinitely. This is exactly the kind of bug RAII exists to prevent.

![How a mutex serializes access to shared code](images/cpp-mutex-and-locks/1789233787820-52803470.png)

*Only one thread proceeds past the lock at a time while everyone else waits their turn*

---

## 3. std::lock_guard

std::lock_guard already appeared briefly under RAII earlier in this course. It locks a mutex in its constructor and unlocks it in its destructor. This guarantees the unlock happens no matter how the enclosing scope exits.

```cpp
#include <iostream>
#include <mutex>

std::mutex m;
int sharedCounter = 0;

void incrementSafe() {
    std::lock_guard<std::mutex> guard(m); // locked here
    sharedCounter++;
} // unlocked automatically here, even if an exception had been thrown

int main() {
    incrementSafe();
    std::cout << sharedCounter << std::endl;
    return 0;
}
```

---

## 4. Fixing The Data Race From The Previous Topic

Wrapping the increment from the previous topic's data race example in a lock_guard makes the final result reliably correct every single time it runs.

```cpp
#include <iostream>
#include <thread>
#include <mutex>

std::mutex m;
int sharedCounter = 0;

void incrementMany() {
    for (int i = 0; i < 100000; i++) {
        std::lock_guard<std::mutex> guard(m);
        sharedCounter++;
    }
}

int main() {
    std::thread t1(incrementMany);
    std::thread t2(incrementMany);
    t1.join();
    t2.join();

    std::cout << sharedCounter << std::endl; // reliably 200000 now
    return 0;
}
```

> **Every increment is now genuinely one uninterruptible step**
>
> Locking inside the loop instead of around it means each individual increment is protected on its own. Another thread can still run between iterations but never in the middle of a single increment. That is exactly what removes the race.

---

## 5. std::unique_lock For More Flexibility

std::unique_lock does everything lock_guard does but adds the ability to unlock early or relock later or defer locking until some point after construction. This flexibility comes at a small extra runtime cost compared to lock_guard's simpler always locked for its whole lifetime behavior.

```cpp
#include <iostream>
#include <algorithm>
#include <mutex>

std::mutex m;

void process() {
    std::unique_lock<std::mutex> lock(m);
    // ... protected work ...
    lock.unlock(); // released early, before the function actually ends
    // ... unprotected work that does not need the mutex ...
}

int main() {
    process();
    std::cout << "Done" << std::endl;
    return 0;
}
```

> **Prefer lock_guard when the extra flexibility is not needed**
>
> lock_guard cannot be unlocked early or deferred at all. That is exactly why it is simpler and slightly cheaper. Reach for unique_lock specifically when a function genuinely needs to unlock partway through or hand the lock off to something else such as a condition variable covered in the next topic.

---

## 6. Deferred Locking With unique_lock

std::defer_lock tells unique_lock to associate itself with a mutex without locking it immediately. The actual locking happens explicitly later instead.

```cpp
#include <iostream>
#include <algorithm>
#include <mutex>

std::mutex m;

void process(bool needsLock) {
    std::unique_lock<std::mutex> lock(m, std::defer_lock); // not locked yet
    if (needsLock) {
        lock.lock(); // locked here instead, only when actually needed
    }
    std::cout << "Processing" << std::endl;
}

int main() {
    process(true);
    process(false);
    return 0;
}
```

---

## 7. The Deadlock Problem With Two Mutexes

Locking two mutexes in a different order on two different threads can leave both threads waiting on each other forever. Thread A holds mutex1 and waits for mutex2 while thread B holds mutex2 and waits for mutex1. Neither can ever proceed.

```cpp
#include <iostream>
#include <chrono>
#include <thread>
#include <mutex>

std::mutex mutex1, mutex2;

void threadA() {
    std::lock_guard<std::mutex> lock1(mutex1);
    std::this_thread::sleep_for(std::chrono::milliseconds(10)); // makes the race easier to trigger
    std::lock_guard<std::mutex> lock2(mutex2); // waits for mutex2, which threadB might be holding
    std::cout << "Thread A done" << std::endl;
}

void threadB() {
    std::lock_guard<std::mutex> lock2(mutex2);
    std::this_thread::sleep_for(std::chrono::milliseconds(10));
    std::lock_guard<std::mutex> lock1(mutex1); // waits for mutex1, which threadA might be holding
    std::cout << "Thread B done" << std::endl;
}

int main() {
    // Running threadA and threadB concurrently here can deadlock.
    // Shown as a description rather than actually run to avoid hanging this example.
    std::cout << "See the note below for why this pattern is dangerous" << std::endl;
    return 0;
}
```

> **Both threads lock in a different order and that is the entire bug**
>
> threadA locks mutex1 then mutex2 while threadB locks mutex2 then mutex1. If both threads get partway through at the same time each one ends up waiting for a mutex the other one already holds forever. This is a classic deadlock and it depends on timing so it might not show up in casual testing at all.

---

## 8. std::scoped_lock For Locking Several Mutexes Safely

std::scoped_lock was added in C++17 and locks any number of mutexes together using an algorithm that avoids the ordering problem shown above entirely. Passing all the mutexes to one scoped_lock instead of locking them one at a time removes the deadlock risk without needing to manually agree on a consistent lock order across a whole codebase.

```cpp
#include <iostream>
#include <mutex>

std::mutex mutex1, mutex2;

void safeThreadA() {
    std::scoped_lock lock(mutex1, mutex2); // locks both safely regardless of order
    std::cout << "Thread A done safely" << std::endl;
}

void safeThreadB() {
    std::scoped_lock lock(mutex2, mutex1); // different order, still safe
    std::cout << "Thread B done safely" << std::endl;
}

int main() {
    safeThreadA();
    safeThreadB();
    return 0;
}
```

> **This is the modern default whenever more than one mutex is needed at once**
>
> std::scoped_lock exists specifically to remove the need to reason carefully about lock ordering by hand. Reach for it any time a single function genuinely needs to hold more than one mutex simultaneously.

---

## 9. std::recursive_mutex

An ordinary std::mutex deadlocks immediately if the same thread tries to lock it a second time while already holding it. This can happen accidentally when one locked function calls another that also locks the same mutex. std::recursive_mutex allows the same thread to lock it multiple times and only truly releases it once that thread has unlocked it the same number of times it locked it.

```cpp
#include <iostream>
#include <mutex>

std::recursive_mutex rm;

void inner() {
    std::lock_guard<std::recursive_mutex> lock(rm);
    std::cout << "Inner locked" << std::endl;
}

void outer() {
    std::lock_guard<std::recursive_mutex> lock(rm);
    std::cout << "Outer locked" << std::endl;
    inner(); // locks the same mutex again, fine for a recursive_mutex
}

int main() {
    outer();
    return 0;
}
```

> **Often a sign of a design that could be simplified**
>
> Needing a recursive_mutex frequently points at a function that could be split into a locked public entry point and an unlocked private helper instead. It is a legitimate tool but reaching for it by default instead of rethinking the locking structure is usually the wrong instinct.

---

## 10. try_lock For Non Blocking Attempts

try_lock() attempts to lock a mutex without waiting at all. It returns immediately with true if it succeeded or false if the mutex was already held by someone else.

```cpp
#include <iostream>
#include <mutex>

std::mutex m;

void tryToWork() {
    if (m.try_lock()) {
        std::cout << "Got the lock, doing work" << std::endl;
        m.unlock();
    } else {
        std::cout << "Mutex busy, skipping this time" << std::endl;
    }
}

int main() {
    tryToWork();
    return 0;
}
```

---

## 11. Choosing How Much Code To Protect

Locking too broadly around a large amount of code turns multiple threads back into something close to sequential execution and loses most of the benefit of using threads at all. Locking too narrowly can leave gaps where the shared data is briefly left in an inconsistent state between two separate locked sections.

| Approach | Tradeoff |
|---|---|
| One lock around an entire function | Simple and safe but can seriously limit how much actually runs in parallel |
| A lock around just the few lines that touch shared data | Better parallelism but more places locking logic needs to be gotten right |
| Separate mutexes for genuinely unrelated pieces of shared data | Lets threads working on different data proceed without blocking each other at all |

---

## 12. A Consistent Lock Order As A Manual Alternative

Before std::scoped_lock existed the standard way to avoid the two mutex deadlock was to agree on a fixed global order for locking and enforce it everywhere such as always locking the mutex with the lower memory address first. This still works today but scoped_lock removes the need to reason about it by hand.

```cpp
#include <iostream>
#include <mutex>

std::mutex mutex1, mutex2;

void consistentThreadA() {
    std::lock_guard<std::mutex> lock1(mutex1); // always mutex1 first
    std::lock_guard<std::mutex> lock2(mutex2); // then mutex2
    std::cout << "Thread A done, consistent order" << std::endl;
}

void consistentThreadB() {
    std::lock_guard<std::mutex> lock1(mutex1); // same order here too
    std::lock_guard<std::mutex> lock2(mutex2);
    std::cout << "Thread B done, consistent order" << std::endl;
}

int main() {
    consistentThreadA();
    consistentThreadB();
    return 0;
}
```

---

## 13. std::shared_mutex For Readers And Writers

Some shared data is read far more often than it is written. std::shared_mutex was added in C++17 and allows any number of readers to hold a shared lock at the same time while still only allowing one writer at a time and blocking readers while a write is in progress.

```cpp
#include <iostream>
#include <mutex>
#include <algorithm>
#include <shared_mutex>

std::shared_mutex smtx;
int sharedValue = 0;

int readValue() {
    std::shared_lock<std::shared_mutex> lock(smtx); // many readers allowed at once
    return sharedValue;
}

void writeValue(int v) {
    std::unique_lock<std::shared_mutex> lock(smtx); // only one writer, blocks all readers too
    sharedValue = v;
}

int main() {
    writeValue(42);
    std::cout << readValue() << std::endl;
    return 0;
}
```

> **Worth it specifically for read heavy workloads**
>
> An ordinary std::mutex would serialize every reader too even though readers never conflict with each other. shared_mutex only pays off when reads genuinely outnumber writes by a wide margin. For balanced or write heavy workloads a plain mutex is simpler and often just as fast.

---

## 14. Common Mistakes

- Calling lock() and unlock() manually instead of using an RAII wrapper and leaving the mutex locked forever after an exception
- Locking two or more mutexes in a different order across different threads and creating a deadlock
- Locking around far more code than actually touches shared data and eliminating most of the benefit of using threads
- Locking an ordinary std::mutex twice from the same thread and deadlocking against itself
- Reaching for recursive_mutex as a quick fix instead of restructuring code that locks the same mutex twice
- Forgetting that a mutex protects code rather than data so every single access to the shared data needs to go through the same lock consistently

---

## 15. A Realistic Worked Example

A small thread safe counter class wraps its own mutex internally so every caller automatically gets correct locking without needing to remember to lock anything themselves.

```cpp
#include <iostream>
#include <vector>
#include <thread>
#include <mutex>
class ThreadSafeCounter {
public:
    void increment() {
        std::lock_guard<std::mutex> lock(mutex);
        count++;
    }

    int get() const {
        std::lock_guard<std::mutex> lock(mutex);
        return count;
    }

private:
    mutable std::mutex mutex;
    int count = 0;
};

int main() {
    ThreadSafeCounter counter;
    std::vector<std::thread> threads;

    for (int i = 0; i < 4; i++) {
        threads.push_back(std::thread([&counter]() {
            for (int j = 0; j < 10000; j++) {
                counter.increment();
            }
        }));
    }

    for (auto& t : threads) {
        t.join();
    }

    std::cout << counter.get() << std::endl; // reliably 40000
    return 0;
}
```

mutable on the mutex member is what allows get() to still lock and unlock it even though get() is a const member function. Locking is itself a mutation of the mutex object even though it does not change count. mutable is exactly the tool from earlier in this course for that specific situation.

---

## 16. std::timed_mutex For Waiting With A Limit

A plain try_lock either succeeds instantly or fails instantly with no in between. std::timed_mutex adds try_lock_for and try_lock_until which wait up to a specified duration before giving up. This is useful when a thread would rather do something else than wait indefinitely.

```cpp
#include <iostream>
#include <mutex>
#include <chrono>

std::timed_mutex tm;

void tryWithTimeout() {
    if (tm.try_lock_for(std::chrono::milliseconds(50))) {
        std::cout << "Got the lock within the timeout" << std::endl;
        tm.unlock();
    } else {
        std::cout << "Gave up waiting after the timeout" << std::endl;
    }
}

int main() {
    tryWithTimeout();
    return 0;
}
```

---

## 17. A Second Worked Example A Thread Safe Cache

A small cache combining a shared_mutex for frequent reads with an occasional write shows the reader writer pattern applied to something more realistic than a single shared integer.

```cpp
#include <iostream>
#include <string>
#include <mutex>
#include <algorithm>
#include <shared_mutex>
#include <unordered_map>

class Cache {
public:
    bool get(const std::string& key, std::string& outValue) {
        std::shared_lock<std::shared_mutex> lock(mutex);
        auto it = data.find(key);
        if (it == data.end()) return false;
        outValue = it->second;
        return true;
    }

    void set(const std::string& key, const std::string& value) {
        std::unique_lock<std::shared_mutex> lock(mutex);
        data[key] = value;
    }

private:
    mutable std::shared_mutex mutex;
    std::unordered_map<std::string, std::string> data;
};

int main() {
    Cache cache;
    cache.set("greeting", "hello");

    std::string result;
    if (cache.get("greeting", result)) {
        std::cout << result << std::endl;
    }
    return 0;
}
```

Any number of threads can call get() at the same time without blocking each other since it only takes a shared lock. set() takes an exclusive lock so it waits for every current reader to finish and blocks any new readers until it completes.

---

## 18. Mutexes And Exception Safety

Every RAII lock wrapper covered in this topic releases its mutex during stack unwinding exactly the same way any other RAII type releases its resource. This means a function that throws partway through a locked section still leaves the mutex correctly unlocked for the next thread to use.

```cpp
#include <iostream>
#include <stdexcept>
#include <mutex>

std::mutex m;

void riskyProtectedWork() {
    std::lock_guard<std::mutex> lock(m);
    throw std::runtime_error("something went wrong");
    // the mutex is still unlocked correctly during unwinding, no special code needed here
}

int main() {
    try {
        riskyProtectedWork();
    } catch (const std::runtime_error& e) {
        std::cout << "Caught: " << e.what() << std::endl;
    }
    return 0;
}
```

> **The pattern generalizes to every lock wrapper covered here**
>
> lock_guard and unique_lock and shared_lock all release their mutex during unwinding the same way. This is exactly why RAII wrappers are used for locking instead of manual lock and unlock calls in the first place.

The next topic builds on unique_lock specifically to cover condition variables. These let a thread wait efficiently for another thread to signal that some condition has become true.

> **A natural next step from everything covered here**
>
> Every locking tool in this topic protects a shared piece of data. A condition variable adds the missing piece of letting one thread efficiently wait for another thread to actually finish changing that data instead of repeatedly checking it in a loop.

Locking alone answers who is allowed to touch shared data right now. A condition variable answers the separate question of when it makes sense to look again.

---

## 19. Key Takeaways

- A mutex allows only one thread to hold it locked at a time and serializes access to whatever it protects
- Manual lock and unlock calls risk leaving a mutex locked forever if an exception occurs in between
- std::lock_guard is the simplest RAII wrapper and locks in its constructor and unlocks in its destructor
- std::unique_lock adds the ability to unlock early or defer locking at the cost of slightly more overhead
- Locking two mutexes in different orders across different threads creates a deadlock
- std::scoped_lock locks any number of mutexes together safely without needing to worry about lock order
- recursive_mutex allows the same thread to lock a mutex more than once but often signals a design worth simplifying
- try_lock attempts a lock without waiting and reports success or failure immediately
- Choosing how much code a lock protects is a real tradeoff between correctness and how much actually runs in parallel
- mutable lets a const member function still lock and unlock a mutex data member
- RAII lock wrappers release their mutex during stack unwinding exactly like any other RAII resource
- std::timed_mutex adds try_lock_for and try_lock_until for waiting up to a limit instead of forever
- std::shared_mutex allows many readers at once but only one writer which suits read heavy shared data
