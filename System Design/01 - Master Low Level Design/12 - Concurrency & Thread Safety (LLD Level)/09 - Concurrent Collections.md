# Concurrent Collections

*Master Low Level Design › Concurrency & Thread Safety (LLD Level)*

Source: https://algorithmxlr8.io/lld/concurrent-collections

Most collections you reach for every day, a HashMap, an ArrayList, a plain dictionary, were never designed with threads in mind. They assume one caller at a time, reading and writing in a predictable order.

The moment two threads touch the same collection at the same time, that assumption breaks quietly. Nothing crashes right away. The map just starts lying to you.

This lesson looks at why ordinary collections fall apart under concurrent access, what it costs to fix that with a single big lock, and how purpose built concurrent collections do better by spreading the work instead of serializing all of it.

By the end you should be able to look at an access pattern, mostly reads or mostly writes, and pick a collection that fits it instead of reaching for the same lock every time.

> An ordinary collection is unsafe to share across threads because its internal state, size counters, bucket arrays, next pointers, can be read and written half updated at the same time, corrupting the structure itself, not just the data inside it.

---

## 1. Why a plain collection is not thread safe

A HashMap is not just a container of key value pairs. It is a data structure with internal invariants: a bucket array, a size count, chains or trees inside each bucket, and pointers that link entries together.

Every method call on that map assumes it starts from a consistent state and leaves a consistent state behind. When only one thread ever calls those methods, that assumption always holds.

Add a second thread and the assumption stops holding. Two threads can both decide a bucket needs to grow, both start resizing, and stomp on each other halfway through.

![Two threads both reading count as 5 and both writing 6, so one increment is silently lost](../images/concurrent-collections/1783512251298-643765528.png)

#### What actually goes wrong

- Lost updates: two threads read the same counter, both add one, and only one increment survives.
- Torn resizes: a HashMap growing its bucket array while another thread reads from it can produce an infinite loop or a silently dropped entry.
- Visibility gaps: a write on one thread may sit in a CPU cache and never become visible to a thread running on another core.
- Iterator corruption: mutating a list while another thread iterates it can throw or, worse, just skip elements silently.

> **This is not about "usually fine"**
> 
> Under low contention a broken plain collection might work for months. The bugs surface under load, in production, at the worst possible time, because that is exactly when two threads are most likely to overlap.

The fix people reach for first is a lock. Wrap every operation on the shared collection in the same lock, and only one thread can be inside at a time.

#### A broken shared HashMap

Here is the failure in code. Multiple threads increment counters in a plain map with no synchronization at all.

**java**

```java
import java.util.HashMap;
import java.util.Map;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        BrokenCounter.main(args);
    }
}

class BrokenCounter {
    static Map<String, Integer> counts = new HashMap<>();

    static void increment(String key) {
        Integer current = counts.get(key);
        int next = (current == null) ? 1 : current + 1;
        counts.put(key, next);
    }

    public static void main(String[] args) throws InterruptedException {
        Runnable task = () -> {
            for (int i = 0; i < 100000; i++) {
                increment("clicks");
            }
        };
        Thread t1 = new Thread(task);
        Thread t2 = new Thread(task);
        t1.start(); t2.start();
        t1.join(); t2.join();
        // Expected 200000, actual is usually lower, or the map
        // throws an exception during an internal resize.
        int actual = counts.get("clicks");
        System.out.println("Expected 200000");
        System.out.println(actual <= 200000 ? "Got 200000 or fewer" : "Got more than 200000");
    }
}

```

**python**

