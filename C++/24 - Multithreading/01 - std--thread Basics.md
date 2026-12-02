# std::thread Basics

*C++ › Multithreading*

Source: https://algorithmxlr8.io/languages/cpp/module-24-multithreading/cpp-std-thread-basics

Every program covered so far in this course has run one instruction at a time on one path of execution. A modern computer has several processor cores sitting idle unless a program deliberately splits its work into pieces that can run at the same time. std::thread is the standard library tool for doing exactly that.

This topic covers how to create and manage a thread safely. The much harder question of how two threads safely share data gets its own dedicated coverage in the next few topics.

---

## 1. What A Thread Actually Is

A thread is an independent path of execution inside a running program. Every C++ program already has one thread the moment main starts running. std::thread lets a program start additional threads that run alongside that original one. Each gets its own call stack but all of them share the same memory and global variables.

---

## 2. Creating And Starting A Thread

A std::thread starts running the moment it is constructed with a callable to run. There is no separate start call needed since construction and starting happen together.

```cpp
#include <iostream>
#include <thread>

void printMessage() {
    std::cout << "Hello from a thread" << std::endl;
}

int main() {
    std::thread t(printMessage); // starts running immediately
    t.join(); // wait here until t finishes
    std::cout << "Main thread continues after the join" << std::endl;
    return 0;
}
```

![What happens after a thread is created](images/cpp-std-thread-basics/1789233331739-131743894.png)

*A new thread starts running immediately and the program must join or detach it before the thread object is destroyed*

---

## 3. join Waits For A Thread To Finish

join() blocks the calling thread until the target thread completes. Nothing about the two threads is synchronized before that call returns. Any work the new thread was supposed to finish is only guaranteed done once join() has actually returned.

```cpp
#include <iostream>
#include <thread>
#include <chrono>

void slowWork() {
    std::this_thread::sleep_for(std::chrono::milliseconds(100));
    std::cout << "Slow work finished" << std::endl;
}

int main() {
    std::thread t(slowWork);
    std::cout << "Waiting for the thread to finish" << std::endl;
    t.join();
    std::cout << "Definitely finished by now" << std::endl;
    return 0;
}
```

---

## 4. detach Lets A Thread Run Independently

detach() severs the connection between the std::thread object and the actual running thread. That thread then continues on its own even after the std::thread object itself is destroyed. The running thread becomes unjoinable and there is no longer any way to wait for it or get information back from it directly.

```cpp
#include <iostream>
#include <thread>
#include <chrono>

void backgroundTask() {
    std::this_thread::sleep_for(std::chrono::milliseconds(50));
    std::cout << "Background task ran" << std::endl;
}

int main() {
    std::thread t(backgroundTask);
    t.detach(); // main no longer manages this thread's lifetime at all

    std::this_thread::sleep_for(std::chrono::milliseconds(100)); // give it time to finish before main exits
    std::cout << "Main thread done" << std::endl;
    return 0;
}
```

> **Detached threads are genuinely risky**
>
> A detached thread that is still running when main returns gets terminated abruptly along with the whole process. There is no guarantee its work actually finished or that any destructors it depended on ran cleanly. Reach for detach only when a task is truly fire and forget and its incomplete termination at program exit is acceptable.

---

## 5. What Happens Without join Or detach

A std::thread object that still represents a running thread when its destructor runs and has called neither join() nor detach() causes the entire program to call std::terminate immediately. This is a deliberate safety rule rather than an oversight since it forces every thread's fate to be decided explicitly.

```cpp
#include <iostream>
#include <thread>

void doWork() {
    std::cout << "Working" << std::endl;
}

void risky() {
    std::thread t(doWork);
    // no join or detach here, t's destructor runs at the end of this function
} // std::terminate is called right here since t is still joinable

int main() {
    // risky(); // would crash the program, left commented out deliberately
    std::cout << "Not calling the risky function" << std::endl;
    return 0;
}
```

> **Always decide upfront**
>
> Every std::thread should have a clear plan for join or detach before it is even created. RAII style wrapper classes that call join automatically in their destructor are covered further down in this topic and are a common way to make this decision impossible to forget.

---

## 6. Checking Whether A Thread Is Joinable

joinable() reports whether a std::thread object currently represents a running thread that has not yet been joined or detached. It is the standard guard to check before calling join to avoid calling it twice or on a thread that never actually started.

```cpp
#include <iostream>
#include <thread>

int main() {
    std::thread t([]() { std::cout << "Running" << std::endl; });

    if (t.joinable()) {
        t.join();
    }

    if (t.joinable()) {
        std::cout << "This never prints, t was already joined" << std::endl;
    }
    return 0;
}
```

---

## 7. Passing Arguments To A Thread

Extra arguments after the callable are forwarded to it exactly like calling a regular function. They get copied into internal storage owned by the thread rather than referenced directly from the caller.

