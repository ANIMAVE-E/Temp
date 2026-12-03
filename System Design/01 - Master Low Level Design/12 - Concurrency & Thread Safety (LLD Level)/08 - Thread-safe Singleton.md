# Thread-Safe Singleton

*Master Low Level Design › Concurrency & Thread Safety (LLD Level)*

Source: https://algorithmxlr8.io/lld/thread-safe-singleton

Singleton looks like the easiest pattern in the entire catalog. One class, one static instance, one method to fetch it.

Then you add a second thread and the whole thing quietly falls apart. Two threads can both check the instance, both see nothing there, and both go ahead and build their own copy.

Now you have two loggers, two config objects, or two connection pools that were supposed to be exactly one. The bug does not show up on your laptop. It shows up in production, under load, at the worst possible time.

This lesson walks through why the classic lazy Singleton breaks under concurrency, the fixes that actually work, the ones that only look like they work, and which approach to reach for by default.

---

> A race condition in Singleton creation happens when two threads both read the instance field as null before either one has finished writing to it, so both threads create and both believe they hold the only copy.

Nothing here needs exotic hardware or a huge cluster to reproduce. A single machine with more than one CPU core, running ordinary application code under real traffic, is enough.

That is what makes this such a common interview question and such a common production incident. The fix is small, but skipping it is easy to miss in review.

---

## 1. The Race Condition In Lazy Initialization

The classic lazy Singleton delays creating the object until someone actually asks for it. That is fine in a single threaded program.

The moment two threads can call getInstance at the same time, the check and the create step stop being one atomic operation.

Lazy initialization exists for a good reason, to avoid paying for an object nobody ends up needing. The problem is not laziness itself, it is doing the check and the create without any coordination between threads.

#### Step by step, how it breaks

1. Thread A calls getInstance and reads instance as null.
2. Before Thread A finishes building the object, the scheduler switches to Thread B.
3. Thread B calls getInstance and also reads instance as null, because Thread A has not written anything yet.
4. Both threads now proceed to build a new object.
5. Whichever thread writes last wins the field, but both objects were fully constructed, and any work the first object did before being overwritten is silently lost.

**java**

```java
import java.util.concurrent.CountDownLatch;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        int threadCount = 8;
        Logger[] results = new Logger[threadCount];
        Thread[] threads = new Thread[threadCount];
        CountDownLatch startSignal = new CountDownLatch(1);

        for (int i = 0; i < threadCount; i++) {
            final int idx = i;
            threads[i] = new Thread(() -> {
                try {
                    startSignal.await();
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
                results[idx] = Logger.getInstance();
            });
        }
        for (Thread t : threads) t.start();
        startSignal.countDown();
        for (Thread t : threads) t.join();

        long distinctInstances = java.util.Arrays.stream(results).distinct().count();
        System.out.println("More than one Logger instance was created: " + (distinctInstances > 1));
    }
}

class Logger {

    private static Logger instance;

    private Logger() {
        // pretend this opens a file handle
        try {
            Thread.sleep(20);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }

    public static Logger getInstance() {
        if (instance == null) {           // both threads can pass this check
            instance = new Logger();      // both threads can reach this line
        }
        return instance;
    }
}

// Thread A and Thread B both call Logger.getInstance() at almost
// the same moment. Both can read instance as null before either
// write completes, so two Logger objects get created.

```

**javascript**

```javascript
// JavaScript is single threaded per event loop, so this exact
// interleaving does not happen the same way it does in Java.
// The conceptual equivalent shows up with async work: if
// getInstance does something asynchronous before assigning the
// field, two concurrent callers can both start building the
// object before either finishes.
class Logger {
  static instance = null;

  static async getInstance() {
    if (Logger.instance === null) {
      const built = await Logger.create(); // await yields control here
      Logger.instance = built;             // a second caller can slip in above
    }
    return Logger.instance;
  }

  static async create() {
    return new Logger();
  }
}
```

**python**

```python
import threading
import time

class Logger:
    _instance = None

    def __init__(self):
        time.sleep(0.02)  # pretend this opens a file handle

    @classmethod
    def get_instance(cls):
        if cls._instance is None:      # both threads can pass this check
            cls._instance = Logger()   # both threads can reach this line
        return cls._instance

# Two threads calling Logger.get_instance() at nearly the same
# time can both see _instance as None before either assignment
# happens, due to the GIL switching between bytecode instructions
# at exactly the wrong moment. The result is the same as Java:
# two separate Logger objects, one of them silently discarded.

if __name__ == "__main__":
    results = [None] * 8
    threads = []
    start_signal = threading.Event()

    def worker(idx):
        start_signal.wait()
        results[idx] = Logger.get_instance()

    for i in range(8):
        t = threading.Thread(target=worker, args=(i,))
        threads.append(t)

    for t in threads:
        t.start()
    start_signal.set()
    for t in threads:
        t.join()

    distinct_instances = len(set(id(r) for r in results))
    print(f"More than one Logger instance was created: {str(distinct_instances > 1).lower()}")

```

**cpp**

