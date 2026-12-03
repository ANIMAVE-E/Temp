# Thread Safety

*Master Low Level Design › Concurrency & Thread Safety (LLD Level)*

Source: https://algorithmxlr8.io/lld/thread-safety

Imagine a bank account shared by a husband and wife. The account balance is ₹10,000. At the exact same moment, both open their banking app and try to transfer ₹8,000. If the bank's system does not properly coordinate these operations, both transactions may read the same balance before either update is recorded.

As a result, both transfers succeed even though the account only had enough money for one. The balance becomes incorrect, money appears to vanish, and the system enters an invalid state.

The **problem isn't that either transaction was wrong in isolation** the problem is that they happened simultaneously and interfered with each other. Software systems face the same challenge whenever multiple threads access and modify shared data at the same time.

---

## 1. What is Thread Safety

Code is thread-safe when it behaves correctly no matter how many threads call it simultaneously and no matter how the operating system happens to interleave their execution.

The danger isn't theoretical it's that `counter++` is not one operation at the machine level. It's read, then add one, then write back. If two threads interleave those three steps, one increment vanishes, silently, with no error and no exception.

> **This lesson covers:** the anatomy of a race condition, the live demonstration below, locks and atomics as the fix, the readers-writer lock optimization, deadlock, and the mistakes that produce thread-safety bugs which only show up under production load.

---

### Without a Lock

When both threads access the shared counter at the same time, neither thread knows what the other is doing. Suppose the counter value is 100. Thread 1 reads 100 and prepares to increment it to 101.

Before it can write the value back, Thread 2 also reads 100 and prepares to increment it to 101. Both threads eventually write 101 to memory.

Although two increments were performed, the counter increased only once. One update was silently overwritten by the other, causing the final result to be lower than expected. This is known as a race condition.

### With a Lock

A lock ensures that only one thread can access the critical section at a time. When Thread 1 acquires the lock, Thread 2 is forced to wait. Thread 1 reads the counter, increments it, writes the updated value back, and then releases the lock.

Only after the lock is released can Thread 2 enter the critical section and perform its increment. Since the operations happen one after another rather than simultaneously, no updates are lost and the final counter value is always correct.

#### 

## 2. What Lock and Unlock Actually Do

Locking is the act of reserving a shared resource so that only one thread can modify it at a time. Unlocking releases that reservation and allows another waiting thread to proceed.

Together, lock and unlock transform a non-deterministic operation into a predictable one by preventing multiple threads from modifying shared state simultaneously.

The unsafe version allows both threads to interfere with each other, while the safe version uses a lock to guarantee that every increment is counted exactly once.

---

## 3. Anatomy of the race

The bug exists because `counter++` is really **three CPU-level steps:** read the current value into a register, increment the register, write the register back to memory.

If thread A reads 41, then thread B also reads 41 before A writes back, both threads compute 42 and both write 42. One increment is lost the counter should be 43.

Both threads are trying to increment the same counter, which initially has a value of **41**.

Thread A reads **41** and calculates **42**, but before it writes the result back, Thread B also reads the same value **41** and calculates **42**. Since memory still contains **41** during this time, both threads think they are working with the latest value.

Thread A writes **42** to memory. Later, Thread B also writes **42**, overwriting the value written by Thread A.

**As a result**, the counter ends at **42** instead of **43**. Even though two increments were performed, only one increment is reflected in the final result. This lost update is a classic **race condition** caused by multiple threads modifying shared data without synchronization.

---

## 4. The fix: mutual exclusion

A lock (mutex) guarantees that only one thread can execute the critical section the read-modify-write sequence at a time. Any other thread that tries to enter while the lock is held simply waits. This serializes the operation without serializing the entire program.

**javascript**

```javascript
// Unsafe — the bug

class Counter {
    private int count = 0;
    void increment() { count++; }  // read-modify-write, not atomic
}

// Fixed — synchronized keyword acquires the object's intrinsic lock

class SafeCounter {
    private int count = 0;
    synchronized void increment() { count++; }
    synchronized int get() { return count; }
}

// Equivalent with an explicit lock — more control, must unlock manually

class SafeCounterExplicit {
    private int count = 0;
    private final ReentrantLock lock = new ReentrantLock();
    void increment() {
        lock.lock();
        try { count++; } finally { lock.unlock(); }  // finally guarantees unlock
    }
}
```

