# Read-Write Locks

*Master Low Level Design › Concurrency & Thread Safety (LLD Level)*

Source: https://algorithmxlr8.io/lld/read-write-locks

A grocery delivery app in Sangli keeps an in memory cache of product prices. Every search and every cart view reads prices from it. A small background job updates prices from the warehouse system every few minutes.

The developers protected the cache with an ordinary mutex. Only one thread could touch it at a time. At the evening peak about 50 threads wanted to read prices at the same moment. They all lined up behind one another even though reading never changes anything. Cart pages slowed to over a second. CPU stayed low because most threads were simply waiting for the lock.

The team switched to a **read-write lock**. Now any number of readers can hold the lock together. Only the price updater needs exclusive access and it waits until current readers finish. Lookups per second rose more than six times and cart pages dropped back under 100 ms.

![The lock on the price cache has a read mode where many readers such as reader 1 and reader 2 up to reader 50 enter together and a write mode where one writer the price updater enters alone](../images/read-write-locks/modes.png)

*Readers share the lock and writers get it alone*

This topic explains **read-write locks**. You will learn the two modes and the rules that connect them. You will also see code in Java and C++ and Python and learn when this lock helps and when it hurts. Finally you will learn about writer starvation and fairness and upgrades and the alternatives such as copy on write.

---

## 1. Why an Ordinary Lock Wastes Time

A mutex allows exactly one thread inside at a time. That is correct for writes. It is wasteful for reads.

| Operation Pair | Safe Together? | Mutex Allows? |
|---|---|---|
| Read and read | Yes | No |
| Read and write | No | No |
| Write and write | No | No |

Two readers never change data so they cannot corrupt each other. Readers do need protection from writers though. Without any lock a reader could see a map in the middle of a resize or a price half updated.

An RW lock allows that first row while still blocking the other two. The **Locks vs Semaphores** topic explains ordinary locks.

> 💡 **Think of a Notice Board in a College Corridor**
> 
> Many students can stand in front of the notice board and read the exam timetable at the same time. Reading does not change the paper.
> 
> When the office clerk comes to pin a new timetable he asks everyone to step back. While he is changing the paper nobody reads a half pinned sheet. Once he finishes students crowd in again.
> 
> **Students reading together is read mode. The clerk alone at the board is write mode.**

---

## 2. The Two Modes

This kind of lock can be held in two ways.

| Mode | Also Called | Who Can Hold It | Blocks |
|---|---|---|---|
| Read | Shared lock | Many threads at once | Writers |
| Write | Exclusive lock | One thread alone | Readers and other writers |

- **Readers enter** when no writer holds the lock.
- **A writer enters** only when nobody holds the lock in any mode.
- **While a writer is inside** every reader and writer waits.

![Reader A acquires read and is granted with 1 reader inside then the writer asks for write and waits until readers leave and when reader A releases the writer is granted and is alone and after the writer releases new readers may enter again](../images/read-write-locks/timeline.png)

*A writer waits for current readers and then works alone*

---

## 3. Code

Here is the price cache rewritten with shared and exclusive locking. Java and C++ have one built in. Python has none in the standard library so the example builds a small writer preferring one with a condition variable.

**java**