```cpp
#include <iostream>
#include <thread>
#include <vector>
#include <set>
#include <future>
#include <chrono>

class Logger {
private:
    static Logger* instance;

    Logger() {
        // pretend this opens a file handle
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
    }

public:
    static Logger* getInstance() {
        if (instance == nullptr) {          // both threads can pass this check
            instance = new Logger();        // both threads can reach this line
        }
        return instance;
    }
};

Logger* Logger::instance = nullptr;

// Thread A and Thread B both call Logger::getInstance() at almost
// the same moment. Both can read instance as nullptr before either
// write completes, so two Logger objects can get created.

int main() {
    const int threadCount = 8;
    std::vector<Logger*> results(threadCount, nullptr);
    std::vector<std::thread> threads;
    std::promise<void> startPromise;
    std::shared_future<void> startSignal = startPromise.get_future().share();

    for (int i = 0; i < threadCount; i++) {
        threads.emplace_back([&results, startSignal, i]() {
            startSignal.wait();
            results[i] = Logger::getInstance();
        });
    }
    startPromise.set_value();
    for (auto& t : threads) t.join();

    std::set<Logger*> distinct(results.begin(), results.end());
    std::cout << std::boolalpha << "More than one Logger instance was created: " << (distinct.size() > 1) << std::endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Linq;
using System.Threading;

class Logger
{
    private static Logger instance;

    private Logger()
    {
        Thread.Sleep(20);
    }

    public static Logger GetInstance()
    {
        if (instance == null)
        {
            instance = new Logger();
        }
        return instance;
    }
}

public class Program
{
    static void Main(string[] args)
    {
        int threadCount = 8;
        Logger[] results = new Logger[threadCount];
        Thread[] threads = new Thread[threadCount];
        ManualResetEvent startSignal = new ManualResetEvent(false);

        for (int i = 0; i < threadCount; i++)
        {
            int idx = i;
            threads[i] = new Thread(() =>
            {
                startSignal.WaitOne();
                results[idx] = Logger.GetInstance();
            });
        }
        foreach (Thread t in threads) t.Start();
        startSignal.Set();
        foreach (Thread t in threads) t.Join();

        int distinctInstances = results.Distinct().Count();
        Console.WriteLine("More than one Logger instance was created: " + (distinctInstances > 1 ? "true" : "false"));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
	"time"
)

type Logger struct {
	handle string
}

var instance *Logger

func newLogger() *Logger {
	time.Sleep(20 * time.Millisecond)
	return &Logger{handle: "file"}
}

func GetInstance() *Logger {
	if instance == nil {
		instance = newLogger()
	}
	return instance
}

func main() {
	threadCount := 8
	results := make([]*Logger, threadCount)
	var wg sync.WaitGroup
	startSignal := make(chan struct{})

	for i := 0; i < threadCount; i++ {
		wg.Add(1)
		go func(idx int) {
			defer wg.Done()
			<-startSignal
			results[idx] = GetInstance()
		}(i)
	}
	close(startSignal)
	wg.Wait()

	distinct := make(map[*Logger]bool)
	for _, r := range results {
		distinct[r] = true
	}
	fmt.Printf("More than one Logger instance was created: %t\n", len(distinct) > 1)
}

```

> **Why this is worse than a normal bug**
> 
> The two objects usually behave identically for a while, so the code passes every test that runs on one thread. The failure only appears under real concurrent load, which is exactly when nobody wants to be debugging it.

#### What actually breaks downstream

- A connection pool Singleton created twice means two separate pools quietly splitting your traffic, each with its own connection limit.
- A cache Singleton created twice means writes to one copy are invisible to reads from the other copy, producing stale or inconsistent data.
- A configuration Singleton created twice can mean half your application reads settings loaded before a config reload, and half reads settings loaded after.

---

## 2. The Naive Fix, Synchronizing The Whole Method

The instinctive fix is to slap a lock around the entire method. In Java that means marking getInstance as synchronized.

This does solve the race condition completely. Only one thread can be inside the method at any moment, so the null check and the object creation become effectively atomic.

#### Why it actually works

- Every call to getInstance must first acquire the same lock.
- Only one thread can hold that lock at a time, all other callers wait.
- By the time a waiting thread gets the lock, the first thread has already finished creating the instance, so the null check now correctly returns false for everyone after the first call.

#### Why it is still the wrong fix

The instance only needs protecting during the one time it gets created. After that first call, every future call is just reading a field that never changes again.

A synchronized method forces every single call, forever, to acquire and release a lock, even the millionth call happening long after the object was built. Under heavy concurrent traffic that lock becomes a bottleneck that serializes work that did not need to be serialized.

![Three separate calls to getInstance all queueing on the same shared lock, one at a time, even long after the instance already exists](../images/thread-safe-singleton/1783499322368-673396176.png)

**java**

```java
public class Main {
    public static void main(String[] args) throws InterruptedException {
        int threadCount = 8;
        Logger[] results = new Logger[threadCount];
        Thread[] threads = new Thread[threadCount];

        for (int i = 0; i < threadCount; i++) {
            final int idx = i;
            threads[i] = new Thread(() -> results[idx] = Logger.getInstance());
        }
        for (Thread t : threads) t.start();
        for (Thread t : threads) t.join();

        boolean allSame = java.util.Arrays.stream(results).distinct().count() == 1;
        System.out.println("All threads received the same instance: " + allSame);
    }
}

class Logger {

    private static Logger instance;

    private Logger() {}

    // synchronized here means only one thread can be inside this
    // method at a time, on every single call, not just the first
    public static synchronized Logger getInstance() {
        if (instance == null) {
            instance = new Logger();
        }
        return instance;
    }
}

// Correct, but every caller pays the cost of acquiring a lock,
// even long after instance has been set and will never change.

```

**javascript**