```python
import threading

counts = {}

def increment(key):
    current = counts.get(key, 0)
    counts[key] = current + 1

def worker():
    for _ in range(100000):
        increment("clicks")

def main():
    t1 = threading.Thread(target=worker)
    t2 = threading.Thread(target=worker)
    t1.start(); t2.start()
    t1.join(); t2.join()
    # CPython's GIL protects individual bytecode ops but not this
    # read-modify-write sequence, so the final count is often short.
    actual = counts.get("clicks")
    print("Expected 200000")
    print("Got 200000 or fewer" if actual <= 200000 else "Got more than 200000")

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <thread>
#include <unordered_map>
using namespace std;

unordered_map<string, int> counts;

void increment(const string& key) {
    auto it = counts.find(key);
    int next = (it == counts.end()) ? 1 : it->second + 1;
    counts[key] = next;
}

void worker() {
    for (int i = 0; i < 100000; i++) {
        increment("clicks");
    }
}

int main() {
    thread t1(worker);
    thread t2(worker);
    t1.join();
    t2.join();
    // Expected 200000, actual is usually lower, or the program
    // crashes outright: std::unordered_map has no protection at
    // all against two threads rehashing or writing at once.
    int actual = counts["clicks"];
    cout << "Expected 200000" << endl;
    cout << (actual <= 200000 ? "Got 200000 or fewer" : "Got more than 200000") << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Threading;

public class BrokenCounter
{
    static Dictionary<string, int> counts = new Dictionary<string, int>();

    static void Increment(string key)
    {
        int current;
        int next = counts.TryGetValue(key, out current) ? current + 1 : 1;
        counts[key] = next;
    }

    public static void Main(string[] args)
    {
        ThreadStart task = () =>
        {
            for (int i = 0; i < 100000; i++)
            {
                Increment("clicks");
            }
        };
        Thread t1 = new Thread(task);
        Thread t2 = new Thread(task);
        t1.Start(); t2.Start();
        t1.Join(); t2.Join();
        int actual = counts["clicks"];
        Console.WriteLine("Expected 200000");
        Console.WriteLine(actual <= 200000 ? "Got 200000 or fewer" : "Got more than 200000");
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

var counts = map[string]*int{}

func increment(key string) {
	current := counts[key]
	if current == nil {
		next := 1
		counts[key] = &next
		return
	}
	*current = *current + 1
}

func main() {
	var wg sync.WaitGroup
	task := func() {
		defer wg.Done()
		for i := 0; i < 100000; i++ {
			increment("clicks")
		}
	}
	wg.Add(2)
	go task()
	go task()
	wg.Wait()
	actual := *counts["clicks"]
	fmt.Println("Expected 200000")
	if actual <= 200000 {
		fmt.Println("Got 200000 or fewer")
	} else {
		fmt.Println("Got more than 200000")
	}
}

```

Run this a few times and the printed count drifts. Two threads read the same value, both compute the same next value, and one increment vanishes.

---

## 2. Wrapping everything in one big lock

The obvious fix is to put a single lock around the shared collection and require every thread to hold that lock before touching it.

This is called coarse grained locking, one lock guards the whole structure, regardless of which part of it a given operation actually touches.

#### Why it works

With one lock, only one thread can be inside the collection at any moment. All the interleavings that produced torn resizes and lost updates simply cannot happen anymore, because there is no second thread present to interleave with.

#### Why it is expensive

- Every read now competes with every write for the same lock, even reads to completely different keys.
- Threads spend time waiting instead of working, and that wait time grows with thread count.
- A single slow operation, one big resize, holds the lock and stalls every other thread that wanted the map.
- Throughput stops scaling once you add more cores, because the lock is now the bottleneck, not the CPU.

#### Fixing the counter with one coarse lock

This version is correct. It is also strictly serial: no two threads ever run inside the map at the same time.

**java**

```java
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.locks.ReentrantLock;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        CoarseLockCounter.main(args);
    }
}

class CoarseLockCounter {
    static Map<String, Integer> counts = new HashMap<>();
    static ReentrantLock lock = new ReentrantLock();

    static void increment(String key) {
        lock.lock();
        try {
            Integer current = counts.get(key);
            int next = (current == null) ? 1 : current + 1;
            counts.put(key, next);
        } finally {
            lock.unlock();
        }
    }

    public static void main(String[] args) throws InterruptedException {
        Runnable task = () -> {
            for (int i = 0; i < 100000; i++) increment("clicks");
        };
        Thread t1 = new Thread(task);
        Thread t2 = new Thread(task);
        t1.start(); t2.start();
        t1.join(); t2.join();
        System.out.println(counts.get("clicks")); // always 200000
    }
}

```