```java
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.locks.ReentrantReadWriteLock;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        PriceCache cache = new PriceCache();
        cache.put("rice", 60);
        cache.put("milk", 28);

        int[] totals = new int[4];
        Thread[] readers = new Thread[4];
        for (int i = 0; i < readers.length; i++) {
            final int id = i;
            readers[i] = new Thread(() -> {
                int sum = 0;
                for (int j = 0; j < 1000; j++) {
                    sum += cache.get("rice");
                }
                totals[id] = sum;
            });
            readers[i].start();
        }
        for (Thread reader : readers) {
            reader.join();
        }
        for (int i = 0; i < totals.length; i++) {
            System.out.println("Reader " + i + " total for rice: " + totals[i]);
        }

        Thread updater = new Thread(() -> cache.put("rice", 65));
        updater.start();
        updater.join();

        System.out.println("rice = " + cache.get("rice"));
        System.out.println("milk = " + cache.get("milk"));
        System.out.println("sugar found: " + (cache.get("sugar") != null));
    }
}

class PriceCache {
    private final Map<String, Integer> prices = new HashMap<>();
    private final ReentrantReadWriteLock rw = new ReentrantReadWriteLock();

    Integer get(String sku) {
        rw.readLock().lock();
        try {
            return prices.get(sku);
        } finally {
            rw.readLock().unlock();
        }
    }

    void put(String sku, int price) {
        rw.writeLock().lock();
        try {
            prices.put(sku, price);
        } finally {
            rw.writeLock().unlock();
        }
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <mutex>
#include <optional>
#include <shared_mutex>
#include <string>
#include <thread>
#include <unordered_map>
#include <vector>

class PriceCache {
public:
    std::optional<int> get(const std::string& sku) const {
        std::shared_lock<std::shared_mutex> lock(mutex_);
        auto it = prices_.find(sku);
        if (it == prices_.end()) return std::nullopt;
        return it->second;
    }

    void put(const std::string& sku, int price) {
        std::unique_lock<std::shared_mutex> lock(mutex_);
        prices_[sku] = price;
    }

private:
    mutable std::shared_mutex mutex_;
    std::unordered_map<std::string, int> prices_;
};

int main() {
    PriceCache cache;
    cache.put("rice", 60);
    cache.put("milk", 28);

    std::vector<int> totals(4, 0);
    std::vector<std::thread> readers;
    for (int i = 0; i < 4; i++) {
        readers.emplace_back([&cache, &totals, i]() {
            int sum = 0;
            for (int j = 0; j < 1000; j++) {
                sum += *cache.get("rice");
            }
            totals[i] = sum;
        });
    }
    for (auto& reader : readers) {
        reader.join();
    }
    for (int i = 0; i < 4; i++) {
        std::cout << "Reader " << i << " total for rice: " << totals[i] << "\n";
    }

    std::thread updater([&cache]() { cache.put("rice", 65); });
    updater.join();

    std::cout << "rice = " << *cache.get("rice") << "\n";
    std::cout << "milk = " << *cache.get("milk") << "\n";
    std::cout << "sugar found: " << (cache.get("sugar").has_value() ? "true" : "false") << "\n";
    return 0;
}

```

**python**