```javascript
// The equivalent overcorrection in JavaScript is wrapping every
// access in a mutex-style lock even after the value is already
// settled. Shown here with a simple async lock to mirror the idea.
class Logger {
  static instance = null;
  static lock = Promise.resolve();

  static async getInstance() {
    // every single call chains onto the lock, forever, even
    // though only the very first call actually needs to wait
    const result = await (Logger.lock = Logger.lock.then(async () => {
      if (Logger.instance === null) {
        Logger.instance = new Logger();
      }
      return Logger.instance;
    }));
    return result;
  }
}
```

**python**

```python
import threading

class Logger:
    _instance = None
    _lock = threading.Lock()

    def __init__(self):
        pass

    @classmethod
    def get_instance(cls):
        # every call acquires the lock, even the ten thousandth
        # call long after _instance was already set
        with cls._lock:
            if cls._instance is None:
                cls._instance = Logger()
            return cls._instance

if __name__ == "__main__":
    results = [None] * 8
    threads = []

    def worker(idx):
        results[idx] = Logger.get_instance()

    for i in range(8):
        t = threading.Thread(target=worker, args=(i,))
        threads.append(t)
    for t in threads:
        t.start()
    for t in threads:
        t.join()

    all_same = len(set(id(r) for r in results)) == 1
    print(f"All threads received the same instance: {str(all_same).lower()}")
```

**cpp**

```cpp
#include <iostream>
#include <thread>
#include <vector>
#include <mutex>
#include <set>

class Logger {
private:
    static Logger* instance;
    static std::mutex mtx;

    Logger() {}

public:
    // the mutex here means only one thread can be inside this
    // function at a time, on every single call, not just the first
    static Logger* getInstance() {
        std::lock_guard<std::mutex> lock(mtx);
        if (instance == nullptr) {
            instance = new Logger();
        }
        return instance;
    }
};

Logger* Logger::instance = nullptr;
std::mutex Logger::mtx;

// Correct, but every caller pays the cost of acquiring a lock,
// even long after instance has been set and will never change.

int main() {
    const int threadCount = 8;
    std::vector<Logger*> results(threadCount, nullptr);
    std::vector<std::thread> threads;

    for (int i = 0; i < threadCount; i++) {
        threads.emplace_back([&results, i]() {
            results[i] = Logger::getInstance();
        });
    }
    for (auto& t : threads) t.join();

    std::set<Logger*> distinct(results.begin(), results.end());
    std::cout << std::boolalpha << "All threads received the same instance: " << (distinct.size() == 1) << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Linq;
using System.Threading;

class Logger
{
    private static Logger instance;
    private static readonly object padlock = new object();

    private Logger()
    {
    }

    public static Logger GetInstance()
    {
        lock (padlock)
        {
            if (instance == null)
            {
                instance = new Logger();
            }
            return instance;
        }
    }
}

public class Program
{
    static void Main(string[] args)
    {
        int threadCount = 8;
        Logger[] results = new Logger[threadCount];
        Thread[] threads = new Thread[threadCount];

        for (int i = 0; i < threadCount; i++)
        {
            int idx = i;
            threads[i] = new Thread(() => results[idx] = Logger.GetInstance());
        }
        foreach (Thread t in threads) t.Start();
        foreach (Thread t in threads) t.Join();

        bool allSame = results.Distinct().Count() == 1;
        Console.WriteLine("All threads received the same instance: " + (allSame ? "true" : "false"));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type Logger struct {
	handle string
}

var (
	instance *Logger
	mu       sync.Mutex
)

func newLogger() *Logger {
	return &Logger{handle: "file"}
}

func GetInstance() *Logger {
	mu.Lock()
	defer mu.Unlock()
	if instance == nil {
		instance = newLogger()
	}
	return instance
}

func main() {
	threadCount := 8
	results := make([]*Logger, threadCount)
	var wg sync.WaitGroup

	for i := 0; i < threadCount; i++ {
		wg.Add(1)
		go func(idx int) {
			defer wg.Done()
			results[idx] = GetInstance()
		}(i)
	}
	wg.Wait()

	distinct := make(map[*Logger]bool)
	for _, r := range results {
		distinct[r] = true
	}
	allSame := len(distinct) == 1
	fmt.Printf("All threads received the same instance: %t\n", allSame)
}

```

> 🧪 **The cost in numbers**
> 
> Picture a getInstance call that happens ten million times a second across a busy service. With a synchronized method, every one of those ten million calls competes for the same lock, even though the object was created on call number one and never changes again. That is ten million unnecessary lock acquisitions for a field that is effectively read only after startup.

#### A tempting but wrong shortcut

Some developers try to reduce the cost by only synchronizing the null check, not the whole method, hoping to shrink the critical section.

That does not work. If the check and the creation are not protected by the same lock together, the two threads can still both pass the check before either one finishes creating the object, and the original race condition comes right back.

---

## 3. Double Checked Locking

Double checked locking keeps the lock, but shrinks what it protects and adds a second check so the lock is only ever paid for once.

The name comes from checking the null condition twice, once before locking and once after.

#### The two checks and why each one exists

1. First check, outside the lock. If the instance already exists, which is true for the overwhelming majority of calls, return it immediately without ever touching the lock.
2. Lock only happens if the first check found instance still null, meaning we might be in the middle of creating it.
3. Second check, inside the lock. Another thread may have already created the instance while we were waiting for the lock, so we check again before creating a second time.
4. Only if the second check also finds null do we actually build the object.

**java**

