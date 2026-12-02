# std::async and Futures

*C++ › Multithreading*

Source: https://algorithmxlr8.io/languages/cpp/module-24-multithreading/cpp-std-async-and-futures

The previous topic built a producer consumer queue and a barrier entirely by hand out of a mutex and a condition variable and a shared flag. Getting a single result back from a computation running on another thread is such a common need that the standard library provides a much simpler dedicated tool for exactly that case.

std::async and std::future package up starting a task and waiting for it and retrieving its result behind an interface that hides the mutex and condition variable details entirely.

---

## 1. What This Topic Means By async And future

std::async starts a task and immediately returns a std::future object representing that task's eventual result. Calling get() on the future retrieves the actual value once it is ready. It only blocks if the task has not finished yet.

---

## 2. A Basic std::async Example

```cpp
#include <iostream>
#include <future>

int computeSquare(int n) {
    return n * n;
}

int main() {
    std::future<int> result = std::async(computeSquare, 7);
    std::cout << "Doing other work while the computation runs" << std::endl;
    int value = result.get(); // blocks here if the computation is not done yet
    std::cout << "Result: " << value << std::endl;
    return 0;
}
```

![The lifecycle of an async task and its future](images/cpp-std-async-and-futures/1789234887534-664949881.png)

*async starts the work and returns a future immediately while get retrieves the result whenever it becomes ready*

---

## 3. Launch Policies

std::async accepts an optional launch policy as its first argument controlling whether the task genuinely runs on a new thread or waits to run until get() is actually called.

| Policy | Behavior |
|---|---|
| std::launch::async | Forces the task to start running immediately on a new thread |
| std::launch::deferred | Delays running the task entirely until get() or wait() is called, then runs it on the calling thread |
| The default with no policy specified | Left up to the implementation to choose either behavior |

```cpp
#include <iostream>
#include <future>

int main() {
    auto f1 = std::async(std::launch::async, [] { return 1; });      // definitely a new thread
    auto f2 = std::async(std::launch::deferred, [] { return 2; });   // runs later, on whichever thread calls get

    std::cout << f1.get() << std::endl;
    std::cout << f2.get() << std::endl; // runs right here, at this exact line
    return 0;
}
```

> **The default policy is a common source of surprise**
>
> Calling std::async without an explicit launch policy leaves it up to the standard library implementation whether the task actually runs concurrently at all. Code that genuinely needs parallel execution should specify std::launch::async explicitly rather than relying on the default.

---

## 4. get Can Only Be Called Once

A future represents a one time retrieval of its result. Calling get() a second time on the same future throws std::future_error rather than returning the value again.

```cpp
#include <iostream>
#include <future>

int main() {
    auto f = std::async([] { return 42; });
    int first = f.get();
    std::cout << first << std::endl;

    try {
        int second = f.get(); // throws, already retrieved
    } catch (const std::future_error& e) {
        std::cout << "Caught: " << e.what() << std::endl;
    }
    return 0;
}
```

---

## 5. Exceptions Propagate Through get

If the task running through std::async throws an exception that exception does not appear where the task actually ran. It gets captured and rethrown from inside get() on the calling thread instead. This lets ordinary try catch handle a failure that happened on a completely different thread.

```cpp
#include <iostream>
#include <stdexcept>
#include <future>

int riskyDivide(int a, int b) {
    if (b == 0) throw std::runtime_error("division by zero");
    return a / b;
}

int main() {
    auto f = std::async(std::launch::async, riskyDivide, 10, 0);

    try {
        int result = f.get(); // the exception surfaces right here
    } catch (const std::runtime_error& e) {
        std::cout << "Caught from the async task: " << e.what() << std::endl;
    }
    return 0;
}
```

> **This is a genuinely convenient piece of behavior**
>
> Without std::future an exception thrown on another thread would have no automatic way to reach the calling thread's own try catch block. std::future transports it across the thread boundary automatically.

---

## 6. Checking Status Without Blocking Forever

wait_for and wait_until on a future check whether a result is ready without necessarily blocking until it actually is. Each returns a status describing what happened.

```cpp
#include <iostream>
#include <thread>
#include <future>
#include <chrono>

int slowComputation() {
    std::this_thread::sleep_for(std::chrono::milliseconds(200));
    return 99;
}

int main() {
    auto f = std::async(std::launch::async, slowComputation);

    if (f.wait_for(std::chrono::milliseconds(50)) == std::future_status::ready) {
        std::cout << "Already done" << std::endl;
    } else {
        std::cout << "Not ready yet, doing something else" << std::endl;
    }

    std::cout << f.get() << std::endl; // waits the rest of the way here
    return 0;
}
```

---

## 7. The Temporary Future Trap

A std::future returned by std::async but never stored in a variable is a temporary. That temporary's destructor blocks until the task finishes exactly as if get() had been called immediately. This quietly removes all the concurrency benefit std::async was supposed to provide.

```cpp
#include <iostream>
#include <thread>
#include <future>
#include <chrono>
int slowTask() {
    std::this_thread::sleep_for(std::chrono::milliseconds(200));
    return 1;
}

int main() {
    std::async(std::launch::async, slowTask); // temporary future, blocks right here for 200ms
    std::cout << "This line only runs after the 200ms wait above" << std::endl;
    return 0;
}
```

