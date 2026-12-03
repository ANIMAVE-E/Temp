# Memory Visibility

*Master Low Level Design › Concurrency & Thread Safety (LLD Level)*

Source: https://algorithmxlr8.io/lld/memory-visibility

A billing app for small shops in Nagaur syncs orders to the cloud every few seconds. A background thread keeps looping as long as a flag called running stays on. When the shopkeeper closes the app the main thread sets running to false so the loop can stop.

On the developer's laptop this worked every time. On some customers' machines the app never closed. The background thread kept looping forever and the process had to be killed from Task Manager. Sometimes it also uploaded an order twice. The code looked perfectly correct. The bug only appeared in optimised builds on multi core CPUs.

The cause was **memory visibility**. The main thread changed running but the background thread never saw the change. Its CPU core kept reading an old value from a cache or register. Marking the flag as **volatile** in Java and using an atomic in C++ fixed the hang at once. Since then the team treats every value shared between threads as something that needs a visibility guarantee.

![Thread 1 on core 1 sets running to false in core 1 cache which may reach main memory later while thread 2 on core 2 keeps looping because core 2 cache or register still holds running true and may never reload it from main memory](../images/memory-visibility/caches.png)

*A write on one core may stay invisible to another core*

This topic explains **memory visibility**. You will learn why one thread may not see another thread's write and what compilers and CPUs do to cause it. You will also learn the happens before rule and how volatile and atomics and locks fix the problem in Java and C++ and Python. Finally you will learn safe publication and double checked locking and the mistakes that cause these rare and painful bugs.

---

## 1. The Surprise

Most programmers assume that when one thread writes a variable every other thread sees the new value at once. Modern hardware and compilers do not promise that.

| Cause | What Happens |
|---|---|
| CPU caches | Each core keeps its own copy of recently used memory |
| Registers | A loop may keep a variable in a register and never reload it |
| Compiler reordering | The compiler moves reads and writes to run faster |
| CPU reordering | The CPU executes instructions out of order and buffers stores |

### 1.1 A Tiny Example of Reordering

Suppose thread one writes x equals 1 and then y equals 1. Thread two reads y and then x. It is legal for thread two to see y as 1 and x as 0. The compiler or CPU may have reordered the writes or the reads because inside each thread the order did not matter. Only a happens before link forbids this outcome.

All of these are fine for single threaded code. They become bugs only when threads share data without telling the compiler and CPU that the data is shared.

> 💡 **Think of a Notice Sent to Branch Offices**
> 
> Head office changes a rule and writes it in its own register. Each branch office keeps a photocopy of the rule book. Until a branch is told to refresh its copy it keeps following the old rule.
> 
> The fix is a clear rule. Head office must send an official circular and branches must check for circulars before acting. Then every branch sees the change at the right time.
> 
> **Core caches are the photocopies. Volatile and locks are the official circular that forces everyone to see the latest rule.**

---

## 2. The Broken Stop Flag

Here is the stop flag from the billing app without any visibility guarantee.

**java**

```java
public class Main {
    public static void main(String[] args) throws InterruptedException {
        SyncWorker worker = new SyncWorker();
        Thread thread = new Thread(worker);
        thread.start();
        System.out.println("Worker started");
        Thread.sleep(20);
        worker.stop();
        System.out.println("Stop requested");
        thread.join();
        System.out.println("Worker stopped");
    }
}

class SyncWorker implements Runnable {
    private boolean running = true;

    public void run() {
        while (running) {
            uploadPendingOrders();
        }
    }

    public void stop() {
        running = false;
    }

    private void uploadPendingOrders() {
        try {
            Thread.sleep(1);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}
```

**cpp**