**python**

```python
import threading


# Unsafe, the bug
class Counter:
    def __init__(self):
        self.count = 0

    def increment(self):
        self.count += 1  # read-modify-write, not atomic


# Fixed, an explicit lock guards the critical section
class SafeCounter:
    def __init__(self):
        self.count = 0
        self.lock = threading.Lock()

    def increment(self):
        with self.lock:  # the lock is released automatically, even on exception
            self.count += 1

    def get(self):
        with self.lock:
            return self.count


if __name__ == "__main__":
    safe_counter = SafeCounter()

    def task():
        for _ in range(10000):
            safe_counter.increment()

    t1 = threading.Thread(target=task)
    t2 = threading.Thread(target=task)
    t1.start(); t2.start()
    t1.join(); t2.join()

    print(f"Expected 20000, got: {safe_counter.get()}")
```

**java**

```java
import java.util.concurrent.locks.ReentrantLock;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        SafeCounter safeCounter = new SafeCounter();
        Runnable task = () -> {
            for (int i = 0; i < 10000; i++) safeCounter.increment();
        };

        Thread t1 = new Thread(task);
        Thread t2 = new Thread(task);
        t1.start(); t2.start();
        t1.join(); t2.join();

        System.out.println("Expected 20000, got: " + safeCounter.get());
    }
}

// Unsafe, the bug
class Counter {
    private int count = 0;
    void increment() { count++; }  // read-modify-write, not atomic
    int get() { return count; }
}

// Fixed, synchronized keyword acquires the object's intrinsic lock
class SafeCounter {
    private int count = 0;
    synchronized void increment() { count++; }
    synchronized int get() { return count; }
}

// Equivalent with an explicit lock, more control, must unlock manually
class SafeCounterExplicit {
    private int count = 0;
    private final ReentrantLock lock = new ReentrantLock();
    void increment() {
        lock.lock();
        try { count++; } finally { lock.unlock(); }  // finally guarantees unlock
    }
    int get() { return count; }
}

```

**cpp**

```cpp
#include <iostream>
#include <mutex>
#include <thread>
using namespace std;

// Unsafe, the bug
class Counter {
    int count = 0;
public:
    void increment() { count++; }  // read-modify-write, not atomic
    int get() { return count; }
};

// Fixed, std::mutex guards the critical section
class SafeCounter {
    int count = 0;
    mutex mtx;
public:
    void increment() {
        lock_guard<mutex> guard(mtx);  // released automatically when guard goes out of scope
        count++;
    }
    int get() {
        lock_guard<mutex> guard(mtx);
        return count;
    }
};

int main() {
    SafeCounter safeCounter;
    auto task = [&]() {
        for (int i = 0; i < 10000; i++) safeCounter.increment();
    };

    thread t1(task);
    thread t2(task);
    t1.join();
    t2.join();

    cout << "Expected 20000, got: " << safeCounter.get() << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Threading;

public class Program
{
    public static void Main(string[] args)
    {
        SafeCounter safeCounter = new SafeCounter();
        ThreadStart task = () =>
        {
            for (int i = 0; i < 10000; i++) safeCounter.Increment();
        };

        Thread t1 = new Thread(task);
        Thread t2 = new Thread(task);
        t1.Start(); t2.Start();
        t1.Join(); t2.Join();

        Console.WriteLine("Expected 20000, got: " + safeCounter.Get());
    }
}

class Counter
{
    private int count = 0;
    public void Increment() { count++; }
    public int Get() { return count; }
}

class SafeCounter
{
    private int count = 0;
    private readonly object sync = new object();

    public void Increment()
    {
        lock (sync) { count++; }
    }

    public int Get()
    {
        lock (sync) { return count; }
    }
}

class SafeCounterExplicit
{
    private int count = 0;
    private readonly object sync = new object();

    public void Increment()
    {
        Monitor.Enter(sync);
        try { count++; } finally { Monitor.Exit(sync); }
    }

    public int Get() { return count; }
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type Counter struct {
	count int
}

func (c *Counter) Increment() { c.count++ }

func (c *Counter) Get() int { return c.count }

type SafeCounter struct {
	mu    sync.Mutex
	count int
}

func (c *SafeCounter) Increment() {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.count++
}

func (c *SafeCounter) Get() int {
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.count
}

type SafeCounterExplicit struct {
	lock  sync.Mutex
	count int
}

func (c *SafeCounterExplicit) Increment() {
	c.lock.Lock()
	c.count++
	c.lock.Unlock()
}

func (c *SafeCounterExplicit) Get() int { return c.count }

func main() {
	safeCounter := &SafeCounter{}
	var wg sync.WaitGroup
	task := func() {
		defer wg.Done()
		for i := 0; i < 10000; i++ {
			safeCounter.Increment()
		}
	}

	wg.Add(2)
	go task()
	go task()
	wg.Wait()

	fmt.Printf("Expected 20000, got: %d\n", safeCounter.Get())
}

```