```cpp
#include <iostream>
#include <string>
#include <thread>

void greet(std::string name, int times) {
    for (int i = 0; i < times; i++) {
        std::cout << "Hello " << name << std::endl;
    }
}

int main() {
    std::thread t(greet, "Asha", 3);
    t.join();
    return 0;
}
```

> **Arguments are copied by default**
>
> Even if greet's parameters were references std::thread copies each argument into its own internal storage first. Passing something by actual reference into a thread needs std::ref which is covered next rather than relying on the parameter type alone.

---

## 8. Passing A Reference With std::ref

std::thread's default copying behavior means a function parameter declared as a reference does not automatically share the original variable with the new thread. std::ref wraps a variable so it genuinely gets passed by reference into the thread instead of being copied.

```cpp
#include <iostream>
#include <thread>
#include <functional>

void increment(int& counter) {
    counter++;
}

int main() {
    int value = 0;
    std::thread t(increment, std::ref(value)); // genuinely shares value with the thread
    t.join();
    std::cout << value << std::endl; // 1
    return 0;
}
```

> **Without std::ref this would not compile or would compile to the wrong behavior**
>
> std::thread's internal storage mechanism cannot bind a plain variable to a reference parameter on its own. std::ref explicitly creates a reference wrapper object that can be copied around safely while still referring back to the original variable.

---

## 9. Starting A Thread With A Lambda

A lambda works directly as a thread's callable with no separate named function needed. This is by far the most common way threads get created in real code.

```cpp
#include <iostream>
#include <thread>

int main() {
    int result = 0;
    std::thread t([&result]() {
        result = 42;
    });
    t.join();
    std::cout << result << std::endl;
    return 0;
}
```

> **Capture by reference has the same danger covered in the lambda topic**
>
> A thread's lambda capturing a local variable by reference must not outlive that variable. join() before the enclosing scope ends is what keeps this example safe since result is guaranteed to still exist when the lambda actually runs.

---

## 10. Starting A Thread With A Member Function

Running a class's member function on a new thread requires passing both the member function pointer and the object it should run on. A member function needs an actual instance to operate on the same way any ordinary member function call does.

```cpp
#include <iostream>
#include <thread>
class Worker {
public:
    void process(int id) {
        std::cout << "Worker processing job " << id << std::endl;
    }
};

int main() {
    Worker w;
    std::thread t(&Worker::process, &w, 7);
    t.join();
    return 0;
}
```

---

## 11. How Many Threads Actually Make Sense

hardware_concurrency() reports the number of threads the hardware can genuinely run at once. The standard does allow it to return 0 if that number cannot be determined. This is a useful hint for deciding how many worker threads to create rather than an exact promise.

```cpp
#include <iostream>
#include <thread>

int main() {
    unsigned int threads = std::thread::hardware_concurrency();
    std::cout << "Hardware supports roughly " << threads << " concurrent threads" << std::endl;
    return 0;
}
```

> **Creating far more threads than this rarely helps**
>
> Threads beyond the number of actual processor cores available end up competing for the same limited hardware and switching between each other rather than doing genuinely more work in parallel. A worker pool sized close to hardware_concurrency() is the common starting point for CPU bound work.

---

## 12. Sleeping The Current Thread

std::this_thread::sleep_for pauses whichever thread calls it for at least the given duration. It applies to the calling thread only and has no effect on any other thread running alongside it.

```cpp
#include <iostream>
#include <thread>
#include <chrono>

int main() {
    std::cout << "Before sleeping" << std::endl;
    std::this_thread::sleep_for(std::chrono::milliseconds(200));
    std::cout << "After sleeping" << std::endl;
    return 0;
}
```

---

## 13. A Thread's Identity

Every thread has an id that can be compared or printed. This is useful for logging which thread produced a given line of output when several are running at once.

```cpp
#include <iostream>
#include <thread>

void report() {
    std::cout << "Running on thread " << std::this_thread::get_id() << std::endl;
}

int main() {
    std::thread t(report);
    std::cout << "Main thread is " << std::this_thread::get_id() << std::endl;
    t.join();
    return 0;
}
```

---

## 14. A Preview Of The Data Race Problem

Two threads reading and writing the exact same variable at the same time without any coordination produces unpredictable results. This example deliberately shows the problem without yet fixing it since protecting shared data properly is the entire subject of the next topic on mutexes and locks.

```cpp
#include <iostream>
#include <thread>

int sharedCounter = 0;

void incrementMany() {
    for (int i = 0; i < 100000; i++) {
        sharedCounter++; // not safe, two threads can interleave here unpredictably
    }
}

int main() {
    std::thread t1(incrementMany);
    std::thread t2(incrementMany);
    t1.join();
    t2.join();

    std::cout << sharedCounter << std::endl; // often not 200000, the exact value is unpredictable
    return 0;
}
```

> **This is not a bug in std::thread**
>
> sharedCounter++ looks like one operation but is really a read followed by an increment followed by a write. When two threads interleave those three steps unluckily one thread's update can be silently lost. The next topic covers std::mutex which is the standard fix for exactly this problem.

---