```cpp
#include <chrono>
#include <iostream>
#include <thread>

class SyncWorker {
public:
    void run() {
        while (running_) {
            uploadPendingOrders();
        }
    }

    void stop() {
        running_ = false;
    }

private:
    bool running_ = true;

    void uploadPendingOrders() {
        std::this_thread::sleep_for(std::chrono::milliseconds(1));
    }
};

int main() {
    SyncWorker worker;
    std::thread thread(&SyncWorker::run, &worker);
    std::cout << "Worker started" << std::endl;
    std::this_thread::sleep_for(std::chrono::milliseconds(20));
    worker.stop();
    std::cout << "Stop requested" << std::endl;
    thread.join();
    std::cout << "Worker stopped" << std::endl;
    return 0;
}
```

**python**

```python
import threading
import time


def upload_pending_orders():
    time.sleep(0.001)


class SyncWorker:
    def __init__(self):
        self.running = True

    def run(self):
        while self.running:
            upload_pending_orders()

    def stop(self):
        self.running = False


def main():
    worker = SyncWorker()
    thread = threading.Thread(target=worker.run)
    thread.start()
    print("Worker started")
    time.sleep(0.02)
    worker.stop()
    print("Stop requested")
    thread.join()
    print("Worker stopped")


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.Threading;

public class Program
{
    static void Main(string[] args)
    {
        SyncWorker worker = new SyncWorker();
        Thread thread = new Thread(worker.Run);
        thread.Start();
        Console.WriteLine("Worker started");
        Thread.Sleep(20);
        worker.Stop();
        Console.WriteLine("Stop requested");
        thread.Join();
        Console.WriteLine("Worker stopped");
    }
}

class SyncWorker
{
    private bool running = true;

    public void Run()
    {
        while (running)
        {
            UploadPendingOrders();
        }
    }

    public void Stop()
    {
        running = false;
    }

    private void UploadPendingOrders()
    {
        Thread.Sleep(1);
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

type SyncWorker struct {
	running bool
}

func NewSyncWorker() *SyncWorker {
	return &SyncWorker{running: true}
}

func (w *SyncWorker) Run() {
	for w.running {
		w.uploadPendingOrders()
	}
}

func (w *SyncWorker) Stop() {
	w.running = false
}

func (w *SyncWorker) uploadPendingOrders() {
	time.Sleep(time.Millisecond)
}

func main() {
	worker := NewSyncWorker()
	var wg sync.WaitGroup
	wg.Add(1)
	go func() {
		defer wg.Done()
		worker.Run()
	}()
	fmt.Println("Worker started")
	time.Sleep(20 * time.Millisecond)
	worker.Stop()
	fmt.Println("Stop requested")
	wg.Wait()
	fmt.Println("Worker stopped")
}
```

- **Java:** the JIT compiler may hoist the read of running out of the loop so the loop never checks it again.
- **C++:** reading a plain bool that another thread writes is a data race and undefined behaviour. The optimiser may also cache it.
- **Python:** CPython usually sees the change because of the GIL but the language makes no promise and other runtimes may differ.

---

## 3. Happens Before

Java and C++ define a rule called **happens before**. If action A happens before action B then B is guaranteed to see everything A did.

| Rule | Creates Happens Before From |
|---|---|
| Program order | Earlier statements to later ones in the same thread |
| Volatile or atomic | A write to a later read of the same variable |
| Locks | A release of a lock to a later acquire of the same lock |
| Thread start | Code before start to code inside the new thread |
| Thread join | Code inside a thread to code after join returns |

Happens before is transitive. If A happens before B and B happens before C then A happens before C. That is why writing data then writing a volatile flag works. The data write comes before the flag write in program order and the flag write comes before the reader's flag read.

Without one of these links there is no guarantee at all. The JVM and the C++ compiler are free to let a thread see stale data forever.

---

## 4. Fixing the Stop Flag

Give the flag a visibility guarantee.

**java**