```java
public class Main {
    public static void main(String[] args) throws InterruptedException {
        int threadCount = 8;
        Logger[] results = new Logger[threadCount];
        Thread[] threads = new Thread[threadCount];

        for (int i = 0; i < threadCount; i++) {
            final int idx = i;
            threads[i] = new Thread(() -> results[idx] = Logger.getInstance());
        }
        for (Thread t : threads) t.start();
        for (Thread t : threads) t.join();

        boolean allSame = java.util.Arrays.stream(results).distinct().count() == 1;
        System.out.println("All threads received the same instance: " + allSame);
    }
}

class Logger {

    private static volatile Logger instance;

    private Logger() {}

    public static Logger getInstance() {
        if (instance == null) {                 // first check, no locking
            synchronized (Logger.class) {
                if (instance == null) {         // second check, inside the lock
                    instance = new Logger();
                }
            }
        }
        return instance;
    }
}

// After the first successful creation, every later call sees a
// non null instance on the first check and returns immediately,
// no lock ever acquired.

```

**javascript**

```javascript
// JavaScript rarely needs this pattern because module level
// singletons already get exactly one initialization, guaranteed
// by the module loader. The conceptual double check shows up when
// initialization is asynchronous and you want to avoid duplicate
// in-flight work.
class Logger {
  static instance = null;
  static creating = null;

  static async getInstance() {
    if (Logger.instance !== null) return Logger.instance; // first check

    if (Logger.creating === null) {                        // guard the create step
      Logger.creating = (async () => new Logger())();
    }
    Logger.instance = await Logger.creating;                // second check equivalent
    return Logger.instance;
  }
}
```

**python**

```python
import threading

class Logger:
    _instance = None
    _lock = threading.Lock()

    def __init__(self):
        pass

    @classmethod
    def get_instance(cls):
        if cls._instance is None:          # first check, no locking
            with cls._lock:
                if cls._instance is None:  # second check, inside the lock
                    cls._instance = Logger()
        return cls._instance

# CPython's GIL makes this pattern less critical than in Java, but
# the shape, check, lock, check again, create, is the same idea and
# works correctly across thread implementations.

if __name__ == "__main__":
    results = [None] * 8
    threads = []

    def worker(idx):
        results[idx] = Logger.get_instance()

    for i in range(8):
        t = threading.Thread(target=worker, args=(i,))
        threads.append(t)
    for t in threads:
        t.start()
    for t in threads:
        t.join()

    all_same = len(set(id(r) for r in results)) == 1
    print(f"All threads received the same instance: {str(all_same).lower()}")
```

**cpp**

```cpp
#include <iostream>
#include <thread>
#include <vector>
#include <mutex>
#include <atomic>
#include <set>

class Logger {
private:
    static std::atomic<Logger*> instance;
    static std::mutex mtx;

    Logger() {}

public:
    static Logger* getInstance() {
        Logger* result = instance.load(std::memory_order_acquire);
        if (result == nullptr) {                       // first check, no locking
            std::lock_guard<std::mutex> lock(mtx);
            result = instance.load(std::memory_order_relaxed);
            if (result == nullptr) {                   // second check, inside the lock
                result = new Logger();
                instance.store(result, std::memory_order_release);
            }
        }
        return result;
    }
};

std::atomic<Logger*> Logger::instance{nullptr};
std::mutex Logger::mtx;

// After the first successful creation, every later call sees a
// non null instance on the first check and returns immediately,
// no lock ever acquired.

int main() {
    const int threadCount = 8;
    std::vector<Logger*> results(threadCount, nullptr);
    std::vector<std::thread> threads;

    for (int i = 0; i < threadCount; i++) {
        threads.emplace_back([&results, i]() {
            results[i] = Logger::getInstance();
        });
    }
    for (auto& t : threads) t.join();

    std::set<Logger*> distinct(results.begin(), results.end());
    std::cout << std::boolalpha << "All threads received the same instance: " << (distinct.size() == 1) << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Linq;
using System.Threading;

class Logger
{
    private static volatile Logger instance;
    private static readonly object padlock = new object();

    private Logger()
    {
    }

    public static Logger GetInstance()
    {
        if (instance == null)
        {
            lock (padlock)
            {
                if (instance == null)
                {
                    instance = new Logger();
                }
            }
        }
        return instance;
    }
}

public class Program
{
    static void Main(string[] args)
    {
        int threadCount = 8;
        Logger[] results = new Logger[threadCount];
        Thread[] threads = new Thread[threadCount];

        for (int i = 0; i < threadCount; i++)
        {
            int idx = i;
            threads[i] = new Thread(() => results[idx] = Logger.GetInstance());
        }
        foreach (Thread t in threads) t.Start();
        foreach (Thread t in threads) t.Join();

        bool allSame = results.Distinct().Count() == 1;
        Console.WriteLine("All threads received the same instance: " + (allSame ? "true" : "false"));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
	"sync/atomic"
)

type Logger struct {
	handle string
}

var (
	instance atomic.Value
	mu       sync.Mutex
)

func newLogger() *Logger {
	return &Logger{handle: "file"}
}

func GetInstance() *Logger {
	if v := instance.Load(); v != nil {
		return v.(*Logger)
	}
	mu.Lock()
	defer mu.Unlock()
	if v := instance.Load(); v != nil {
		return v.(*Logger)
	}
	created := newLogger()
	instance.Store(created)
	return created
}

func main() {
	threadCount := 8
	results := make([]*Logger, threadCount)
	var wg sync.WaitGroup

	for i := 0; i < threadCount; i++ {
		wg.Add(1)
		go func(idx int) {
			defer wg.Done()
			results[idx] = GetInstance()
		}(i)
	}
	wg.Wait()

	distinct := make(map[*Logger]bool)
	for _, r := range results {
		distinct[r] = true
	}
	allSame := len(distinct) == 1
	fmt.Printf("All threads received the same instance: %t\n", allSame)
}

```