**python**

```python
import threading

counts = {}
lock = threading.Lock()

def increment(key):
    with lock:
        current = counts.get(key, 0)
        counts[key] = current + 1

def worker():
    for _ in range(100000):
        increment("clicks")

def main():
    t1 = threading.Thread(target=worker)
    t2 = threading.Thread(target=worker)
    t1.start(); t2.start()
    t1.join(); t2.join()
    print(counts.get("clicks"))  # always 200000, but slower under load

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <thread>
#include <unordered_map>
#include <mutex>
using namespace std;

unordered_map<string, int> counts;
mutex mtx;

void increment(const string& key) {
    lock_guard<mutex> lock(mtx);
    auto it = counts.find(key);
    int next = (it == counts.end()) ? 1 : it->second + 1;
    counts[key] = next;
}

void worker() {
    for (int i = 0; i < 100000; i++) increment("clicks");
}

int main() {
    thread t1(worker);
    thread t2(worker);
    t1.join();
    t2.join();
    cout << counts["clicks"] << endl; // always 200000
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Threading;

public class CoarseLockCounter
{
    static Dictionary<string, int> counts = new Dictionary<string, int>();
    static readonly object sync = new object();

    static void Increment(string key)
    {
        lock (sync)
        {
            int current;
            int next = counts.TryGetValue(key, out current) ? current + 1 : 1;
            counts[key] = next;
        }
    }

    public static void Main(string[] args)
    {
        ThreadStart task = () =>
        {
            for (int i = 0; i < 100000; i++) Increment("clicks");
        };
        Thread t1 = new Thread(task);
        Thread t2 = new Thread(task);
        t1.Start(); t2.Start();
        t1.Join(); t2.Join();
        Console.WriteLine(counts["clicks"]);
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

var counts = map[string]int{}
var lock sync.Mutex

func increment(key string) {
	lock.Lock()
	defer lock.Unlock()
	current, ok := counts[key]
	next := 1
	if ok {
		next = current + 1
	}
	counts[key] = next
}

func main() {
	var wg sync.WaitGroup
	task := func() {
		defer wg.Done()
		for i := 0; i < 100000; i++ {
			increment("clicks")
		}
	}
	wg.Add(2)
	go task()
	go task()
	wg.Wait()
	fmt.Println(counts["clicks"])
}

```

Correctness is fixed, but so is the concurrency. Two threads incrementing different, unrelated keys still take turns waiting on the same single lock.

> **Coarse locking is a valid starting point**
> 
> It is simple, it is obviously correct, and it is a fine choice when contention is low. The problem only shows up once many threads genuinely need to work at the same time.

---

## 3. ConcurrentHashMap and how it does better

Java's ConcurrentHashMap solves the same correctness problem without forcing every operation through one lock.

#### The core idea, lock striping and per bucket coordination

Instead of one lock for the whole map, the internal state is split so that unrelated operations can proceed independently. Modern versions synchronize at the level of an individual bucket, using compare and swap for the common cases and a small per bin lock only when a bucket actually has to change shape.

Two threads updating different keys usually land in different buckets and never contend with each other at all. They only block if they happen to target the same bucket at the same instant.

#### Reads do not block at all

Get operations on a ConcurrentHashMap generally do not take a lock. They rely on volatile reads and careful publication of updated nodes, so a reader sees either the old value or the new one, never a torn one, without ever waiting.

#### Atomic compound operations

ConcurrentHashMap also exposes methods like putIfAbsent, computeIfAbsent, and merge, which perform a whole read-modify-write sequence atomically, inside the map itself, so callers never need their own external lock for these common patterns.

#### Fixing the counter properly with ConcurrentHashMap

This version scales because unrelated keys stop contending with each other.

**java**