```java
public class Main {
    public static void main(String[] args) throws InterruptedException {
        SyncWorker worker = new SyncWorker();
        Thread thread = new Thread(worker);
        thread.start();
        System.out.println("Worker started");
        Thread.sleep(20);
        worker.stop();
        System.out.println("Stop requested");
        thread.join();
        System.out.println("Worker stopped");
    }
}

class SyncWorker implements Runnable {
    private volatile boolean running = true;

    public void run() {
        while (running) {
            uploadPendingOrders();
        }
    }

    public void stop() {
        running = false;
    }

    private void uploadPendingOrders() {
        try {
            Thread.sleep(1);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}
```

**cpp**

```cpp
#include <atomic>
#include <chrono>
#include <iostream>
#include <thread>

class SyncWorker {
public:
    void run() {
        while (running_.load(std::memory_order_acquire)) {
            uploadPendingOrders();
        }
    }

    void stop() {
        running_.store(false, std::memory_order_release);
    }

private:
    std::atomic<bool> running_{true};

    void uploadPendingOrders() {
        std::this_thread::sleep_for(std::chrono::milliseconds(1));
    }
};

int main() {
    SyncWorker worker;
    std::thread thread(&SyncWorker::run, &worker);
    std::cout << "Worker started" << std::endl;
    std::this_thread::sleep_for(std::chrono::milliseconds(20));
    worker.stop();
    std::cout << "Stop requested" << std::endl;
    thread.join();
    std::cout << "Worker stopped" << std::endl;
    return 0;
}
```

**python**

```python
import threading
import time


def upload_pending_orders():
    time.sleep(0.001)


class SyncWorker:
    def __init__(self):
        self._stop_event = threading.Event()

    def run(self):
        while not self._stop_event.is_set():
            upload_pending_orders()

    def stop(self):
        self._stop_event.set()


def main():
    worker = SyncWorker()
    thread = threading.Thread(target=worker.run)
    thread.start()
    print("Worker started")
    time.sleep(0.02)
    worker.stop()
    print("Stop requested")
    thread.join()
    print("Worker stopped")


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.Threading;

public class Program
{
    static void Main(string[] args)
    {
        SyncWorker worker = new SyncWorker();
        Thread thread = new Thread(worker.Run);
        thread.Start();
        Console.WriteLine("Worker started");
        Thread.Sleep(20);
        worker.Stop();
        Console.WriteLine("Stop requested");
        thread.Join();
        Console.WriteLine("Worker stopped");
    }
}

class SyncWorker
{
    private volatile bool running = true;

    public void Run()
    {
        while (running)
        {
            UploadPendingOrders();
        }
    }

    public void Stop()
    {
        running = false;
    }

    private void UploadPendingOrders()
    {
        Thread.Sleep(1);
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
	"time"
)

type SyncWorker struct {
	running int32
}

func NewSyncWorker() *SyncWorker {
	return &SyncWorker{running: 1}
}

func (w *SyncWorker) Run() {
	for atomic.LoadInt32(&w.running) == 1 {
		w.uploadPendingOrders()
	}
}

func (w *SyncWorker) Stop() {
	atomic.StoreInt32(&w.running, 0)
}

func (w *SyncWorker) uploadPendingOrders() {
	time.Sleep(time.Millisecond)
}

func main() {
	worker := NewSyncWorker()
	var wg sync.WaitGroup
	wg.Add(1)
	go func() {
		defer wg.Done()
		worker.Run()
	}()
	fmt.Println("Worker started")
	time.Sleep(20 * time.Millisecond)
	worker.Stop()
	fmt.Println("Stop requested")
	wg.Wait()
	fmt.Println("Worker stopped")
}
```

- **Java volatile:** every read sees the latest write and every write is published at once.
- **C++ atomic:** release on store and acquire on load create happens before between the threads.
- **Python Event:** a threading primitive with built in locking so the change is always seen.

Note that C++ volatile is not the same as Java volatile. In C++ volatile is for hardware registers and does not give thread safety. Always use std::atomic for shared flags in C++.

---

## 5. Publishing Data with a Flag

Volatile also makes earlier plain writes visible. This is how a config object can be published safely.

**java**

