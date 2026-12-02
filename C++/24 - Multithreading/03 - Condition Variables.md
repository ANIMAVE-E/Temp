# Condition Variables

*C++ › Multithreading*

Source: https://algorithmxlr8.io/languages/cpp/module-24-multithreading/cpp-condition-variables

A thread that needs to wait for some condition to become true such as a queue having an item ready to process could technically check that condition over and over in a tight loop. That approach is called busy waiting and burns an entire processor core doing nothing but repeatedly checking. std::condition_variable lets a thread sleep efficiently until another thread specifically wakes it up.

This topic builds directly on the mutex and lock tools from the previous topic. A condition variable never works alone and always pairs with a mutex protecting the actual shared state being waited on.

---

## 1. What This Topic Means By A Condition Variable

A condition variable is an object that lets one or more threads block efficiently until another thread notifies them that something worth checking has changed. It does not hold the condition itself. That lives in ordinary shared data protected by a mutex while the condition variable only handles the sleeping and waking.

---

## 2. Why wait Needs unique_lock Rather Than lock_guard

Waiting on a condition variable has to atomically unlock the mutex and put the thread to sleep as one indivisible step. It then reacquires that same mutex automatically the moment it wakes up. lock_guard has no interface for temporarily releasing its lock mid lifetime. That is exactly what unique_lock was built to support.

```cpp
#include <iostream>
#include <algorithm>
#include <condition_variable>
#include <mutex>

std::mutex m;
std::condition_variable cv;
bool ready = false;

void waiter() {
    std::unique_lock<std::mutex> lock(m); // must be unique_lock, not lock_guard
    cv.wait(lock, [] { return ready; }); // unlocks while sleeping, relocks on wakeup
    std::cout << "Woke up, ready is true" << std::endl;
}

int main() {
    waiter(); // would block forever here since nothing ever sets ready or notifies
    return 0;
}
```

![How a waiting thread and a notifying thread interact](images/cpp-condition-variables/1789234397521-721810117.png)

*wait atomically unlocks and sleeps while notify wakes the sleeping thread which reacquires the mutex and rechecks its condition*

---

## 3. A Basic Wait And Notify Example

One thread waits for a flag to become true while another thread sets that flag and notifies the waiting thread that it should check again.

```cpp
#include <iostream>
#include <chrono>
#include <algorithm>
#include <thread>
#include <condition_variable>
#include <mutex>

std::mutex m;
std::condition_variable cv;
bool ready = false;

void waitForReady() {
    std::unique_lock<std::mutex> lock(m);
    cv.wait(lock, [] { return ready; });
    std::cout << "Ready was set, proceeding" << std::endl;
}

void setReady() {
    std::this_thread::sleep_for(std::chrono::milliseconds(50));
    {
        std::lock_guard<std::mutex> lock(m);
        ready = true;
    }
    cv.notify_one(); // wakes up one waiting thread, if any
}

int main() {
    std::thread waiter(waitForReady);
    std::thread setter(setReady);
    waiter.join();
    setter.join();
    return 0;
}
```

---

## 4. Why The Predicate Version Of wait Is The One To Use

wait can be called with just a lock and no predicate. That version wakes up on any notification and trusts the caller to manually recheck the condition and call wait again if it was not actually true yet. The predicate version shown above handles that recheck loop automatically and also protects against spurious wakeups. Those are a documented possibility where wait can return even without any notify call at all.

```cpp
#include <iostream>
#include <mutex>
#include <condition_variable>
#include <algorithm>
std::mutex m;
std::condition_variable cv;
bool ready = false;

// roughly what the predicate version does internally
void waitManually() {
    std::unique_lock<std::mutex> lock(m);
    while (!ready) { // loop needed for exactly the reasons described above
        cv.wait(lock);
    }
    std::cout << "Ready was set" << std::endl;
}

int main() {
    return 0;
}
```