The problem occurs because multiple threads are allowed to access and modify the shared counter at the same time. The solution is **mutual exclusion**, which means ensuring that only one thread can enter the critical section at any given moment.

When a thread wants to update the counter, it first acquires a lock. While that lock is held, all other threads must wait.

The thread reads the current value, performs the increment, writes the updated value back to memory, and then releases the lock. Only after the lock is released can another thread enter and perform its update.

By forcing threads to access shared data one at a time, mutual exclusion prevents race conditions and guarantees that every increment is counted correctly. Instead of competing with each other, the threads take turns, ensuring the final result is always correct and predictable.

> **Note**
> 
> **Note Python's case specifically:** even with the GIL,`count += 1`is not guaranteed atomic, because it compiles to multiple bytecode instructions and the GIL can switch threads between any two of them. 
> 
> The GIL prevents true parallel execution of Python bytecode, but it does not prevent interleaving the lock is still required.

---

## 5. A lighter alternative: atomics

For simple operations like incrementing a counter, a full mutex is heavier than necessary. Atomic types provide hardware-level guaranteed atomicity for single operations no lock acquisition overhead, no possibility of blocking.

**javascript**

```javascript
import java.util.concurrent.atomic.AtomicInteger;

class AtomicCounter {
    private final AtomicInteger count = new AtomicInteger(0);

    void increment() {
        count.incrementAndGet();  // single CPU-level atomic instruction
    }
    int get() { return count.get(); }
}
// No lock object, no contention blocking — uses CAS (compare-and-swap) internally
```

**python**

```python
import multiprocessing
import threading


# Python's standard library doesn't have a true lock-free CAS-based atomic int
# for threads; multiprocessing.Value provides the closest built-in equivalent,
# an integer with its own internal lock, used here across threads for demonstration
class AtomicCounter:
    def __init__(self):
        self._value = multiprocessing.Value("i", 0)

    def increment(self):
        with self._value.get_lock():
            self._value.value += 1

    def get(self):
        return self._value.value


if __name__ == "__main__":
    counter = AtomicCounter()

    def task():
        for _ in range(10000):
            counter.increment()

    t1 = threading.Thread(target=task)
    t2 = threading.Thread(target=task)
    t1.start(); t2.start()
    t1.join(); t2.join()

    print(f"Expected 20000, got: {counter.get()}")
```

**java**

```java
import java.util.concurrent.atomic.AtomicInteger;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        AtomicCounter counter = new AtomicCounter();
        Runnable task = () -> {
            for (int i = 0; i < 10000; i++) counter.increment();
        };

        Thread t1 = new Thread(task);
        Thread t2 = new Thread(task);
        t1.start(); t2.start();
        t1.join(); t2.join();

        System.out.println("Expected 20000, got: " + counter.get());
    }
}

class AtomicCounter {
    private final AtomicInteger count = new AtomicInteger(0);

    void increment() {
        count.incrementAndGet();  // single CPU-level atomic instruction
    }
    int get() { return count.get(); }
}
// No lock object, no contention blocking, uses CAS (compare-and-swap) internally

```