```java
public class Main {
    public static void main(String[] args) throws InterruptedException {
        ConfigHolder holder = new ConfigHolder();
        System.out.println("Before publish: " + describe(holder.read()));

        Thread writer = new Thread(() -> holder.publish(new Config("billing", 30)));
        writer.start();
        writer.join();

        final Config[] seen = new Config[1];
        Thread reader = new Thread(() -> seen[0] = holder.read());
        reader.start();
        reader.join();
        System.out.println("After publish: " + describe(seen[0]));
    }

    static String describe(Config config) {
        if (config == null) {
            return "not ready";
        }
        return config.getService() + " timeout " + config.getTimeoutSeconds() + "s";
    }
}

class Config {
    private final String service;
    private final int timeoutSeconds;

    Config(String service, int timeoutSeconds) {
        this.service = service;
        this.timeoutSeconds = timeoutSeconds;
    }

    String getService() {
        return service;
    }

    int getTimeoutSeconds() {
        return timeoutSeconds;
    }
}

class ConfigHolder {
    private Config config;
    private volatile boolean ready = false;

    void publish(Config newConfig) {
        config = newConfig;
        ready = true;
    }

    Config read() {
        if (ready) {
            return config;
        }
        return null;
    }
}
```

**cpp**

```cpp
#include <atomic>
#include <iostream>
#include <string>
#include <thread>

struct Config {
    std::string service;
    int timeoutSeconds;
};

class ConfigHolder {
public:
    void publish(Config* newConfig) {
        config_ = newConfig;
        ready_.store(true, std::memory_order_release);
    }

    Config* read() {
        if (ready_.load(std::memory_order_acquire)) {
            return config_;
        }
        return nullptr;
    }

private:
    Config* config_ = nullptr;
    std::atomic<bool> ready_{false};
};

std::string describe(Config* config) {
    if (config == nullptr) {
        return "not ready";
    }
    return config->service + " timeout " + std::to_string(config->timeoutSeconds) + "s";
}

int main() {
    ConfigHolder holder;
    std::cout << "Before publish: " << describe(holder.read()) << std::endl;

    Config billing{"billing", 30};
    std::thread writer([&holder, &billing]() { holder.publish(&billing); });
    writer.join();

    Config* seen = nullptr;
    std::thread reader([&holder, &seen]() { seen = holder.read(); });
    reader.join();
    std::cout << "After publish: " << describe(seen) << std::endl;
    return 0;
}
```

**python**