> **Spurious wakeups are a real documented possibility**
>
> The C++ standard explicitly permits a condition variable to wake a waiting thread without any notify call ever happening. This is tied to how the underlying operating system implements this feature. The predicate version of wait exists specifically so every caller does not have to remember to guard against this by hand.

---

## 5. notify_one Versus notify_all

notify_one wakes at most a single waiting thread. Which one gets chosen is up to the implementation with no guaranteed fairness. notify_all wakes every thread currently waiting on that condition variable and each one then rechecks its own predicate independently.

```cpp
#include <iostream>
#include <vector>
#include <chrono>
#include <algorithm>
#include <thread>
#include <condition_variable>
#include <mutex>

std::mutex m;
std::condition_variable cv;
bool ready = false;

void waitAndReport(int id) {
    std::unique_lock<std::mutex> lock(m);
    cv.wait(lock, [] { return ready; });
    std::cout << "Thread " << id << " woke up" << std::endl;
}

int main() {
    std::vector<std::thread> waiters;
    for (int i = 0; i < 3; i++) {
        waiters.push_back(std::thread(waitAndReport, i));
    }

    std::this_thread::sleep_for(std::chrono::milliseconds(50));
    {
        std::lock_guard<std::mutex> lock(m);
        ready = true;
    }
    cv.notify_all(); // wakes all three waiting threads

    for (auto& t : waiters) t.join();
    return 0;
}
```

> **Choosing between them**
>
> notify_one is enough when only one waiting thread can usefully act on the change such as one item becoming available for exactly one consumer to take. notify_all is needed when every waiting thread might have something valid to do or when it is not safe to assume only one of them cares about the change.

---

## 6. The Lost Wakeup Problem Without A Predicate

If a thread calls notify before another thread has actually started waiting a version of wait with no predicate would simply miss that notification entirely and could sleep forever. Checking the actual condition variable inside the lock before deciding whether to sleep at all closes this gap. This is exactly what the predicate version does automatically.

```cpp
// The predicate version handles this automatically:
// cv.wait(lock, [] { return ready; });
// is roughly:
// while (!ready) { cv.wait(lock); }
// so if ready is already true before wait is ever called, the loop condition
// is false immediately and wait never actually sleeps at all.

int main() {
    return 0;
}
```

---

## 7. A Classic Producer Consumer Queue

A shared queue where one thread pushes items and another thread pops them is the textbook use case for a condition variable. It lets the consumer sleep efficiently whenever the queue is empty instead of repeatedly checking it.

```cpp
#include <iostream>
#include <chrono>
#include <algorithm>
#include <thread>
#include <condition_variable>
#include <mutex>
#include <queue>

std::mutex m;
std::condition_variable cv;
std::queue<int> tasks;
bool finished = false;

void producer() {
    for (int i = 1; i <= 5; i++) {
        {
            std::lock_guard<std::mutex> lock(m);
            tasks.push(i);
        }
        cv.notify_one();
        std::this_thread::sleep_for(std::chrono::milliseconds(10));
    }
    {
        std::lock_guard<std::mutex> lock(m);
        finished = true;
    }
    cv.notify_all();
}

void consumer() {
    while (true) {
        std::unique_lock<std::mutex> lock(m);
        cv.wait(lock, [] { return !tasks.empty() || finished; });

        while (!tasks.empty()) {
            std::cout << "Processing task " << tasks.front() << std::endl;
            tasks.pop();
        }
        if (finished) break;
    }
}

int main() {
    std::thread p(producer);
    std::thread c(consumer);
    p.join();
    c.join();
    return 0;
}
```

The consumer's predicate checks two things at once: whether there is work to do or whether the producer has signaled it is completely done. Either condition is enough to wake up and act. That is why they are combined with an or inside the single predicate lambda.

---

## 8. Waiting With A Timeout

wait_for and wait_until let a thread give up waiting after a limit instead of sleeping indefinitely. Each returns a status that reports whether the wakeup happened because the predicate became true or because the timeout expired first.