**cpp**

```cpp
#include <atomic>
#include <iostream>
#include <thread>
using namespace std;

class AtomicCounter {
    atomic<int> count{0};
public:
    void increment() {
        count.fetch_add(1, memory_order_relaxed);  // single CPU-level atomic instruction
    }
    int get() { return count.load(); }
};
// No lock object, no contention blocking, uses CAS (compare-and-swap) internally

int main() {
    AtomicCounter counter;
    auto task = [&]() {
        for (int i = 0; i < 10000; i++) counter.increment();
    };

    thread t1(task);
    thread t2(task);
    t1.join();
    t2.join();

    cout << "Expected 20000, got: " << counter.get() << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Threading;

public class Program
{
    public static void Main(string[] args)
    {
        AtomicCounter counter = new AtomicCounter();
        ThreadStart task = () =>
        {
            for (int i = 0; i < 10000; i++) counter.Increment();
        };

        Thread t1 = new Thread(task);
        Thread t2 = new Thread(task);
        t1.Start(); t2.Start();
        t1.Join(); t2.Join();

        Console.WriteLine("Expected 20000, got: " + counter.Get());
    }
}

class AtomicCounter
{
    private int count = 0;

    public void Increment()
    {
        Interlocked.Increment(ref count);
    }

    public int Get() { return Volatile.Read(ref count); }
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

type AtomicCounter struct {
	count int32
}

func (c *AtomicCounter) Increment() {
	atomic.AddInt32(&c.count, 1)
}

func (c *AtomicCounter) Get() int32 { return atomic.LoadInt32(&c.count) }

func main() {
	counter := &AtomicCounter{}
	var wg sync.WaitGroup
	task := func() {
		defer wg.Done()
		for i := 0; i < 10000; i++ {
			counter.Increment()
		}
	}

	wg.Add(2)
	go task()
	go task()
	wg.Wait()

	fmt.Printf("Expected 20000, got: %d\n", counter.Get())
}

```

## 

## 6. Readers-Writer lock

A plain mutex serializes everyone, even when ten threads only want to read a value that never changes during their visit. A readers-writer lock allows any number of concurrent readers, but gives exclusive access to a single writer when one needs to modify the data.

This is the right tool when reads vastly outnumber writes a configuration cache, for example.

**javascript**

```javascript
import java.util.concurrent.locks.ReentrantReadWriteLock;

class ConfigCache {
    private Map<String, String> data = new HashMap<>();
    private final ReentrantReadWriteLock rwLock = new ReentrantReadWriteLock();

    String get(String key) {
        rwLock.readLock().lock();  // many readers can hold this simultaneously
        try { return data.get(key); }
        finally { rwLock.readLock().unlock(); }
    }

    void set(String key, String value) {
        rwLock.writeLock().lock();  // exclusive — blocks all readers and writers
        try { data.put(key, value); }
        finally { rwLock.writeLock().unlock(); }
    }
}
```

**python**

```python
import threading


# Python's standard library has no built-in reader-writer lock,
# this is the standard textbook technique to build one from a plain Lock
class ReadWriteLock:
    def __init__(self):
        self._read_ready = threading.Condition(threading.Lock())
        self._readers = 0

    def acquire_read(self):
        with self._read_ready:
            self._readers += 1

    def release_read(self):
        with self._read_ready:
            self._readers -= 1
            if self._readers == 0:
                self._read_ready.notify_all()

    def acquire_write(self):
        self._read_ready.acquire()
        while self._readers > 0:
            self._read_ready.wait()

    def release_write(self):
        self._read_ready.release()


class ConfigCache:
    def __init__(self):
        self.data = {}
        self.rw_lock = ReadWriteLock()

    def get(self, key):
        self.rw_lock.acquire_read()  # many readers can hold this simultaneously
        try:
            return self.data.get(key)
        finally:
            self.rw_lock.release_read()

    def set(self, key, value):
        self.rw_lock.acquire_write()  # exclusive, blocks all readers and writers
        try:
            self.data[key] = value
        finally:
            self.rw_lock.release_write()


if __name__ == "__main__":
    cache = ConfigCache()
    cache.set("timeout", "30s")
    print(f"timeout = {cache.get('timeout')}")
```