![Two threads racing to check and create a Singleton instance at the same time, resulting in two separate objects](../images/thread-safe-singleton/1783494602222-608939424.png)

#### Why the lock name matters

The synchronized block locks on Logger.class, a single object shared by every thread in the JVM for that class. If two different pieces of code locked on two different objects, the lock would provide no real protection at all, since the threads would never actually contend with each other.

---

## 4. Why Volatile Is Not Optional Here

Double checked locking has a famous history of being subtly broken, and the missing piece was always the volatile keyword.

Without volatile, the compiler and the processor are allowed to reorder the steps inside new Logger for performance reasons, as long as the reordering looks harmless to a single thread.

#### The reordering problem in detail

Creating an object is really three separate steps under the hood.

1. Allocate memory for the new object.
2. Run the constructor to initialize its fields.
3. Point the instance variable at that memory.

A compiler is free to reorder steps two and three, because from the point of view of the thread doing the creating, the end result looks identical either way.

The danger is a second thread reading instance in between. If step three has happened but step two has not, that second thread sees instance as non null and returns it immediately, skipping the lock entirely, even though the object it just received is only partially constructed.

![Allocating memory and publishing the reference before the constructor finishes, letting a second thread read a half constructed object](../images/thread-safe-singleton/1783499324563-35900188.png)

> **What volatile actually guarantees**
> 
> Marking the field volatile stops the compiler and processor from reordering the write to that field relative to the writes that happened before it. It also guarantees that once one thread writes to a volatile field, every other thread that later reads it sees that write, along with everything that happened before it. Together those two guarantees are exactly what double checked locking needs to be safe.

**java**

```java
public class Main {
    public static void main(String[] args) throws InterruptedException {
        int threadCount = 8;
        String[] results = new String[threadCount];
        Thread[] threads = new Thread[threadCount];

        for (int i = 0; i < threadCount; i++) {
            final int idx = i;
            threads[i] = new Thread(() -> results[idx] = Logger.getInstance().getStartedAt());
        }
        for (Thread t : threads) t.start();
        for (Thread t : threads) t.join();

        boolean allFullyConstructed = java.util.Arrays.stream(results)
                .allMatch(s -> s.equals("logger-ready"));
        System.out.println("Every thread observed a fully constructed Logger: " + allFullyConstructed);
    }
}

class Logger {

    // without volatile, a second thread could observe a
    // half constructed Logger through this field
    private static volatile Logger instance;

    private final String startedAt;

    private Logger() {
        startedAt = "logger-ready";
    }

    public static Logger getInstance() {
        if (instance == null) {
            synchronized (Logger.class) {
                if (instance == null) {
                    instance = new Logger();  // safe publish, thanks to volatile
                }
            }
        }
        return instance;
    }

    public String getStartedAt() {
        return startedAt;
    }
}

```

**javascript**

```javascript
// JavaScript engines do not expose the same kind of instruction
// reordering to application code, and the single threaded event
// loop means an object reference is either fully assigned or not
// assigned at all from another callback's point of view. There is
// no direct volatile equivalent needed for this specific hazard.
class Logger {
  static instance = null; // assignment here is always seen whole
}
```

**python**

```python
import threading

# CPython protects references with the GIL, so a partially
# constructed object cannot be observed through a normal attribute
# assignment the way it can in Java without volatile. Other Python
# implementations without a GIL would need an explicit memory
# barrier or a lock around both the check and the assignment.
class Logger:
    _instance = None
    _lock = threading.Lock()

    def __init__(self):
        self.started_at = "logger-ready"

    @classmethod
    def get_instance(cls):
        if cls._instance is None:
            with cls._lock:
                if cls._instance is None:
                    cls._instance = Logger()  # safe publish under the lock
        return cls._instance


if __name__ == "__main__":
    results = [None] * 8
    threads = []

    def worker(idx):
        results[idx] = Logger.get_instance().started_at

    for i in range(8):
        t = threading.Thread(target=worker, args=(i,))
        threads.append(t)
    for t in threads:
        t.start()
    for t in threads:
        t.join()

    all_fully_constructed = all(r == "logger-ready" for r in results)
    print(f"Every thread observed a fully constructed Logger: {str(all_fully_constructed).lower()}")
```

**cpp**