> **Always store the future in a variable**
>
> Assigning the result of std::async to a named std::future variable is what lets the calling thread actually go do other work while the task runs. Discarding the return value silently turns std::async into a blocking call.

---

## 8. std::promise The Lower Level Building Block

std::async is built on top of a more basic pair of types: std::promise and std::future. A promise lets one thread explicitly set a value while a future on the other end retrieves it. This is useful when the value producing code does not fit naturally into the single function call shape std::async expects.

```cpp
#include <iostream>
#include <chrono>
#include <utility>
#include <future>
#include <thread>

void producer(std::promise<int> prom) {
    std::this_thread::sleep_for(std::chrono::milliseconds(50));
    prom.set_value(42); // fulfills the promise
}

int main() {
    std::promise<int> prom;
    std::future<int> fut = prom.get_future();

    std::thread t(producer, std::move(prom));
    std::cout << "Waiting for the promise to be fulfilled" << std::endl;
    std::cout << fut.get() << std::endl;

    t.join();
    return 0;
}
```

> **A promise can also carry an exception**
>
> prom.set_exception lets the producing thread deliver a failure across to the future's get() the same way std::async does automatically for a thrown exception. This is the actual mechanism async relies on internally.

---

## 9. std::packaged_task

std::packaged_task wraps an ordinary callable together with a future so the task can be handed off or stored or queued somewhere and run later while still connecting back to a future for its eventual result.

```cpp
#include <iostream>
#include <thread>
#include <utility>
#include <future>

int add(int a, int b) { return a + b; }

int main() {
    std::packaged_task<int(int, int)> task(add);
    std::future<int> result = task.get_future();

    std::thread t(std::move(task), 3, 4); // runs the task on a new thread
    std::cout << result.get() << std::endl; // 7
    t.join();
    return 0;
}
```

> **A natural fit for a task queue**
>
> A packaged_task can be moved into a container and run whenever a worker thread is ready for it. This is the standard building block for implementing a thread pool that hands out work items to a fixed set of worker threads.

---

## 10. std::shared_future For Multiple Consumers

A plain std::future can only be retrieved once and cannot be copied. std::shared_future can be copied freely and get() can be called on each copy independently. This is what several different threads need if they all have to read the same eventual result.

```cpp
#include <iostream>
#include <thread>
#include <future>

int main() {
    std::promise<int> prom;
    std::shared_future<int> sharedResult = prom.get_future().share();

    auto reader = [sharedResult]() {
        std::cout << "Read: " << sharedResult.get() << std::endl;
    };

    std::thread t1(reader);
    std::thread t2(reader);

    prom.set_value(100);

    t1.join();
    t2.join();
    return 0;
}
```

---

## 11. void Futures For Waiting Without A Result

A task that produces no meaningful value but still needs to be waited on can use std::future. get() on it returns nothing but still blocks until the task finishes and still rethrows any exception the task threw.

```cpp
#include <iostream>
#include <thread>
#include <chrono>
#include <future>

void logStartup() {
    std::this_thread::sleep_for(std::chrono::milliseconds(50));
    std::cout << "Startup logged" << std::endl;
}

int main() {
    std::future<void> f = std::async(std::launch::async, logStartup);
    std::cout << "Waiting for logging to finish" << std::endl;
    f.get(); // waits, returns nothing
    std::cout << "Continuing after logging finished" << std::endl;
    return 0;
}
```

---

## 12. A Second Worked Example A Simple One Shot Signal

The Event class built with a condition variable in the previous topic can be rebuilt with a promise and future instead. This trades some flexibility for a noticeably simpler implementation for this specific one time use case.

```cpp
#include <iostream>
#include <vector>
#include <thread>
#include <chrono>
#include <future>

class SimpleEvent {
public:
    SimpleEvent() : fut(prom.get_future().share()) {}

    void signal() {
        prom.set_value();
    }

    void wait() {
        fut.get();
    }

private:
    std::promise<void> prom;
    std::shared_future<void> fut;
};

SimpleEvent initEvent;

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

> **shared_future is required here specifically**
>
> Every worker thread needs to independently call wait() which internally calls get(). A plain future only allows one get() call total across the whole program. Sharing it across three separate worker threads requires the shared_future wrapper shown here.

---

## 13. Common Mistakes

- Not storing the future returned by std::async and unknowingly turning it into a blocking call
- Relying on the default launch policy when genuinely concurrent execution was actually required
- Calling get() a second time on the same future and triggering std::future_error
- Forgetting that an exception thrown inside an async task surfaces from get() rather than from where the task actually ran
- Trying to copy a plain std::future instead of using std::shared_future when more than one consumer needs the result
- Reaching for std::async for many small pieces of work instead of a proper thread pool and creating excessive thread creation overhead

---

## 14. A Realistic Worked Example

Running several independent computations in parallel and collecting their results is one of the most natural uses for std::async. It lets unrelated work genuinely overlap without any manual thread or mutex management at all.

```cpp
#include <iostream>
#include <future>
#include <vector>