```java
import java.util.concurrent.ConcurrentHashMap;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        ConcurrentMapCounter.main(args);
    }
}

class ConcurrentMapCounter {
    static ConcurrentHashMap<String, Integer> counts = new ConcurrentHashMap<>();

    static void increment(String key) {
        // merge is atomic: no external lock needed, and unrelated
        // keys never block each other.
        counts.merge(key, 1, Integer::sum);
    }

    public static void main(String[] args) throws InterruptedException {
        Runnable task = () -> {
            for (int i = 0; i < 100000; i++) increment("clicks");
        };
        Thread t1 = new Thread(task);
        Thread t2 = new Thread(task);
        t1.start(); t2.start();
        t1.join(); t2.join();
        System.out.println(counts.get("clicks")); // always 200000
    }
}

```

**python**

```python
import threading

STRIPES = 16
stripe_locks = [threading.Lock() for _ in range(STRIPES)]
shards = [{} for _ in range(STRIPES)]

def stripe_for(key):
    return hash(key) % STRIPES

def increment(key):
    s = stripe_for(key)
    with stripe_locks[s]:
        shards[s][key] = shards[s].get(key, 0) + 1

def get_count(key):
    s = stripe_for(key)
    with stripe_locks[s]:
        return shards[s].get(key, 0)

def worker():
    for _ in range(100000):
        increment("clicks")

def main():
    t1 = threading.Thread(target=worker)
    t2 = threading.Thread(target=worker)
    t1.start(); t2.start()
    t1.join(); t2.join()
    print(get_count("clicks"))

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <array>
#include <iostream>
#include <mutex>
#include <string>
#include <thread>
#include <unordered_map>
using namespace std;

// C++ has no built in ConcurrentHashMap. The idiomatic fallback is
// to stripe the map across several independent locks, the same
// lock striping idea ConcurrentHashMap uses internally per bucket.
constexpr int STRIPES = 16;
array<mutex, STRIPES> stripeLocks;
array<unordered_map<string, int>, STRIPES> shards;

int stripeFor(const string& key) {
    return static_cast<int>(hash<string>{}(key) % STRIPES);
}

void increment(const string& key) {
    int s = stripeFor(key);
    lock_guard<mutex> lock(stripeLocks[s]);
    shards[s][key]++; // unrelated keys in other stripes never wait
}

int getCount(const string& key) {
    int s = stripeFor(key);
    lock_guard<mutex> lock(stripeLocks[s]);
    auto it = shards[s].find(key);
    return it == shards[s].end() ? 0 : it->second;
}

void worker() {
    for (int i = 0; i < 100000; i++) increment("clicks");
}

int main() {
    thread t1(worker);
    thread t2(worker);
    t1.join();
    t2.join();
    cout << getCount("clicks") << endl; // always 200000
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Concurrent;
using System.Threading;

public class ConcurrentMapCounter
{
    static ConcurrentDictionary<string, int> counts = new ConcurrentDictionary<string, int>();

    static void Increment(string key)
    {
        counts.AddOrUpdate(key, 1, (k, current) => current + 1);
    }

    public static void Main(string[] args)
    {
        ThreadStart task = () =>
        {
            for (int i = 0; i < 100000; i++) Increment("clicks");
        };
        Thread t1 = new Thread(task);
        Thread t2 = new Thread(task);
        t1.Start(); t2.Start();
        t1.Join(); t2.Join();
        Console.WriteLine(counts["clicks"]);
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

var counts sync.Map

func increment(key string) {
	value, _ := counts.LoadOrStore(key, new(int64))
	atomic.AddInt64(value.(*int64), 1)
}

func main() {
	var wg sync.WaitGroup
	task := func() {
		defer wg.Done()
		for i := 0; i < 100000; i++ {
			increment("clicks")
		}
	}
	wg.Add(2)
	go task()
	go task()
	wg.Wait()
	value, _ := counts.Load("clicks")
	fmt.Println(atomic.LoadInt64(value.(*int64)))
}

```

Correctness is preserved, and threads working on different keys no longer wait for each other.

![One coarse lock forcing every thread through a single gate around a plain HashMap](../images/concurrent-collections/1783494848703-126157013.png)

The diagram above shows the coarse lock world: every thread funnels through one gate before it can touch the map, no matter which key it wants.

![A concurrent map letting threads work through separate segments in parallel](../images/concurrent-collections/1783494850476-301209401.png)