```cpp
#include <iostream>
#include <algorithm>
#include <condition_variable>
#include <mutex>
#include <chrono>

std::mutex m;
std::condition_variable cv;
bool ready = false;

void waitWithTimeout() {
    std::unique_lock<std::mutex> lock(m);
    bool success = cv.wait_for(lock, std::chrono::milliseconds(100), [] { return ready; });
    if (success) {
        std::cout << "Became ready in time" << std::endl;
    } else {
        std::cout << "Timed out waiting" << std::endl;
    }
}

int main() {
    waitWithTimeout(); // ready is never set here, so this times out
    return 0;
}
```

---

## 9. Notifying Outside Versus Inside The Lock

Changing the shared state must happen while holding the mutex. The notify call itself is allowed either inside or just after releasing that same lock. Notifying just after unlocking is usually the slightly better choice since it avoids the woken thread immediately blocking again on a mutex the notifier is still holding.

```cpp
#include <mutex>
#include <condition_variable>
std::mutex m;
std::condition_variable cv;
bool ready = false;

void setReadyOptimized() {
    {
        std::lock_guard<std::mutex> lock(m);
        ready = true;
    } // lock released here
    cv.notify_one(); // notified after releasing, the woken thread does not have to wait on the mutex too
}

int main() {
    return 0;
}
```

> **A minor optimization rather than a correctness requirement**
>
> Both orderings are correct. Notifying after unlocking just avoids a brief moment where the newly woken thread would otherwise immediately block again waiting for the same mutex the notifier is still holding.

---

## 10. Bounded Queues And Blocking Producers

A producer consumer queue with a maximum size needs a second condition variable so a producer can wait when the queue is full instead of growing it without limit. Two condition variables cover both directions of waiting on the same shared queue: one for not empty and one for not full.

```cpp
#include <iostream>
#include <algorithm>
#include <thread>
#include <condition_variable>
#include <mutex>
#include <queue>

std::mutex m;
std::condition_variable notEmpty;
std::condition_variable notFull;
std::queue<int> buffer;
const size_t maxSize = 3;

void producer() {
    for (int i = 1; i <= 5; i++) {
        std::unique_lock<std::mutex> lock(m);
        notFull.wait(lock, [] { return buffer.size() < maxSize; });
        buffer.push(i);
        std::cout << "Produced " << i << std::endl;
        lock.unlock();
        notEmpty.notify_one();
    }
}

void consumer() {
    for (int i = 0; i < 5; i++) {
        std::unique_lock<std::mutex> lock(m);
        notEmpty.wait(lock, [] { return !buffer.empty(); });
        int value = buffer.front();
        buffer.pop();
        std::cout << "Consumed " << value << std::endl;
        lock.unlock();
        notFull.notify_one();
    }
}

int main() {
    std::thread p(producer);
    std::thread c(consumer);
    p.join();
    c.join();
    return 0;
}
```

> **Each condition variable watches a different direction**
>
> notFull guards against the producer getting too far ahead while notEmpty guards against the consumer running out of work. Both share the exact same mutex protecting the underlying buffer even though they are two separate condition_variable objects.

---

## 11. Condition Variables And notify_all_at_thread_exit

A rarely needed but documented function called std::notify_all_at_thread_exit arranges for a condition variable to be notified automatically right as a specific thread finishes and its thread local storage is destroyed. Most everyday code notifies explicitly right where the relevant work finishes instead of relying on this.

> **Mentioned for completeness**
>
> This function exists to solve a narrow synchronization problem involving thread local storage cleanup. It shows up rarely enough in ordinary application code that explicit notify calls covered throughout the rest of this topic remain the default choice.

---

## 12. Common Mistakes

- Using lock_guard instead of unique_lock with a condition variable which does not compile since wait needs unique_lock's interface
- Calling the no predicate version of wait and forgetting to loop and recheck the condition manually
- Not guarding against spurious wakeups when using the no predicate version
- Modifying shared state without holding the mutex before calling notify
- Using notify_one when several different waiting threads each need to react which can leave some of them asleep forever
- Forgetting that a condition variable does not remember a notification sent before any thread started waiting which the predicate check handles automatically