```python
import threading


class ReadWriteLock:
    def __init__(self):
        self._cond = threading.Condition()
        self._readers = 0
        self._writer = False
        self._waiting_writers = 0

    def acquire_read(self):
        with self._cond:
            while self._writer or self._waiting_writers > 0:
                self._cond.wait()
            self._readers += 1

    def release_read(self):
        with self._cond:
            self._readers -= 1
            if self._readers == 0:
                self._cond.notify_all()

    def acquire_write(self):
        with self._cond:
            self._waiting_writers += 1
            while self._writer or self._readers > 0:
                self._cond.wait()
            self._waiting_writers -= 1
            self._writer = True

    def release_write(self):
        with self._cond:
            self._writer = False
            self._cond.notify_all()


class PriceCache:
    def __init__(self):
        self._prices = {}
        self._lock = ReadWriteLock()

    def get(self, sku):
        self._lock.acquire_read()
        try:
            return self._prices.get(sku)
        finally:
            self._lock.release_read()

    def put(self, sku, price):
        self._lock.acquire_write()
        try:
            self._prices[sku] = price
        finally:
            self._lock.release_write()


def main():
    cache = PriceCache()
    cache.put("rice", 60)
    cache.put("milk", 28)

    totals = [0] * 4

    def read_many(reader_id):
        total = 0
        for _ in range(1000):
            total += cache.get("rice")
        totals[reader_id] = total

    readers = [threading.Thread(target=read_many, args=(i,)) for i in range(4)]
    for reader in readers:
        reader.start()
    for reader in readers:
        reader.join()
    for i, total in enumerate(totals):
        print(f"Reader {i} total for rice: {total}")

    updater = threading.Thread(target=cache.put, args=("rice", 65))
    updater.start()
    updater.join()

    print(f"rice = {cache.get('rice')}")
    print(f"milk = {cache.get('milk')}")
    print(f"sugar found: {'true' if cache.get('sugar') is not None else 'false'}")


if __name__ == "__main__":
    main()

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
        PriceCache cache = new PriceCache();
        cache.Put("rice", 60);
        cache.Put("milk", 28);

        int[] totals = new int[4];
        Thread[] readers = new Thread[4];
        for (int i = 0; i < readers.Length; i++)
        {
            int id = i;
            readers[i] = new Thread(() =>
            {
                int sum = 0;
                for (int j = 0; j < 1000; j++)
                {
                    sum += cache.Get("rice").Value;
                }
                totals[id] = sum;
            });
            readers[i].Start();
        }
        foreach (Thread reader in readers)
        {
            reader.Join();
        }
        for (int i = 0; i < totals.Length; i++)
        {
            Console.WriteLine("Reader " + i + " total for rice: " + totals[i]);
        }

        Thread updater = new Thread(() => cache.Put("rice", 65));
        updater.Start();
        updater.Join();

        Console.WriteLine("rice = " + cache.Get("rice").Value);
        Console.WriteLine("milk = " + cache.Get("milk").Value);
        Console.WriteLine("sugar found: " + (cache.Get("sugar").HasValue ? "true" : "false"));
    }
}

class PriceCache
{
    private readonly Dictionary<string, int> prices = new Dictionary<string, int>();
    private readonly ReaderWriterLockSlim rw = new ReaderWriterLockSlim();

    public int? Get(string sku)
    {
        rw.EnterReadLock();
        try
        {
            int price;
            if (prices.TryGetValue(sku, out price))
            {
                return price;
            }
            return null;
        }
        finally
        {
            rw.ExitReadLock();
        }
    }

    public void Put(string sku, int price)
    {
        rw.EnterWriteLock();
        try
        {
            prices[sku] = price;
        }
        finally
        {
            rw.ExitWriteLock();
        }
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

type PriceCache struct {
	mu     sync.RWMutex
	prices map[string]int
}

func NewPriceCache() *PriceCache {
	return &PriceCache{prices: make(map[string]int)}
}

func (c *PriceCache) Get(sku string) (int, bool) {
	c.mu.RLock()
	defer c.mu.RUnlock()
	price, ok := c.prices[sku]
	return price, ok
}

func (c *PriceCache) Put(sku string, price int) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.prices[sku] = price
}

func main() {
	cache := NewPriceCache()
	cache.Put("rice", 60)
	cache.Put("milk", 28)

	totals := make([]int, 4)
	var wg sync.WaitGroup
	for i := 0; i < 4; i++ {
		wg.Add(1)
		go func(id int) {
			defer wg.Done()
			sum := 0
			for j := 0; j < 1000; j++ {
				price, _ := cache.Get("rice")
				sum += price
			}
			totals[id] = sum
		}(i)
	}
	wg.Wait()
	for i, total := range totals {
		fmt.Printf("Reader %d total for rice: %d\n", i, total)
	}

	done := make(chan struct{})
	go func() {
		cache.Put("rice", 65)
		close(done)
	}()
	<-done

	rice, _ := cache.Get("rice")
	milk, _ := cache.Get("milk")
	_, found := cache.Get("sugar")
	fmt.Printf("rice = %d\n", rice)
	fmt.Printf("milk = %d\n", milk)
	fmt.Printf("sugar found: %t\n", found)
}

```

### 3.1 Reading the Code

- **Java:** ReentrantReadWriteLock gives separate readLock and writeLock objects. Each release sits in a finally block so an exception cannot leave the lock held.
- **C++:** std::shared_mutex with shared_lock for reads and unique_lock for writes. The mutex is mutable so the const get method can lock it.
- **Python:** readers wait while a writer is active or waiting. That gives writers priority and stops them from starving.