Compare that to a concurrent map, where each thread can proceed through its own segment of the structure, and only threads that collide on the same segment ever wait on each other.

---

## 4. CopyOnWriteArrayList and when it fits

Lists have a different shape of problem. Iterating a list while another thread mutates it is one of the most common sources of concurrent bugs.

CopyOnWriteArrayList takes a different approach entirely. Every mutation, add, remove, set, makes a full copy of the underlying array, changes the copy, and then swaps the internal reference to point at the new array.

![CopyOnWriteArrayList writer copying the array, appending the new element and swapping the reference while a reader keeps iterating the old snapshot](../images/concurrent-collections/1783512253699-235489094.png)

#### Why iteration becomes trivial

Because the array reference is only ever swapped, never mutated in place, an iterator created before a write keeps looking at the old array for as long as it runs. It never sees a partial update and it never throws a concurrent modification exception.

#### The cost of that guarantee

- Every write copies the entire backing array, so writes are O(n) instead of O(1).
- Memory churns under frequent writes, since each mutation allocates a whole new array.
- It only pays off when reads vastly outnumber writes, think configuration lists or listener registries that change rarely but get iterated constantly.

> 🧪 **A listener registry**
> 
> A pub-sub system keeps a list of event listeners. New listeners are added rarely, maybe a few times at startup. But every incoming event iterates the whole list to notify each listener. CopyOnWriteArrayList is a strong fit here: cheap frequent reads, rare and acceptable expensive writes, and no risk of a listener being added mid-iteration crashing the notify loop.

#### CopyOnWriteArrayList in practice

**java**

```java
import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        ListenerRegistry registry = new ListenerRegistry();
        registry.subscribe(() -> System.out.println("Logger got the event"));
        registry.subscribe(() -> System.out.println("Metrics got the event"));
        System.out.println("Event 1");
        registry.publish();
        Thread late = new Thread(() -> registry.subscribe(() -> System.out.println("Audit got the event")));
        late.start();
        late.join();
        System.out.println("Event 2");
        registry.publish();
    }
}

class ListenerRegistry {
    private final List<Runnable> listeners = new CopyOnWriteArrayList<>();

    public void subscribe(Runnable listener) {
        listeners.add(listener); // rare, pays the copy cost
    }

    public void publish() {
        // Safe even if subscribe() runs on another thread mid-loop.
        // This iterator sees a stable snapshot of the list.
        for (Runnable listener : listeners) {
            listener.run();
        }
    }
}

```

**python**