---

## 13. A Realistic Worked Example

A simple one shot event class wraps a condition variable behind a clean interface. It is useful for signaling that some setup step has completed before other threads proceed.

```cpp
#include <iostream>
#include <vector>
#include <thread>
#include <mutex>
#include <condition_variable>
#include <chrono>
#include <algorithm>
class Event {
public:
    void signal() {
        {
            std::lock_guard<std::mutex> lock(mutex);
            triggered = true;
        }
        cv.notify_all();
    }

    void wait() {
        std::unique_lock<std::mutex> lock(mutex);
        cv.wait(lock, [this] { return triggered; });
    }

private:
    std::mutex mutex;
    std::condition_variable cv;
    bool triggered = false;
};

Event initEvent;

void worker(int id) {
    initEvent.wait();
    std::cout << "Worker " << id << " starting after init" << std::endl;
}

int main() {
    std::vector<std::thread> workers;
    for (int i = 0; i < 3; i++) {
        workers.push_back(std::thread(worker, i));
    }

    std::this_thread::sleep_for(std::chrono::milliseconds(50));
    std::cout << "Initialization complete" << std::endl;
    initEvent.signal();

    for (auto& t : workers) t.join();
    return 0;
}
```

Every worker thread blocks efficiently inside Event::wait until signal() runs exactly once from wherever initialization finishes. This hides every detail from this entire topic behind a small reusable class with just two clearly named methods: the mutex and the unique_lock and the predicate.

---

## 14. A Second Worked Example A Simple Barrier

A barrier makes a group of threads all wait until every one of them has reached a certain point before any of them is allowed to continue. This is useful for synchronizing the start of a parallel computation.

```cpp
#include <iostream>
#include <vector>
#include <thread>
#include <mutex>
#include <condition_variable>
#include <algorithm>
class Barrier {
public:
    explicit Barrier(int count) : threshold(count) {}

    void arriveAndWait() {
        std::unique_lock<std::mutex> lock(mutex);
        int currentGeneration = generation;
        if (++count == threshold) {
            generation++;
            count = 0;
            cv.notify_all();
        } else {
            cv.wait(lock, [this, currentGeneration] { return generation != currentGeneration; });
        }
    }

private:
    std::mutex mutex;
    std::condition_variable cv;
    int threshold;
    int count = 0;
    int generation = 0;
};

Barrier barrier(3);

void worker(int id) {
    std::cout << "Worker " << id << " ready" << std::endl;
    barrier.arriveAndWait();
    std::cout << "Worker " << id << " proceeding" << std::endl;
}

int main() {
    std::vector<std::thread> workers;
    for (int i = 0; i < 3; i++) {
        workers.push_back(std::thread(worker, i));
    }
    for (auto& t : workers) t.join();
    return 0;
}
```

> **The generation counter avoids a subtle bug**
>
> Without tracking a generation number a thread that arrives at the barrier a second time before every other thread has left the first wait could get confused about which round it is participating in. Comparing against the generation captured at arrival time keeps each round cleanly separated.

---

## 15. std::condition_variable_any

std::condition_variable only works with std::unique_lock specifically. std::condition_variable_any works with any lock type that behaves like BasicLockable including custom lock wrappers or std::shared_lock. It costs slightly more overhead than the plain version.

```cpp
#include <iostream>
#include <condition_variable>
#include <shared_mutex>

std::shared_mutex sm;
std::condition_variable_any cvAny;
bool ready = false;

void waitWithSharedLock() {
    std::shared_lock<std::shared_mutex> lock(sm);
    cvAny.wait(lock, [] { return ready; });
    std::cout << "Ready with a shared_lock" << std::endl;
}

int main() {
    return 0;
}
```

> **Default to the plain version**
>
> std::condition_variable is the right choice for the overwhelming majority of code that pairs a condition variable with an ordinary std::mutex. Reach for the any version only when a genuinely different lock type is already in use.