## 15. A Small RAII Wrapper For A Thread

Applying the same RAII pattern already covered earlier in this course to a thread guarantees join always gets called no matter how the enclosing scope exits. This removes the risk of forgetting and triggering std::terminate.

```cpp
#include <iostream>
#include <thread>
#include <utility>
class JoiningThread {
public:
    explicit JoiningThread(std::thread t) : thread(std::move(t)) {}
    ~JoiningThread() {
        if (thread.joinable()) {
            thread.join();
        }
    }
    JoiningThread(const JoiningThread&) = delete;
    JoiningThread& operator=(const JoiningThread&) = delete;

    std::thread thread;
};

int main() {
    JoiningThread jt(std::thread([]() {
        std::cout << "Running inside a JoiningThread" << std::endl;
    }));
    // join happens automatically when jt goes out of scope, even if an exception were thrown above
    return 0;
}
```

> **The standard library added this pattern officially in C++20**
>
> std::jthread formalizes exactly this idea with automatic joining built directly into the standard library type instead of needing a hand written wrapper like the one above. It is not covered in depth in this course.

---

## 16. Common Mistakes

- Letting a std::thread object be destroyed while still joinable which crashes the whole program through std::terminate
- Assuming a reference parameter alone is enough to share a variable with a thread without wrapping it in std::ref
- Detaching a thread that accesses local variables from the function that created it and risking those variables being destroyed while the thread is still using them
- Creating far more threads than hardware_concurrency() suggests for CPU bound work and expecting proportionally faster results
- Reading or writing a shared variable from multiple threads with no synchronization at all as shown in the data race preview above
- Calling join() twice on the same thread which is undefined behavior once the thread is no longer joinable

---

## 17. A Realistic Worked Example

Splitting a large array's sum into several independent chunks and running each chunk on its own thread shows the core reason threads exist. They do genuinely independent work in parallel rather than sharing mutable state.

```cpp
#include <iostream>
#include <functional>
#include <thread>
#include <vector>

void sumRange(const std::vector<int>& data, size_t start, size_t end, long long& result) {
    long long total = 0;
    for (size_t i = start; i < end; i++) {
        total += data[i];
    }
    result = total; // each thread writes to its own separate result, no shared mutable state
}

int main() {
    std::vector<int> data(1000000, 1); // one million ones
    size_t mid = data.size() / 2;

    long long resultA = 0;
    long long resultB = 0;

    std::thread t1(sumRange, std::cref(data), 0, mid, std::ref(resultA));
    std::thread t2(sumRange, std::cref(data), mid, data.size(), std::ref(resultB));

    t1.join();
    t2.join();

    std::cout << "Total: " << (resultA + resultB) << std::endl; // 1000000
    return 0;
}
```

Each thread writes to its own separate result variable so there is no shared mutable state between them at all and no mutex is needed. This pattern of splitting independent work and combining the results afterward avoids the entire data race problem shown earlier rather than needing to solve it.

---

## 18. Moving A std::thread

A std::thread cannot be copied since two objects should never both claim ownership of the same running thread. It can be moved. Moving transfers ownership of the running thread to a new std::thread object and leaves the source empty.

```cpp
#include <iostream>
#include <utility>
#include <thread>

int main() {
    std::thread original([]() { std::cout << "Running" << std::endl; });
    std::thread moved = std::move(original); // ownership transferred

    std::cout << std::boolalpha << original.joinable() << std::endl; // false
    std::cout << moved.joinable() << std::endl; // true

    moved.join();
    return 0;
}
```

> **This is the same move semantics already covered earlier in this course**
>
> std::thread manages an operating system resource internally which is exactly the kind of thing move only types are built for. Copying it would leave two objects both believing they own and are responsible for joining the same thread.

---

## 19. Storing Threads In A Container

A std::vector of std::thread is the common pattern for managing several worker threads at once since std::thread's move only nature works naturally with a vector's own storage.

```cpp
#include <iostream>
#include <thread>
#include <vector>

int main() {
    std::vector<std::thread> workers;
    for (int i = 0; i < 4; i++) {
        workers.push_back(std::thread([i]() {
            std::cout << "Worker " << i << " running" << std::endl;
        }));
    }

    for (auto& t : workers) {
        t.join();
    }
    return 0;
}
```

---

## 20. Key Takeaways

- A std::thread starts running immediately when constructed with a callable
- join blocks the calling thread until the target thread finishes
- detach lets a thread run fully independently but removes any way to wait for or communicate with it directly
- A joinable std::thread destroyed without join or detach crashes the whole program through std::terminate
- Arguments passed to a thread are copied by default so std::ref is required to genuinely share a variable by reference
- hardware_concurrency reports a hint for how many threads can genuinely run in parallel on the current hardware
- Two threads accessing the same variable without synchronization produce a data race with unpredictable results
- An RAII wrapper that joins in its destructor removes the risk of forgetting to join a thread
- Splitting independent work across threads with separate result variables avoids needing synchronization entirely