```python
# Python does not ship a copy-on-write list in the standard
# library. The closest equivalent pattern is to hold a lock only
# long enough to snapshot the list, then iterate the snapshot
# without holding the lock at all.
import threading

class ListenerRegistry:
    def __init__(self):
        self._lock = threading.Lock()
        self._listeners = []

    def subscribe(self, listener):
        with self._lock:
            self._listeners = self._listeners + [listener]

    def publish(self):
        # Read the reference once; a concurrent subscribe() replaces
        # the whole list rather than mutating this one.
        snapshot = self._listeners
        for listener in snapshot:
            listener()

def main():
    registry = ListenerRegistry()
    registry.subscribe(lambda: print("Logger got the event"))
    registry.subscribe(lambda: print("Metrics got the event"))
    print("Event 1")
    registry.publish()
    late = threading.Thread(target=lambda: registry.subscribe(lambda: print("Audit got the event")))
    late.start()
    late.join()
    print("Event 2")
    registry.publish()

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <functional>
#include <iostream>
#include <memory>
#include <mutex>
#include <thread>
#include <vector>
using namespace std;

// C++ has no CopyOnWriteArrayList. The closest idiom holds a lock
// only long enough to swap in a freshly copied vector, then lets
// readers iterate a snapshot without ever holding the lock.
class ListenerRegistry {
public:
    void subscribe(function<void()> listener) {
        lock_guard<mutex> lock(mtx);
        auto copy = make_shared<vector<function<void()>>>(*listeners);
        copy->push_back(listener); // rare, pays the copy cost
        listeners = copy;
    }

    void publish() {
        // Grab the current snapshot; a concurrent subscribe() swaps
        // in a whole new vector rather than mutating this one.
        shared_ptr<vector<function<void()>>> snapshot;
        {
            lock_guard<mutex> lock(mtx);
            snapshot = listeners;
        }
        for (auto& listener : *snapshot) {
            listener();
        }
    }

private:
    mutex mtx;
    shared_ptr<vector<function<void()>>> listeners = make_shared<vector<function<void()>>>();
};

int main() {
    ListenerRegistry registry;
    registry.subscribe([] { cout << "Logger got the event" << endl; });
    registry.subscribe([] { cout << "Metrics got the event" << endl; });
    cout << "Event 1" << endl;
    registry.publish();
    thread late([&registry] {
        registry.subscribe([] { cout << "Audit got the event" << endl; });
    });
    late.join();
    cout << "Event 2" << endl;
    registry.publish();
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
        ListenerRegistry registry = new ListenerRegistry();
        registry.Subscribe(() => Console.WriteLine("Logger got the event"));
        registry.Subscribe(() => Console.WriteLine("Metrics got the event"));
        Console.WriteLine("Event 1");
        registry.Publish();
        Thread late = new Thread(() => registry.Subscribe(() => Console.WriteLine("Audit got the event")));
        late.Start();
        late.Join();
        Console.WriteLine("Event 2");
        registry.Publish();
    }
}

class ListenerRegistry
{
    private readonly object sync = new object();
    private List<Action> listeners = new List<Action>();

    public void Subscribe(Action listener)
    {
        lock (sync)
        {
            List<Action> copy = new List<Action>(listeners);
            copy.Add(listener);
            listeners = copy;
        }
    }

    public void Publish()
    {
        List<Action> snapshot;
        lock (sync)
        {
            snapshot = listeners;
        }
        foreach (Action listener in snapshot)
        {
            listener();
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

type ListenerRegistry struct {
	mu        sync.Mutex
	listeners []func()
}

func (r *ListenerRegistry) Subscribe(listener func()) {
	r.mu.Lock()
	defer r.mu.Unlock()
	copied := make([]func(), len(r.listeners), len(r.listeners)+1)
	copy(copied, r.listeners)
	r.listeners = append(copied, listener)
}

func (r *ListenerRegistry) Publish() {
	r.mu.Lock()
	snapshot := r.listeners
	r.mu.Unlock()
	for _, listener := range snapshot {
		listener()
	}
}

func main() {
	registry := &ListenerRegistry{}
	registry.Subscribe(func() { fmt.Println("Logger got the event") })
	registry.Subscribe(func() { fmt.Println("Metrics got the event") })
	fmt.Println("Event 1")
	registry.Publish()
	var wg sync.WaitGroup
	wg.Add(1)
	go func() {
		defer wg.Done()
		registry.Subscribe(func() { fmt.Println("Audit got the event") })
	}()
	wg.Wait()
	fmt.Println("Event 2")
	registry.Publish()
}

```

---

## 5. Choosing a structure for read heavy versus write heavy access

The right concurrent collection depends entirely on how the collection actually gets used, not on which one sounds the most advanced.

![Access pattern branching into read heavy, balanced or write heavy, and producer consumer handoff, each pointing at the concurrent collection that fits](../images/concurrent-collections/1783512255552-952837636.png)

#### Read heavy, write rare

CopyOnWriteArrayList, or an immutable snapshot swapped behind a volatile reference, fits here. Reads are lock free and cheap. Writes are expensive but infrequent enough that the cost barely matters.

#### Balanced or write heavy maps

ConcurrentHashMap fits here. It gives lock free or low contention reads and writes that only block within a small slice of the structure, so throughput keeps scaling as you add threads.

#### Producer, consumer handoff

A BlockingQueue in Java, or the queue module in Python, fits here. These are built around threads waiting for work to appear or waiting for space to free up, using condition variables internally instead of spinning or busy waiting.

#### Single threaded environments

In JavaScript's typical runtime, the event loop already guarantees that synchronous code never interleaves, so plain objects and arrays are safe without any concurrent collection at all. The concern only returns with worker threads and shared memory, where Atomics and SharedArrayBuffer take over the role locks play elsewhere.