long long sumRange(int start, int end) {
    long long total = 0;
    for (int i = start; i < end; i++) total += i;
    return total;
}

int main() {
    std::vector<std::future<long long>> futures;
    int chunkSize = 250000;

    for (int i = 0; i < 4; i++) {
        int start = i * chunkSize;
        int end = start + chunkSize;
        futures.push_back(std::async(std::launch::async, sumRange, start, end));
    }

    long long total = 0;
    for (auto& f : futures) {
        total += f.get();
    }

    std::cout << "Total: " << total << std::endl;
    return 0;
}
```

Each chunk of the range sums independently on its own thread while the main thread simply collects every result afterward with get(). No mutex was needed anywhere since each future carries its own independent result with no shared mutable state between the tasks.

---

## 15. Chaining Work After A Future Completes

The standard library covered in this course has no built in way to attach a continuation that runs automatically the moment a future becomes ready. A thread that calls get() is the only way to react to completion. Chaining several dependent async steps together usually means calling get() on one future before starting the next std::async call.

```cpp
#include <iostream>
#include <future>

int step1() { return 10; }
int step2(int input) { return input * 2; }

int main() {
    auto f1 = std::async(std::launch::async, step1);
    int intermediate = f1.get(); // blocks here before step2 can even start

    auto f2 = std::async(std::launch::async, step2, intermediate);
    std::cout << f2.get() << std::endl; // 20
    return 0;
}
```

> **A known limitation of this part of the standard library**
>
> Some other languages and third party libraries offer a then style method that attaches a continuation without blocking the calling thread in between. Achieving that same effect in standard C++ generally requires a hand written task queue built on packaged_task rather than std::async alone.

---

## 16. std::async Compared To Manually Creating A std::thread

| Aspect | std::thread | std::async |
|---|---|---|
| Getting a return value back | Requires manual promise and future setup | Built in through the returned future |
| Exception handling across threads | Requires manual promise::set_exception | Automatic through get() |
| Guaranteed to run concurrently | Yes, always starts a new thread | Only with std::launch::async explicitly specified |
| Forgetting to join or wait | Crashes the program through std::terminate | Silently blocks in the future's destructor instead |

std::async is usually the better default for a single task that produces a result since it removes an entire category of manual bookkeeping that std::thread combined with a hand rolled promise would otherwise require.

---

## 17. A Quick Reference Across This Family Of Types

| Type | Role |
|---|---|
| std::future | Retrieves a single result, once, from whichever type produces it |
| std::shared_future | The same idea but copyable and retrievable from multiple places |
| std::promise | The producing side, sets the value or exception a future will retrieve |
| std::packaged_task | Wraps a callable with a promise built in, useful for deferring or queuing work |

Each of these four types covers a distinct role in the same overall system. Recognizing which one a piece of code is actually using makes the rest of that code much easier to follow.

---

## 18. This Closes Out The Multithreading Module

Threads and mutexes and condition variables and now futures together cover the core toolkit for writing concurrent C++ code. The next module moves on to a set of advanced topics that round out the rest of this course.

> **A summary of when to reach for each tool**
>
> A raw std::thread with a mutex fits ongoing coordination between threads. A condition variable adds efficient waiting for a changing condition. std::async and std::future fit a single task that needs to hand back one result or propagate one exception across a thread boundary.

Real concurrent code often combines several of these tools together rather than relying on only one. Each part of a problem gets matched to whichever tool fits it best.

> **Where to go from here**
>
> Building a small thread pool using packaged_task and a bounded queue from the previous topic combines nearly every idea from this entire module into one project worth attempting once all four topics feel comfortable.

Module 25 picks up next with a set of advanced language level topics unrelated to concurrency and closes out the remaining gaps in this course.

> **A quick look back at this whole module**
>
> std::thread started the raw mechanics of running code on another path of execution. Mutexes and locks kept shared data safe. Condition variables added efficient waiting. Futures closed the loop by making a single result easy to hand back across a thread boundary.

These four topics together form a genuinely usable foundation for writing correct concurrent C++ programs.

---

## 19. Key Takeaways

- std::async starts a task and returns a future representing its eventual result
- get() retrieves the result and only blocks if the task has not finished yet
- std::launch::async forces genuine concurrent execution while the default leaves that choice to the implementation
- get() can only be called once per future since a second call throws std::future_error
- An exception thrown inside an async task is rethrown from get() on the calling thread
- A future returned by std::async but never stored in a variable blocks immediately in its own destructor
- std::promise and std::future are the lower level pair of types std::async is built on top of
- std::packaged_task wraps a callable with a future so it can be stored and run later which suits a thread pool
- std::shared_future allows multiple threads to each independently retrieve the same result
- std::async fits independent parallel computations well but is not a substitute for a proper thread pool under heavy repeated use
- std::future waits for completion and still propagates exceptions even when there is no meaningful return value
- Chaining dependent async steps in standard C++ generally means calling get() before starting the next step
- std::promise::set_exception delivers a failure across threads the same way an uncaught exception inside an async task does automatically
- std::async and a raw thread with a mutex and a condition variable each fit different shapes of concurrency problem