### 3.2 Keeping Locks Short

Hold the write lock only for the actual change. The price updater should fetch new prices from the warehouse and prepare them first without any lock. Then it takes the write lock and applies the prepared values quickly. Readers wait only for that short final step instead of the whole network call.

In CPython the GIL already serialises bytecode so the benefit is smaller for pure Python work. The pattern still matters when reads include slow I/O or when code runs in a free threaded build.

---

## 4. When It Helps

Shared locking is not always faster. It has more bookkeeping than a plain mutex.

![A chart shows that with 95 percent reads a mutex gives about 120 thousand lookups a second and the RW lock about 780 thousand while with 50 percent reads a mutex gives about 110 thousand and the RW lock about 140 thousand](../images/read-write-locks/throughput.png)

*Read-write locks shine when reads dominate*

| Situation | Read-Write Lock Helps? |
|---|---|
| Reads far outnumber writes | Yes |
| Reads take a noticeable time | Yes |
| Reads and writes are roughly equal | Little or no gain |
| Critical section is a few nanoseconds | Often slower due to overhead |
| Mostly writes | No |

The numbers in the chart are illustrative but the shape is typical. Always measure with a realistic mix of reads and writes before switching.

---

## 5. Writer Starvation and Fairness

If readers keep arriving a writer may wait forever because the lock is never completely free.

| Policy | Behaviour | Risk |
|---|---|---|
| Reader preferring | New readers enter even if a writer waits | Writers can starve |
| Writer preferring | New readers wait once a writer is waiting | Readers wait longer during writes |
| Fair | Threads enter roughly in arrival order | Lower peak throughput |

Java's ReentrantReadWriteLock can be created in fair mode. The Python example above is writer preferring because readers check for waiting writers. Pick a policy that matches how important fresh writes are. For a price cache prices must update promptly so writers should not starve.

---

## 6. Reentrancy and Upgrades

Some subtle rules surprise people.

- **Reentrant reads:** Java lets a thread take the read lock again while holding it.
- **Downgrading:** a writer can take the read lock and then release the write lock to keep reading safely.
- **Upgrading is not allowed:** a reader cannot simply turn its read lock into a write lock. Two readers trying to upgrade would wait for each other forever.
- **Fix:** release the read lock then take the write lock and check the data again because it may have changed.

### 6.1 How a Deadlock Happens on Upgrade

1. Thread A holds a read lock and asks for the write lock.
2. Thread B also holds a read lock and asks for the write lock.
3. The write lock needs all readers gone so A waits for B to release.
4. B is waiting for A in the same way so neither ever releases.

That is why you must never try an in place upgrade. Java ReentrantReadWriteLock simply blocks forever on such an attempt. The LLD topic on deadlock and livelock and starvation covers this family of problems.

Java StampedLock adds an optimistic read mode. A reader reads without locking and then validates a stamp. If a write happened in between it retries with a real read lock. This is very fast when writes are rare.

---

## 7. Alternatives

Sometimes a different approach is simpler.

| Approach | Idea | Good For |
|---|---|---|
| Copy on write | Writers build a new copy and swap a reference atomically | Rare writes and many reads |
| Immutable snapshots | Readers hold a snapshot that never changes | Configuration and price lists |
| Concurrent maps | Fine grained internal locking such as ConcurrentHashMap | Many keys updated independently |
| Sharding the data | Separate locks per shard of keys | Hot caches with many writers |

Concurrent maps deserve a closer look. Java ConcurrentHashMap lets reads proceed without locking at all and locks only small parts of the map for writes. For a simple key to value cache it often beats an RW lock around a plain HashMap. Choose the RW lock when several fields must be read or changed together as one consistent unit.

For the Sangli price cache a copy on write map would also work. The updater builds a new map every few minutes and swaps it in. Readers never lock at all. The **Atomic Operations and CAS** topic explains the atomic swap.

### 7.1 The Same Idea in Databases