```python
import threading


class Config:
    def __init__(self, service, timeout_seconds):
        self.service = service
        self.timeout_seconds = timeout_seconds


class ConfigHolder:
    def __init__(self):
        self._config = None
        self._lock = threading.Lock()

    def publish(self, new_config):
        with self._lock:
            self._config = new_config

    def read(self):
        with self._lock:
            return self._config


def describe(config):
    if config is None:
        return "not ready"
    return f"{config.service} timeout {config.timeout_seconds}s"


def main():
    holder = ConfigHolder()
    print("Before publish: " + describe(holder.read()))

    writer = threading.Thread(target=holder.publish, args=(Config("billing", 30),))
    writer.start()
    writer.join()

    seen = []
    reader = threading.Thread(target=lambda: seen.append(holder.read()))
    reader.start()
    reader.join()
    print("After publish: " + describe(seen[0]))


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.Threading;

public class Program
{
    static void Main(string[] args)
    {
        ConfigHolder holder = new ConfigHolder();
        Console.WriteLine("Before publish: " + Describe(holder.Read()));

        Thread writer = new Thread(() => holder.Publish(new Config("billing", 30)));
        writer.Start();
        writer.Join();

        Config seen = null;
        Thread reader = new Thread(() => { seen = holder.Read(); });
        reader.Start();
        reader.Join();
        Console.WriteLine("After publish: " + Describe(seen));
    }

    static string Describe(Config config)
    {
        if (config == null)
        {
            return "not ready";
        }
        return config.Service + " timeout " + config.TimeoutSeconds + "s";
    }
}

class Config
{
    public string Service { get; private set; }
    public int TimeoutSeconds { get; private set; }

    public Config(string service, int timeoutSeconds)
    {
        Service = service;
        TimeoutSeconds = timeoutSeconds;
    }
}

class ConfigHolder
{
    private Config config;
    private volatile bool ready = false;

    public void Publish(Config newConfig)
    {
        config = newConfig;
        ready = true;
    }

    public Config Read()
    {
        if (ready)
        {
            return config;
        }
        return null;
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

type Config struct {
	Service        string
	TimeoutSeconds int
}

type ConfigHolder struct {
	config *Config
	ready  int32
}

func (h *ConfigHolder) Publish(newConfig *Config) {
	h.config = newConfig
	atomic.StoreInt32(&h.ready, 1)
}

func (h *ConfigHolder) Read() *Config {
	if atomic.LoadInt32(&h.ready) == 1 {
		return h.config
	}
	return nil
}

func describe(config *Config) string {
	if config == nil {
		return "not ready"
	}
	return fmt.Sprintf("%s timeout %ds", config.Service, config.TimeoutSeconds)
}

func main() {
	holder := &ConfigHolder{}
	fmt.Println("Before publish: " + describe(holder.Read()))

	var wg sync.WaitGroup
	wg.Add(1)
	go func() {
		defer wg.Done()
		holder.Publish(&Config{Service: "billing", TimeoutSeconds: 30})
	}()
	wg.Wait()

	var seen *Config
	wg.Add(1)
	go func() {
		defer wg.Done()
		seen = holder.Read()
	}()
	wg.Wait()
	fmt.Println("After publish: " + describe(seen))
}
```

![The writer thread sets config to the new config and then writes ready true to the volatile flag which acts as a release so earlier writes are published then the reader thread reads ready and sees true which acts as an acquire so it also sees the new config](../images/memory-visibility/hb.png)

*A volatile write and read carry earlier writes along with them*

The order matters. Write the data first and the flag last. A reader that sees the flag set is guaranteed to see the data. If the flag were written first a reader could see ready true but a half built config.

---

## 6. Volatile Is Not Atomic

Visibility and atomicity are different guarantees.

| Guarantee | volatile | Atomic Class | Lock |
|---|---|---|---|
| Others see the latest value | Yes | Yes | Yes |
| count plus one is safe | No | Yes | Yes |
| Several fields change together | No | No | Yes |

A volatile int counter still loses updates when two threads increment it. The read and write are each visible but they can interleave. Use AtomicInteger or a lock for that. The **Atomic Operations and CAS** topic covers atomic updates.

---

## 7. Safe Publication and Double Checked Locking

Sharing a newly built object is a common place for visibility bugs.

- **Final fields:** in Java an object's final fields are visible to any thread that sees the object after the constructor finishes.
- **Static initialisers:** class loading publishes static fields safely.
- **Volatile references:** writing a reference to a volatile field publishes the whole object built before it.
- **Concurrent collections:** putting an object into ConcurrentHashMap publishes it safely.

### 7.1 Double Checked Locking

A lazy singleton often checks the instance once without a lock and once inside a lock. Without volatile on the instance field another thread may see a non null reference to an object whose constructor has not finished. Before Java 5 this pattern was famously broken. With a volatile field it is correct. The **Singleton** topic shows the full code.

---

## 8. Choosing a Tool

Pick the simplest tool that gives the guarantee you need.

![When another thread needs to see a write ask whether it is a single flag or value and if yes use volatile or atomic and if several fields are involved use a lock around reads and writes or make the object immutable and publish it once](../images/memory-visibility/tools.png)

*Match the visibility tool to what is shared*