| Access pattern | Good fit | Why |
|---|---|---|
| Many reads, rare writes | CopyOnWriteArrayList | Reads never lock, writes pay a one time copy cost |
| Frequent reads and writes on a map | ConcurrentHashMap | Fine grained locking lets unrelated keys proceed in parallel |
| Producer and consumer threads | BlockingQueue or queue.Queue | Built in waiting and signaling instead of manual locks |
| Single threaded JavaScript code | Plain Map or Array | Event loop guarantees no interleaving of synchronous code |
| Parallel numeric counters | Atomics on SharedArrayBuffer | Hardware level atomic operations, no lock at all |

**✅ Pros**

- Coarse locking is simple to reason about, one lock, one rule.
- Coarse locking is easy to verify by inspection, there is only one code path to check.
- Purpose built concurrent collections scale with thread count instead of flattening out.
- Purpose built concurrent collections often expose atomic compound operations, removing whole classes of bugs.

**❌ Cons**

- Coarse locking turns every operation into a queue, even unrelated ones.
- Coarse locking makes one slow operation stall all other threads.
- Concurrent collections have a wider surface area, more to learn per structure.
- Concurrent collections can hide subtle differences, like CopyOnWriteArrayList iterators never seeing later writes.

---

## 6. Worked example, an in-memory cache under load

Say you are building a small in-memory cache that many request handling threads read from constantly, and a background refresh thread updates every few seconds.

#### Step 1, identify the access pattern

Reads vastly outnumber writes. Every incoming request reads the cache. Only the refresh thread writes, and only occasionally.

#### Step 2, rule out a plain collection

A plain HashMap would corrupt under concurrent reads and writes the moment refresh overlaps with a request thread's read, exactly the torn read problem from section 1.

#### Step 3, rule out one coarse lock

A single lock around the whole cache would force every request thread to wait in line just to read a value, even though they are not writing anything. That throttles the busiest part of the system to protect the rarest part.

#### Step 4, pick ConcurrentHashMap

ConcurrentHashMap gives lock free reads for the request threads and safe, isolated updates for the refresh thread, which is exactly the shape of this workload.

**java**

```java
import java.util.concurrent.ConcurrentHashMap;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        CacheExample cache = new CacheExample();
        cache.refresh("theme", "light");
        System.out.println("theme = " + cache.read("theme"));
        Thread refresher = new Thread(() -> cache.refresh("theme", "dark"));
        refresher.start();
        refresher.join();
        System.out.println("theme = " + cache.read("theme"));
    }
}

class CacheExample {
    private final ConcurrentHashMap<String, String> cache = new ConcurrentHashMap<>();

    public String read(String key) {
        return cache.get(key); // lock free, never blocks writers
    }

    public void refresh(String key, String newValue) {
        cache.put(key, newValue); // isolated to this key's bucket
    }
}

```

**python**