**java**

```java
import java.util.*;
import java.util.concurrent.locks.ReentrantReadWriteLock;

public class Main {
    public static void main(String[] args) {
        ConfigCache cache = new ConfigCache();
        cache.set("timeout", "30s");
        System.out.println("timeout = " + cache.get("timeout"));
    }
}

class ConfigCache {
    private Map<String, String> data = new HashMap<>();
    private final ReentrantReadWriteLock rwLock = new ReentrantReadWriteLock();

    String get(String key) {
        rwLock.readLock().lock();  // many readers can hold this simultaneously
        try { return data.get(key); }
        finally { rwLock.readLock().unlock(); }
    }

    void set(String key, String value) {
        rwLock.writeLock().lock();  // exclusive, blocks all readers and writers
        try { data.put(key, value); }
        finally { rwLock.writeLock().unlock(); }
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <mutex>
#include <shared_mutex>
#include <string>
#include <unordered_map>
using namespace std;

class ConfigCache {
    unordered_map<string, string> data;
    shared_mutex rwLock;
public:
    string get(const string& key) {
        shared_lock<shared_mutex> lock(rwLock);  // many readers can hold this simultaneously
        auto it = data.find(key);
        return it != data.end() ? it->second : "";
    }

    void set(const string& key, const string& value) {
        unique_lock<shared_mutex> lock(rwLock);  // exclusive, blocks all readers and writers
        data[key] = value;
    }
};

int main() {
    ConfigCache cache;
    cache.set("timeout", "30s");
    cout << "timeout = " << cache.get("timeout") << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Threading;

public class Program
{
    public static void Main(string[] args)
    {
        ConfigCache cache = new ConfigCache();
        cache.Set("timeout", "30s");
        Console.WriteLine("timeout = " + cache.Get("timeout"));
    }
}

class ConfigCache
{
    private Dictionary<string, string> data = new Dictionary<string, string>();
    private readonly ReaderWriterLockSlim rwLock = new ReaderWriterLockSlim();

    public string Get(string key)
    {
        rwLock.EnterReadLock();
        try
        {
            string value;
            return data.TryGetValue(key, out value) ? value : null;
        }
        finally { rwLock.ExitReadLock(); }
    }

    public void Set(string key, string value)
    {
        rwLock.EnterWriteLock();
        try { data[key] = value; }
        finally { rwLock.ExitWriteLock(); }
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

type ConfigCache struct {
	data   map[string]string
	rwLock sync.RWMutex
}

func NewConfigCache() *ConfigCache {
	return &ConfigCache{data: make(map[string]string)}
}

func (c *ConfigCache) Get(key string) string {
	c.rwLock.RLock()
	defer c.rwLock.RUnlock()
	return c.data[key]
}

func (c *ConfigCache) Set(key, value string) {
	c.rwLock.Lock()
	defer c.rwLock.Unlock()
	c.data[key] = value
}

func main() {
	cache := NewConfigCache()
	cache.Set("timeout", "30s")
	fmt.Println("timeout = " + cache.Get("timeout"))
}

```

So, Readers-Writer Lock is an optimization used when a shared resource is read frequently but updated rarely.

Instead of allowing only one thread at a time, it permits multiple readers to access the data simultaneously because reading does not modify the state.

In the diagram, Reader A, Reader B, and Reader C are all reading the same configuration cache at the same time.

Since none of them are changing the data, they can safely proceed concurrently without blocking each other, improving throughput and reducing waiting time.

When a writer needs to update the cache, the situation changes. The writer must obtain exclusive access to the resource.

During the update, no readers are allowed to read the cache, and no other writers can modify it. This guarantees that readers never see partially updated data and that the cache remains consistent.