Databases use shared and exclusive locks on rows and tables. A SELECT with FOR SHARE takes a shared lock so many readers can hold it. An UPDATE takes an exclusive lock so it waits for readers and blocks them. Many databases also use multiversion concurrency control so plain reads see a snapshot and need no lock at all. That is the database version of copy on write.

| Database Feature | Lock Mode |
|---|---|
| SELECT FOR SHARE | Shared like a read lock |
| SELECT FOR UPDATE | Exclusive like a write lock |
| UPDATE and DELETE | Exclusive on the changed rows |
| Plain SELECT under MVCC | No lock and reads a snapshot |

---

## 8. A Worked Example

Here is the Sangli price cache after the change.

> 💡 **Dry Run**
> 
> - **Cache:** about 40,000 product prices in memory.
> - **Load:** about 50 reader threads at peak and one updater every 3 minutes.
> - **Read share:** over 99 percent of operations are reads.
> - **Before:** a single mutex limited throughput to about 1.2 lakh lookups a second and cart pages took over 1 second.
> - **After:** a fair ReentrantReadWriteLock let readers run together at about 7.8 lakh lookups a second.
> - **Writer wait:** the updater waits at most a few milliseconds for readers to finish.
> - **Cart pages:** under 100 ms again at peak.

| Measure | Mutex | Read-Write Lock |
|---|---|---|
| Lookups per second | About 1.2 lakh | About 7.8 lakh |
| Cart page time at peak | Over 1 second | Under 100 ms |
| Readers inside at once | 1 | Up to 50 |
| Price update delay | Small | A few milliseconds |

---

## 9. Real World Examples

Read-write locks appear in many libraries and systems.

| Example | Use |
|---|---|
| Java ReentrantReadWriteLock and StampedLock | Standard read-write locking |
| C++17 shared mutex | Shared and exclusive locking in the standard library |
| Linux kernel rwlock and rw_semaphore | Protecting read mostly kernel data |
| Go sync.RWMutex | RLock for readers and Lock for writers |
| Databases | Shared and exclusive row and table locks |

---

## 10. Common Mistakes

These mistakes cause slowdowns or deadlocks.

- **Using it for write heavy data:** extra overhead with no benefit.
- **Tiny critical sections:** lock bookkeeping costs more than the work.
- **Trying to upgrade a read lock:** two upgraders deadlock.
- **Writing while holding only the read lock:** data races corrupt state.
- **Reader preferring locks with constant reads:** writers starve and data goes stale.
- **Releasing outside a finally block:** one exception locks everyone out.
- **Doing slow I/O while holding the write lock:** all readers wait.

---

## 11. Questions Interviewers Ask

Read-write locks are a classic concurrency question.

- **What is an RW lock?** A lock with a shared read mode and an exclusive write mode.
- **Why is it faster than a mutex?** Many readers can proceed together.
- **When is it not faster?** When writes are common or the critical section is tiny.
- **What is writer starvation?** A writer never gets in because readers keep arriving.
- **How do you prevent it?** Writer preferring or fair policies.
- **Can a read lock be upgraded?** Not safely. Release and reacquire as a writer then recheck.
- **What is StampedLock optimistic read?** Read without locking then validate a stamp.
- **What is an alternative?** Copy on write with an atomic reference swap.

> **Golden Rule**
> 
> Use a read-write lock when reads dominate and take real time. Prefer writer friendly fairness and never try to upgrade a read lock in place.

---

## 12. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Read mode | Shared by many readers |
| Write mode | Exclusive to one writer |
| Benefit | Readers run in parallel |
| Best for | Read mostly data with real read time |
| Not for | Write heavy or tiny critical sections |
| Starvation | Writers can wait forever |
| Fix | Writer preferring or fair mode |
| Upgrade | Not allowed in place |
| Downgrade | Write to read is fine |
| Java | ReentrantReadWriteLock and StampedLock |
| C++ | std::shared_mutex |
| Alternative | Copy on write swap |