```python
import threading

class CacheExample:
    def __init__(self):
        self._lock = threading.Lock()
        self._cache = {}

    def read(self, key):
        # A short critical section keeps contention low even though
        # Python lacks a built in concurrent map.
        with self._lock:
            return self._cache.get(key)

    def refresh(self, key, new_value):
        with self._lock:
            self._cache[key] = new_value

def main():
    cache = CacheExample()
    cache.refresh("theme", "light")
    print("theme = " + cache.read("theme"))
    refresher = threading.Thread(target=lambda: cache.refresh("theme", "dark"))
    refresher.start()
    refresher.join()
    print("theme = " + cache.read("theme"))

if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <mutex>
#include <string>
#include <thread>
#include <unordered_map>
using namespace std;

class CacheExample {
public:
    string read(const string& key) {
        // A short critical section keeps contention low even though
        // C++ has no built in concurrent map either.
        lock_guard<mutex> lock(mtx);
        auto it = cache.find(key);
        return it == cache.end() ? "" : it->second;
    }

    void refresh(const string& key, const string& newValue) {
        lock_guard<mutex> lock(mtx);
        cache[key] = newValue; // isolated by the same short lock
    }

private:
    mutex mtx;
    unordered_map<string, string> cache;
};

int main() {
    CacheExample cache;
    cache.refresh("theme", "light");
    cout << "theme = " << cache.read("theme") << endl;
    thread refresher([&cache] { cache.refresh("theme", "dark"); });
    refresher.join();
    cout << "theme = " << cache.read("theme") << endl;
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Collections.Concurrent;
using System.Threading;

public class Program
{
    public static void Main(string[] args)
    {
        CacheExample cache = new CacheExample();
        cache.Refresh("theme", "light");
        Console.WriteLine("theme = " + cache.Read("theme"));
        Thread refresher = new Thread(() => cache.Refresh("theme", "dark"));
        refresher.Start();
        refresher.Join();
        Console.WriteLine("theme = " + cache.Read("theme"));
    }
}

class CacheExample
{
    private readonly ConcurrentDictionary<string, string> cache = new ConcurrentDictionary<string, string>();

    public string Read(string key)
    {
        string value;
        return cache.TryGetValue(key, out value) ? value : null;
    }

    public void Refresh(string key, string newValue)
    {
        cache[key] = newValue;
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

type CacheExample struct {
	cache sync.Map
}

func (c *CacheExample) Read(key string) string {
	value, ok := c.cache.Load(key)
	if !ok {
		return ""
	}
	return value.(string)
}

func (c *CacheExample) Refresh(key string, newValue string) {
	c.cache.Store(key, newValue)
}

func main() {
	cache := &CacheExample{}
	cache.Refresh("theme", "light")
	fmt.Println("theme = " + cache.Read("theme"))
	var wg sync.WaitGroup
	wg.Add(1)
	go func() {
		defer wg.Done()
		cache.Refresh("theme", "dark")
	}()
	wg.Wait()
	fmt.Println("theme = " + cache.Read("theme"))
}

```

Notice that the Python version still needs a lock, because the standard library has no ConcurrentHashMap equivalent, but the critical section is tiny and fast, which keeps contention low even without fine grained internal striping.

---

## 7. Common pitfalls when switching to concurrent collections

#### Assuming atomic pieces add up to an atomic whole

A get followed by a put on a ConcurrentHashMap is still two separate atomic operations, not one. Another thread can write between them. Use merge, compute, or putIfAbsent instead of hand rolling that sequence.

#### Iterating and expecting the latest data

Iterators over concurrent collections are typically weakly consistent. They reflect the state at some point during iteration, not necessarily every update made after the iterator was created.

#### Mixing a concurrent collection with an external lock

Wrapping a ConcurrentHashMap in your own coarse lock throws away everything it was built to give you. If you need multi step atomicity across several keys, that is a sign you need a different design, not a bigger lock.

- Prefer atomic compound methods over separate read then write calls.
- Do not assume iteration order or freshness guarantees you did not explicitly verify.
- Only add external locking for operations that truly span multiple keys or multiple collections.

---

## 8. Rule of thumb for picking a concurrent collection

Start by counting reads against writes, not by picking the most impressive sounding structure.

![Decision flow for the rule of thumb, count reads versus writes, then check whether atomic compound operations or a producer consumer handoff are needed](../images/concurrent-collections/1783512257413-246268742.png)

#### The short version

- Reads dominate and writes are rare: reach for CopyOnWriteArrayList or an immutable snapshot swap.
- Reads and writes are both frequent on a map: reach for ConcurrentHashMap.
- Threads hand work to each other: reach for a blocking queue.
- You are in a single threaded JavaScript context: plain collections are already safe, save concurrent tools for worker threads.
- You only need a single counter or flag: reach for an atomic primitive before reaching for any collection at all.

> **When in doubt, measure**
> 
> Contention is easy to guess wrong. If you are unsure whether coarse locking is actually a bottleneck, measure it under realistic load before reaching for a more complex structure you do not yet need.

Ordinary collections are not broken, they were simply never asked to be shared. Concurrent collections exist because a single lock treats every operation the same, while real workloads rarely do.

Match the collection to the shape of your access pattern, and thread safety stops being something you bolt on and becomes something the structure already gives you.