| Need | Tool |
|---|---|
| Stop flag or status flag | volatile in Java or atomic in C++ or Event in Python |
| Counter shared by threads | Atomic class |
| Several related fields | Lock |
| Configuration replaced rarely | Immutable object in a volatile reference |
| Data handed from one thread to another | Blocking queue |

### 8.1 Testing for Visibility Bugs

These bugs hide on a laptop and appear on a busy server. Run stress tests with many threads on machines with many cores. Use tools such as the jcstress project for Java and the C++ ThreadSanitizer which reports data races at run time. Test on ARM machines too because they reorder memory more freely than x86.

Immutable objects are the easiest of all. Once built they never change so there is nothing to keep in sync. Only the reference to them needs to be published safely.

---

## 9. A Worked Example

Here is the Nagaur billing app after the change.

> 💡 **Dry Run**
> 
> - **Bug:** the sync loop never stopped on some customer machines after closing the app.
> - **Cause:** the JIT hoisted the read of running out of the loop in optimised builds.
> - **Fix one:** running became volatile in the Java client.
> - **Fix two:** the config reload now builds a new immutable Config and stores it in a volatile reference.
> - **Fix three:** the order counter became an AtomicLong instead of a plain volatile field.
> - **Testing:** a stress test starts and stops the worker 10,000 times on an 8 core machine.
> - **Result:** zero hung shutdowns in three months and no duplicate uploads.

| Measure | Before | After |
|---|---|---|
| Hung app shutdowns a week | About 30 reports | None |
| Duplicate order uploads | Occasional | None |
| Stress test failures in 10,000 runs | About 40 | 0 |

---

## 10. Real World Examples

Memory visibility rules are defined by languages and hardware.

| Example | Notes |
|---|---|
| Java Memory Model | Defines happens before and volatile and final field rules since Java 5 |
| C++11 memory model | Defines atomics with memory orders such as acquire and release |
| Go memory model | Channels and sync package create happens before |
| x86 and ARM CPUs | ARM reorders more aggressively so bugs appear more often on phones |
| Linux kernel | Uses explicit memory barriers such as smp_mb |

---

## 11. Common Mistakes

These mistakes cause bugs that appear only under load or on certain hardware.

- **Plain boolean stop flags:** loops may never see the change.
- **Using C++ volatile for threads:** it gives no thread safety.
- **Volatile counters:** increments still race.
- **Publishing before construction finishes:** other threads see half built objects.
- **Double checked locking without volatile:** broken singletons.
- **Trusting tests on one machine:** visibility bugs depend on CPU and compiler.
- **Assuming Python rules apply everywhere:** CPython's GIL hides many issues that other runtimes expose.

---

## 12. Questions Interviewers Ask

Memory visibility is a favourite advanced concurrency question.

- **Why might a thread not see another thread's write?** Caches and registers and reordering by the compiler and CPU.
- **What is happens before?** A guarantee that one action's effects are visible to another.
- **What does volatile do in Java?** Makes reads and writes visible across threads and orders them.
- **Is volatile enough for a counter?** No. Use an atomic or a lock.
- **Is C++ volatile the same as Java volatile?** No. Use std::atomic in C++.
- **What is safe publication?** Sharing an object so other threads see it fully built.
- **Why did double checked locking break?** Without volatile a reference could be seen before construction finished.
- **How do locks help visibility?** Releasing a lock publishes writes to the next thread that acquires it.

> **Golden Rule**
> 
> Every value shared between threads needs a visibility guarantee. Use volatile or atomics for single flags and locks or immutable objects for anything larger.

---

## 13. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Problem | A write may stay invisible to other threads |
| Causes | Caches and registers and reordering |
| Happens before | Guarantees visibility between actions |
| Java fix | volatile for flags |
| C++ fix | std::atomic with acquire and release |
| Python fix | Event or Lock |
| Publishing | Data first and flag last |
| volatile counter | Still unsafe |
| Several fields | Use a lock |
| Immutable objects | Easiest to share |
| Singleton | Volatile field for double checked locking |
| Testing | Stress tests on many cores |