```cpp
#include <iostream>
#include <thread>
#include <vector>
#include <mutex>
#include <atomic>
#include <string>

class Logger {
private:
    // without an atomic/acquire-release pair, a second thread could
    // observe a half constructed Logger through this pointer
    static std::atomic<Logger*> instance;
    static std::mutex mtx;

    std::string startedAt;

    Logger() : startedAt("logger-ready") {}

public:
    static Logger* getInstance() {
        Logger* result = instance.load(std::memory_order_acquire);
        if (result == nullptr) {
            std::lock_guard<std::mutex> lock(mtx);
            result = instance.load(std::memory_order_relaxed);
            if (result == nullptr) {
                result = new Logger();
                instance.store(result, std::memory_order_release); // safe publish
            }
        }
        return result;
    }

    const std::string& getStartedAt() const { return startedAt; }
};

std::atomic<Logger*> Logger::instance{nullptr};
std::mutex Logger::mtx;

int main() {
    const int threadCount = 8;
    std::vector<std::string> results(threadCount);
    std::vector<std::thread> threads;

    for (int i = 0; i < threadCount; i++) {
        threads.emplace_back([&results, i]() {
            results[i] = Logger::getInstance()->getStartedAt();
        });
    }
    for (auto& t : threads) t.join();

    bool allFullyConstructed = true;
    for (auto& r : results) {
        if (r != "logger-ready") allFullyConstructed = false;
    }
    std::cout << std::boolalpha << "Every thread observed a fully constructed Logger: " << allFullyConstructed << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Linq;
using System.Threading;

class Logger
{
    private static volatile Logger instance;
    private static readonly object padlock = new object();

    private readonly string startedAt;

    private Logger()
    {
        startedAt = "logger-ready";
    }

    public static Logger GetInstance()
    {
        if (instance == null)
        {
            lock (padlock)
            {
                if (instance == null)
                {
                    instance = new Logger();
                }
            }
        }
        return instance;
    }

    public string GetStartedAt()
    {
        return startedAt;
    }
}

public class Program
{
    static void Main(string[] args)
    {
        int threadCount = 8;
        string[] results = new string[threadCount];
        Thread[] threads = new Thread[threadCount];

        for (int i = 0; i < threadCount; i++)
        {
            int idx = i;
            threads[i] = new Thread(() => results[idx] = Logger.GetInstance().GetStartedAt());
        }
        foreach (Thread t in threads) t.Start();
        foreach (Thread t in threads) t.Join();

        bool allFullyConstructed = results.All(s => s == "logger-ready");
        Console.WriteLine("Every thread observed a fully constructed Logger: " + (allFullyConstructed ? "true" : "false"));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
	"sync/atomic"
)

type Logger struct {
	startedAt string
}

var (
	instance atomic.Value
	mu       sync.Mutex
)

func newLogger() *Logger {
	return &Logger{startedAt: "logger-ready"}
}

func GetInstance() *Logger {
	if v := instance.Load(); v != nil {
		return v.(*Logger)
	}
	mu.Lock()
	defer mu.Unlock()
	if v := instance.Load(); v != nil {
		return v.(*Logger)
	}
	created := newLogger()
	instance.Store(created)
	return created
}

func (l *Logger) GetStartedAt() string {
	return l.startedAt
}

func main() {
	threadCount := 8
	results := make([]string, threadCount)
	var wg sync.WaitGroup

	for i := 0; i < threadCount; i++ {
		wg.Add(1)
		go func(idx int) {
			defer wg.Done()
			results[idx] = GetInstance().GetStartedAt()
		}(i)
	}
	wg.Wait()

	allFullyConstructed := true
	for _, r := range results {
		if r != "logger-ready" {
			allFullyConstructed = false
		}
	}
	fmt.Printf("Every thread observed a fully constructed Logger: %t\n", allFullyConstructed)
}

```

#### The historical name for this bug

This exact failure mode is documented widely enough to have its own name, the double checked locking problem, discussed at length in early 2000s Java literature before the memory model was fixed in Java 5.

Before Java 5, volatile did not even provide the guarantees described above, which meant double checked locking was broken in Java no matter what you did. That history is why some older codebases still avoid the pattern entirely.

---

## 5. Eager Initialization

The simplest fix for the whole problem is to stop being lazy about it.

Create the instance the moment the class is loaded, before any thread could possibly race to create it. The class loader handles the one-time-only guarantee for you.

There is a real cost too, since the object gets built even if nothing ever calls getInstance during that run.

This is often the very first fix engineers reach for once they understand why the lazy version is broken.

#### Why this sidesteps the race entirely

- The class loading mechanism itself guarantees that a class is initialized exactly once, even under concurrent access from multiple threads.
- By the time any thread calls getInstance, the instance field is already set, there is no null window to race inside.
- No lock, no volatile, no double checking, needed anywhere.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Logger first = Logger.getInstance();
        Logger second = Logger.getInstance();
        System.out.println("Same instance both times: " + (first == second));
    }
}

class Logger {

    // created as soon as the class is loaded, before any thread
    // could possibly call getInstance
    private static final Logger instance = new Logger();

    private Logger() {}

    public static Logger getInstance() {
        return instance; // just a read, always safe, always ready
    }
}

```

**javascript**

```javascript
// A module level constant is the eager equivalent in JavaScript.
// Module evaluation happens once, before any importer can observe
// a partially built value.
class Logger {
  constructor() {
    // real setup would go here
  }
}

const instance = new Logger(); // built once, at module load time

module.exports = { getInstance: () => instance };
```

**python**

```python
class Logger:
    def __init__(self):
        pass  # real setup would go here

# built once, at module import time, before any thread could
# reach for it
_instance = Logger()

def get_instance():
    return _instance

if __name__ == "__main__":
    first = get_instance()
    second = get_instance()
    print(f"Same instance both times: {str(first is second).lower()}")
```

**cpp**

```cpp
#include <iostream>

class Logger {
private:
    Logger() {} // real setup would go here

public:
    // created as soon as the program starts, before any thread
    // could possibly call getInstance
    static Logger* instance;

    static Logger* getInstance() {
        return instance; // just a read, always safe, always ready
    }
};

Logger* Logger::instance = new Logger();