In short, a Readers-Writer Lock allows **many readers at the same time**, but when a write operation occurs, the writer gets exclusive access until the update is complete.

This makes it ideal for systems such as configuration caches, product catalogs, routing tables, and reference data where reads greatly outnumber writes.

---

## 7. Deadlock ( the cost of locking wrong )

**Locks fix races but introduce a new failure mode: **two threads each hold a lock the other needs, and neither will ever release. The classic scenario is two threads acquiring the same two locks in opposite order.

This diagram shows a **deadlock**, a situation where two threads are waiting for each other forever.

**Thread A** has already acquired **Lock 1** and now wants **Lock 2** to continue its work. At the same time, Thread B has already acquired **Lock 2** and wants **Lock 1** to continue.

**Thread A** cannot proceed until Thread B releases Lock 2, and Thread B cannot proceed until Thread A releases Lock 1. Since both threads are waiting for a lock that the other thread is holding, neither can make progress.

As a result, both threads become permanently blocked, the application stops making progress, and the system enters a deadlock state. This is often called a **circular wait**, where each thread is waiting for a resource held by another thread in the cycle.

1. Always acquire locks in a consistent global order.**If every thread acquires Lock 1 before Lock 2, the circular wait shown above becomes structurally impossible one thread will always get Lock 1 first and proceed.
2. Keep critical sections small.**Acquire the lock right before the shared data access, release it right after. Don't do I/O, logging, or other slow work while holding a lock.
3. Never call back into unknown code while holding a lock.**A callback or event listener might try to acquire the same lock, or a different lock in conflicting order, causing deadlock from code you don't control.
4. Use a timeout on lock acquisition where deadlock would be catastrophic.**`tryLock(timeout)`in Java or a timed`std::unique_lock`in C++ lets the program detect and recover from a stuck lock rather than hanging forever.

---

## 8. Immutability

The simplest way to make data thread-safe is to make it impossible to mutate.

An immutable object** can be freely shared and read by any number of threads with zero synchronization, because there is no write to race against. This is why functional-style code with immutable data structures is naturally easier to parallelize.

**javascript**

```javascript
// Immutable — final fields, no setters, safe to share across any number of threads

final class Money {
    private final long cents;
    private final String currency;

    Money(long cents, String currency) {
        this.cents = cents; this.currency = currency;
    }
    Money add(Money other) {
        return new Money(this.cents + other.cents, currency); // returns new instance
    }
    // no setCents() — nothing to race on
}
```

**python**

```python
class Money:
    __slots__ = ("_cents", "_currency")

    def __init__(self, cents, currency):
        # Python has no real "final" fields; the convention (leading underscore,
        # no setters) is what communicates immutability instead
        self._cents = cents
        self._currency = currency

    @property
    def cents(self):
        return self._cents

    @property
    def currency(self):
        return self._currency

    def add(self, other):
        return Money(self._cents + other._cents, self._currency)  # returns new instance


# no setter for cents, nothing to race on

if __name__ == "__main__":
    a = Money(500, "USD")
    b = Money(250, "USD")
    total = a.add(b)
    print(f"{total.cents} {total.currency}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Money a = new Money(500, "USD");
        Money b = new Money(250, "USD");
        Money total = a.add(b);
        System.out.println(total.getCents() + " " + total.getCurrency());
    }
}

final class Money {
    private final long cents;
    private final String currency;

    Money(long cents, String currency) {
        this.cents = cents; this.currency = currency;
    }
    Money add(Money other) {
        return new Money(this.cents + other.cents, currency); // returns new instance
    }
    // no setCents(), nothing to race on

    long getCents() { return cents; }
    String getCurrency() { return currency; }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

// Immutable, const fields, no setters, safe to share across any number of threads
class Money {
    const long cents;
    const string currency;
public:
    Money(long cents, string currency) : cents(cents), currency(currency) {}

    Money add(const Money& other) const {
        return Money(cents + other.cents, currency); // returns new instance
    }
    // no setCents(), nothing to race on

    long getCents() const { return cents; }
    string getCurrency() const { return currency; }
};

int main() {
    Money a(500, "USD");
    Money b(250, "USD");
    Money total = a.add(b);
    cout << total.getCents() << " " << total.getCurrency() << endl;
    return 0;
}

```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Money a = new Money(500, "USD");
        Money b = new Money(250, "USD");
        Money total = a.Add(b);
        Console.WriteLine(total.Cents + " " + total.Currency);
    }
}