---

## 16. Timing Considerations With Timeouts

wait_for measures a relative duration starting from when it is called while wait_until targets an absolute point in time. wait_until is the safer choice inside a retry loop since repeatedly calling wait_for with the same duration after each failed attempt can accidentally extend the total wait far past what was originally intended.

```cpp
#include <iostream>
#include <algorithm>
#include <condition_variable>
#include <mutex>
#include <chrono>

std::mutex m;
std::condition_variable cv;
bool ready = false;

void waitUntilDeadline() {
    auto deadline = std::chrono::steady_clock::now() + std::chrono::milliseconds(200);
    std::unique_lock<std::mutex> lock(m);
    bool success = cv.wait_until(lock, deadline, [] { return ready; });
    std::cout << std::boolalpha << success << std::endl;
}

int main() {
    waitUntilDeadline();
    return 0;
}
```

---

## 17. How This Connects To The Next Topic On std::async

Everything in this topic requires manually setting up a mutex and a condition variable and a shared flag just to let one thread wait for a result from another. The next topic covers std::async and std::future which package that entire waiting pattern behind a much simpler interface for the common case of waiting for a single computed result.

> **Condition variables still matter for more complex coordination**
>
> std::future works well for a single result being produced once. Recurring signals or coordination between more than two roles such as the bounded producer consumer queue shown earlier still benefit from a condition variable's more flexible direct control.

Both tools solve real synchronization problems. Knowing which one fits a given situation avoids reaching for the more complicated one when the simpler one would have done the job just as well.

---

## 18. A Table Summarizing The Tools In This Topic

Keeping this short reference in mind avoids reaching for a heavier tool such as a full condition_variable_any when the plain version would have worked just as well.

> **Revisit the producer consumer example as a template**
>
> The bounded queue shown earlier combines almost every tool from this table at once and is worth returning to as a starting point for a real coordination problem.

This closes out the manual synchronization tools this course covers before moving on to the higher level abstractions built on top of them.

> **A reminder before moving on**
>
> Every technique here still depends on getting the mutex and the predicate right by hand. The next topic trades some of that manual control for a much simpler interface suited to the common case of waiting on a single result.

Both approaches remain worth knowing well since real codebases end up using each one exactly where it fits best.

| Tool | Purpose |
|---|---|
| std::condition_variable | Wait for a condition tied to a mutex protected shared state |
| std::condition_variable_any | Same idea but works with any BasicLockable type, not just std::mutex |
| wait with a predicate | The standard safe way to wait, handles spurious wakeups and rechecking automatically |
| notify_one | Wakes a single waiting thread |
| notify_all | Wakes every waiting thread |
| wait_for and wait_until | Add a timeout instead of waiting indefinitely |

---

## 19. Key Takeaways

- A condition variable lets a thread sleep efficiently instead of busy waiting in a loop
- wait requires unique_lock rather than lock_guard since it needs to unlock and relock as part of sleeping and waking
- The predicate version of wait automatically handles rechecking the condition and protects against spurious wakeups
- notify_one wakes a single waiting thread while notify_all wakes every thread currently waiting
- A notification sent before any thread starts waiting is not remembered so only the predicate check protects against this
- Changing shared state must happen while holding the mutex while notifying can happen just before or just after releasing it
- Notifying right after releasing the lock is a small optimization that avoids an immediate second block on the same mutex
- wait_for and wait_until add a timeout so a thread does not wait indefinitely
- A small wrapper class hiding the mutex and condition variable behind clear method names keeps calling code simple
- A bounded queue needs two condition variables since one covers not empty and the other covers not full
- std::condition_variable_any works with any BasicLockable type while the plain version only works with std::unique_lock
- wait_until targets an absolute point in time which is safer than repeated wait_for calls inside a retry loop
- A barrier built on a condition variable can synchronize a fixed group of threads at a shared checkpoint
- Choosing between a condition variable and a future depends on whether coordination is recurring or a single result