int main() {
    Logger* first = Logger::getInstance();
    Logger* second = Logger::getInstance();
    std::cout << std::boolalpha << "Same instance both times: " << (first == second) << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Logger
{
    private static readonly Logger instance = new Logger();

    private Logger()
    {
    }

    public static Logger GetInstance()
    {
        return instance;
    }
}

public class Program
{
    static void Main(string[] args)
    {
        Logger first = Logger.GetInstance();
        Logger second = Logger.GetInstance();
        bool same = ReferenceEquals(first, second);
        Console.WriteLine("Same instance both times: " + (same ? "true" : "false"));
    }
}

```

**go**

```go
package main

import "fmt"

type Logger struct {
	handle string
}

var instance = &Logger{handle: "file"}

func GetInstance() *Logger {
	return instance
}

func main() {
	first := GetInstance()
	second := GetInstance()
	fmt.Printf("Same instance both times: %t\n", first == second)
}

```

Nothing here is exotic, it is just choosing to do the work earlier instead of later.

#### The tradeoff

Eager initialization creates the object whether or not it ever gets used. If construction is expensive, for example opening a real database connection, and some code paths never touch the Singleton at all, that work is wasted.

For a cheap object, this tradeoff is almost never worth worrying about, and eager initialization is usually the least risky choice available.

It is also the easiest version to read at a glance, which counts for a lot when someone else has to maintain this code later.

Most real Java codebases end up preferring this holder trick, or the enum version covered next, over the classic double checked lock.

#### A middle ground worth knowing

Java offers a lazy option that keeps the simplicity of eager initialization, using a private static holder class.

The trick relies on the fact that a nested class is not loaded, and therefore the instance inside it is not created, until something actually references that nested class for the first time. That gives you lazy creation with the same thread safety guarantee as eager initialization, and no explicit locking anywhere.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Logger first = Logger.getInstance();
        Logger second = Logger.getInstance();
        System.out.println("Same instance both times: " + (first == second));
    }
}

class Logger {

    private Logger() {}

    private static class Holder {
        static final Logger INSTANCE = new Logger();
    }

    public static Logger getInstance() {
        return Holder.INSTANCE; // Holder loads, and INSTANCE is
                                 // created, only on first access
    }
}

```

**python**

```python
class Logger:
    def __init__(self):
        pass


class _Holder:
    # _Holder.instance is only created the first time this class
    # attribute is accessed, the closest Python analogy to Java's
    # lazy static holder class loading
    instance = None


def get_instance():
    if _Holder.instance is None:
        _Holder.instance = Logger()
    return _Holder.instance


if __name__ == "__main__":
    first = get_instance()
    second = get_instance()
    print(f"Same instance both times: {str(first is second).lower()}")
```

**cpp**

```cpp
#include <iostream>

class Logger {
private:
    Logger() {}

public:
    static Logger& getInstance() {
        // the C++11 standard guarantees this static local is
        // constructed exactly once, the first time control passes
        // through this line, even under concurrent calls, with no
        // explicit lock needed anywhere in this code
        static Logger instance;
        return instance;
    }
};

int main() {
    Logger& first = Logger::getInstance();
    Logger& second = Logger::getInstance();
    std::cout << std::boolalpha << "Same instance both times: " << (&first == &second) << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Logger
{
    private Logger()
    {
    }

    private static class Holder
    {
        static Holder()
        {
        }

        internal static readonly Logger Instance = new Logger();
    }

    public static Logger GetInstance()
    {
        return Holder.Instance;
    }
}

public class Program
{
    static void Main(string[] args)
    {
        Logger first = Logger.GetInstance();
        Logger second = Logger.GetInstance();
        bool same = ReferenceEquals(first, second);
        Console.WriteLine("Same instance both times: " + (same ? "true" : "false"));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type Logger struct {
	handle string
}

var (
	holderOnce     sync.Once
	holderInstance *Logger
)

func GetInstance() *Logger {
	holderOnce.Do(func() {
		holderInstance = &Logger{handle: "file"}
	})
	return holderInstance
}

func main() {
	first := GetInstance()
	second := GetInstance()
	fmt.Printf("Same instance both times: %t\n", first == second)
}

```

---

## 6. The Enum Based Singleton

Java has one more option that is specific to the language, using an enum with a single value.

The Java language specification guarantees that enum constants are created exactly once, and that creation is inherently thread safe, handled by the JVM itself.

#### What you get for free

1. Thread safety, guaranteed by the JVM, no locks or volatile needed anywhere in your code.
2. Serialization safety, enums cannot be re-created through deserialization the way a normal class can, so you cannot accidentally end up with a second instance after saving and loading state.
3. Reflection resistance, the usual trick of calling a private constructor through reflection to create a second instance does not work on enums.

![A single enum Singleton instance providing thread safety, serialization safety, and reflection resistance all from the JVM](../images/thread-safe-singleton/1783499326514-485160214.png)

**java**

```java
public class Main {
    public static void main(String[] args) {
        // the JVM guarantees INSTANCE is created exactly once, safely,
        // even under concurrent class loading from multiple threads
        Logger.INSTANCE.log("application started");
    }
}

enum Logger {
    INSTANCE;

    public void log(String message) {
        System.out.println(message);
    }
}

```

**javascript**

```javascript
// JavaScript has no enum construct, but a frozen object literal
// exported from a module captures the same spirit, one value,
// created once, never reassignable.
const Logger = Object.freeze({
  log(message) {
    console.log(message);
  },
});

module.exports = Logger;
```

**python**

```python
from enum import Enum

class Logger(Enum):
    INSTANCE = "logger"

    def log(self, message):
        print(message)


if __name__ == "__main__":
    # Python enum members are created once when the module is first
    # imported, and the import system serializes concurrent imports,
    # so this is safe under threads the same way the Java version is
    Logger.INSTANCE.log("application started")
```

**cpp**

```cpp
#include <iostream>
#include <string>

// C++ has no direct equivalent of a Java enum singleton (enums in
// C++ cannot carry methods), so the closest idiomatic match is a
// class whose copy and move operations are explicitly deleted, and
// whose single instance is a static value, not a pointer, so there
// is no separate heap allocation step for anything to race on
class Logger {
public:
    static Logger& instance() {
        static Logger INSTANCE;
        return INSTANCE;
    }

    void log(const std::string& message) {
        std::cout << message << std::endl;
    }

    Logger(const Logger&) = delete;
    Logger& operator=(const Logger&) = delete;

private:
    Logger() = default;
};

int main() {
    // guaranteed to be constructed exactly once, safely, even
    // under concurrent first access, and impossible to copy
    Logger::instance().log("application started");
    return 0;
}
```

**csharp**

```csharp
using System;

sealed class Logger
{
    public static readonly Logger INSTANCE = new Logger();

    private Logger()
    {
    }

    public void Log(string message)
    {
        Console.WriteLine(message);
    }
}

public class Program
{
    static void Main(string[] args)
    {
        Logger.INSTANCE.Log("application started");
    }
}

```

**go**

```go
package main

import "fmt"

type Logger struct {
	name string
}

var INSTANCE = &Logger{name: "logger"}

func (l *Logger) Log(message string) {
	fmt.Println(message)
}

func main() {
	INSTANCE.Log("application started")
}

```

> **Why this feels underused**
> 
> Many developers do not think of enum as a Singleton tool because it looks like it belongs to a completely different job. Effective Java famously argues this is the best approach available in Java for a simple Singleton, precisely because the language itself closes every loophole that the class based versions have to guard against manually.

#### When enum is not a fit

An enum based Singleton cannot extend another class, since every enum already implicitly extends Enum. If your Singleton needs to inherit behavior from an existing base class, this approach will not compile.

For the common case of a simple Singleton with no inheritance requirement, this limitation rarely matters in practice.

---

## 7. Comparing All The Approaches

With five approaches on the table, a side by side comparison makes the tradeoffs concrete instead of abstract.

Each approach trades away something different. Laying them side by side makes the right default much easier to see.

None of these are wrong in every situation. The right choice depends on how expensive the object is to build, whether the language gives you enum, and how much you value simplicity over squeezing out the last bit of laziness.

Read the table below as a decision aid, not a ranking. The best choice for a tiny logger and the best choice for an expensive database connection manager can be two different rows.

| Approach | Thread safe | Lazy | Ongoing lock cost | Notes |
|---|---|---|---|---|
| Naive lazy, no locking | No | Yes | None | Broken under concurrency, can create duplicates |
| Synchronized method | Yes | Yes | Every call | Correct but slow under heavy concurrent load |
| Double checked locking | Yes, with volatile | Yes | Only during first creation | Fast after warmup, needs volatile to be correct |
| Eager initialization | Yes | No | None | Simplest correct option, pays creation cost upfront |
| Static holder class | Yes | Yes | None | Java only, lazy without any explicit locking code |
| Enum based | Yes | No | None | Java only, also gets serialization and reflection safety |

![Double checked locking closing the race, one thread acquires the lock and safely publishes the instance while the other waits and then reads the finished object](../images/thread-safe-singleton/1783494604037-767833874.png)

**✅ Pros**

- Eager initialization is trivial to write and impossible to get wrong.
- Enum based gives thread safety plus serialization and reflection protection for free in Java.
- Double checked locking gives you lazy creation with near zero cost after the first call.

**❌ Cons**

- Eager initialization wastes work if the object is expensive and rarely used.
- Enum based only exists in Java, not portable to other languages.
- Double checked locking is easy to get subtly wrong if volatile is forgotten.

---

## 8. Which One Should You Actually Reach For

If the object is cheap to create, reach for eager initialization first. It is the smallest amount of code, and there is no race condition to reason about because there is no window where the instance is missing.

If you need lazy creation without hand rolling any locking, the static holder class approach gives you that for free in Java, and deserves to be far better known than it is.

If you are in Java specifically and do not need lazy creation, the enum based Singleton is arguably the cleanest option available, since the language closes every backdoor for you.

Reach for double checked locking only when creation is genuinely expensive and you actually need to defer it until first use. Just do not forget volatile, since that single keyword is the difference between a pattern that is famous for working and one that is famous for being broken.

Avoid the plain synchronized method in anything performance sensitive. It is correct, but it pays a lock on every call forever, long after that lock stopped doing any useful work.

![Decision flow for picking a Singleton approach based on whether the object is cheap to build and whether lazy creation is required](../images/thread-safe-singleton/1783499329273-981374568.png)

And whichever version you pick, this is one of those rare corners of software where the simplest looking code is the one most likely to be silently wrong. Take the extra minute to reason through what happens when two threads arrive at the same line at the same time.

A quick mental test that helps, imagine two threads pausing at literally the exact same instruction, then ask what each one sees.

If the answer depends on timing you cannot control, the code is not actually thread safe yet, no matter how it reads.