sealed class Money
{
    private readonly long cents;
    private readonly string currency;

    public Money(long cents, string currency)
    {
        this.cents = cents; this.currency = currency;
    }

    public Money Add(Money other)
    {
        return new Money(this.cents + other.cents, currency);
    }

    public long Cents { get { return cents; } }
    public string Currency { get { return currency; } }
}

```

**go**

```go
package main

import "fmt"

type Money struct {
	cents    int64
	currency string
}

func NewMoney(cents int64, currency string) Money {
	return Money{cents: cents, currency: currency}
}

func (m Money) Add(other Money) Money {
	return NewMoney(m.cents+other.cents, m.currency)
}

func (m Money) GetCents() int64 { return m.cents }

func (m Money) GetCurrency() string { return m.currency }

func main() {
	a := NewMoney(500, "USD")
	b := NewMoney(250, "USD")
	total := a.Add(b)
	fmt.Printf("%d %s\n", total.GetCents(), total.GetCurrency())
}

```

This diagram shows one of the simplest ways to achieve thread safety: **immutability**.

Immutable data means that once an object is created, its state can never be changed. Since no thread can modify the data, multiple threads can safely read it at the same time without using locks or synchronization.

In the diagram, Thread A, Thread B, and Thread C are all reading the same immutable object. Because the data never changes, there is no risk of one thread seeing a partially updated value or overwriting another thread's work. Every thread sees exactly the same state.

**As a result,** all threads can access the data concurrently without race conditions, deadlocks, or synchronization overhead. This makes immutable objects naturally thread-safe and often the easiest way to share data between threads safely.

---

## 9. Common mistakes

**Mistake 1: checking then acting without holding the lock across both steps**Checking`if (map.containsKey(key))`and then calling`map.get(key)`as two separate locked operations leaves a window where another thread can remove the key between the check and the get. The check-then-act sequence must happen under a single lock acquisition, not two.

**Mistake 2: synchronizing the wrong object **Locking on a new object created inside the method, or on a boxed value that gets replaced, provides zero protection every thread locks a different object and none of them actually exclude each other. The lock must be a single shared instance that every thread agrees to coordinate on.

**Mistake 3: assuming a "thread-safe" collection makes the whole operation safe **A thread-safe map guarantees each individual`put`or`get`is atomic, but composing two calls read a value, compute something, write it back is still a race unless that compound operation is wrapped in its own lock or uses an atomic compare-and-swap method.

**Mistake 4: holding a lock during a network call or I/O **Locking a shared resource, then making an HTTP call before releasing it, turns a fast in-memory operation into a slow one that blocks every other thread for however long the network takes under load this can serialize an entire service down to one request at a time.

**Mistake 5: inconsistent lock ordering across the codebase **One code path locks A then B; another locks B then A. Both are individually correct, but together they create exactly the circular-wait deadlock shown above, and it may only manifest under specific timing that production traffic eventually hits.

---

## 10. Quick reference

- Race condition **Two threads interleave a non-atomic read-modify-write, silently losing an update. No exception, no crash just a wrong number.
- Mutex / lock **Serializes access to a critical section. Correct but adds contention every thread waits its turn.
- Atomic **Hardware-guaranteed single-operation safety. Lighter than a lock, but only covers one operation at a time.
- Readers-writer lock **Many concurrent readers, one exclusive writer. Right for read-heavy shared state like caches.
- Deadlock **Circular wait on locks held in opposite order. Fix: consistent global lock ordering.
- Immutability **No mutation, no race possible. The simplest and most robust thread-safety strategy when it fits the design.
