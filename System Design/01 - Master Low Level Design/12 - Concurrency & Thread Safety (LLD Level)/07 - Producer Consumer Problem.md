# Producer Consumer Problem

*Master Low Level Design › Concurrency & Thread Safety (LLD Level)*

Source: https://algorithmxlr8.io/lld/producer-consumer-problem

Imagine a busy kitchen where chefs keep placing finished dishes on a small pass through counter, and waiters keep picking dishes up from that same counter to serve them.

The counter only holds so many plates. If the chefs get too far ahead, the counter fills up and they have to pause. If the waiters get too far ahead, the counter goes empty and they have to wait for the next dish.

This everyday picture is exactly the producer consumer problem in concurrent programming. One or more threads produce items, one or more threads consume them, and they share a common buffer in between.

Getting this coordination wrong is one of the most common sources of subtle concurrency bugs, so this lesson walks through the naive broken approach first, then builds up to the correct patterns used in real systems.

> The producer consumer problem asks how independent producer and consumer threads can safely share a bounded buffer without racing each other, losing items, or corrupting shared state.

---

## 1. Setting up the problem

A producer consumer system has three moving parts. Producer threads generate items and push them somewhere. Consumer threads pull items from that same place and process them.

The third part is the shared buffer sitting between them. It is usually a queue with a fixed capacity, which is why this is often called the bounded buffer problem.

#### Why a buffer at all

Without a buffer, a producer would have to hand an item directly to a consumer and wait for it to be accepted, which ties the two together tightly and kills throughput.

A buffer decouples the two sides. Producers can run ahead when consumers are briefly slow, and consumers can drain a backlog when producers pause.

#### Why bounded and not unlimited

An unlimited buffer sounds simpler, but it just moves the problem. If producers are consistently faster than consumers, an unbounded queue grows forever and eventually exhausts memory.

- Producers must pause when the buffer is full, this is called backpressure
- Consumers must pause when the buffer is empty, there is nothing to do
- The buffer itself must never be corrupted by concurrent access

> **Real world framing**
> 
> Message queues, job schedulers, logging pipelines, and thread pools are all producer consumer systems at their core, just with different names for producer, consumer, and buffer.

---

## 2. The naive shared list approach

A tempting first attempt is to just use a plain list or array shared between threads, with producers appending and consumers removing.

This looks fine in a single threaded mental model, but multiple threads touching the same list at the same time is a recipe for a race condition.

![Two producers both reading the same buffer size, both deciding there is room, and both writing to the same slot so one item is silently lost](../images/producer-consumer-problem/1783512302536-808502918.png)

#### What actually goes wrong

Operations like checking the size, adding an element, and removing an element are each made of several smaller steps under the hood. When two threads interleave those steps, the list can end up in an inconsistent state.

- Two producers can both read the same size, both decide there is room, and both write, silently overwriting each other
- A consumer can read stale size information and try to remove from an empty list, crashing or returning garbage
- Items can be lost entirely because a write from one thread overwrites a write from another before it is read
- The same item can be delivered to two different consumers because of a corrupted internal index

> **Why this is hard to catch**
> 
> These bugs often do not show up in testing because they depend on precise timing between threads. They tend to appear only under production load, which makes them expensive to diagnose.

#### A broken example

Here is a minimal version of the naive approach. It compiles and runs, and it often appears to work in casual testing, but it is not safe.

**javascript**

```javascript
// BROKEN: no synchronization, race condition waiting to happen
class NaiveBuffer {
  constructor(capacity) {
    this.capacity = capacity;
    this.items = [];
  }

  produce(item) {
    // Time-of-check to time-of-use gap: another thread can run here
    if (this.items.length < this.capacity) {
      this.items.push(item);
    }
  }

  consume() {
    if (this.items.length > 0) {
      return this.items.shift();
    }
    return null;
  }
}

// Two "producer" and "consumer" callbacks racing on the same buffer
// with no lock protecting items.length and the push/shift calls.
const buffer = new NaiveBuffer(5);

```

**python**

```python
import threading

# BROKEN: no synchronization, race condition waiting to happen
class NaiveBuffer:
    def __init__(self, capacity):
        self.capacity = capacity
        self.items = []

    def produce(self, item):
        # Gap between check and mutation, another thread can slip in here
        if len(self.items) < self.capacity:
            self.items.append(item)

    def consume(self):
        if len(self.items) > 0:
            return self.items.pop(0)
        return None

    def size(self):
        return len(self.items)

# Multiple producer threads calling produce() on the same
# NaiveBuffer with zero locking around the list.

if __name__ == "__main__":
    capacity = 100
    buffer = NaiveBuffer(capacity)
    producer_count = 5
    items_per_producer = 50  # 250 attempts total against a capacity of 100

    def produce_many():
        for i in range(items_per_producer):
            buffer.produce(i)

    threads = [threading.Thread(target=produce_many) for _ in range(producer_count)]
    for t in threads:
        t.start()
    for t in threads:
        t.join()

    print(f"Capacity was: {capacity}")
    print(f"Produce attempts from concurrent producers: {producer_count * items_per_producer}")
    print("(With no locking, the final size can land above capacity, "
          "below it, or even throw, depending on timing. That is the bug.)")
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        int capacity = 100;
        NaiveBuffer buffer = new NaiveBuffer(capacity);
        int producerCount = 5;
        int itemsPerProducer = 50; // 250 attempts total against a capacity of 100

        Thread[] producers = new Thread[producerCount];
        for (int p = 0; p < producerCount; p++) {
            producers[p] = new Thread(() -> {
                for (int i = 0; i < itemsPerProducer; i++) {
                    buffer.produce(i);
                }
            });
        }
        for (Thread t : producers) t.start();
        for (Thread t : producers) t.join();

        System.out.println("Capacity was: " + capacity);
        System.out.println("Produce attempts from concurrent producers: " + (producerCount * itemsPerProducer));
        System.out.println("(With no locking, the final size can land above capacity, " +
                "below it, or even throw, depending on timing. That is the bug.)");
    }
}

// BROKEN: no synchronization, race condition waiting to happen
class NaiveBuffer {
    private final int capacity;
    private final List<Integer> items = new ArrayList<>();

    NaiveBuffer(int capacity) {
        this.capacity = capacity;
    }

    void produce(int item) {
        // Check and mutate are two separate steps, not atomic together
        if (items.size() < capacity) {
            items.add(item);
        }
    }

    Integer consume() {
        if (items.size() > 0) {
            return items.remove(0);
        }
        return null;
    }

    int size() {
        return items.size();
    }
}

// Several Thread instances calling produce/consume concurrently
// on the same NaiveBuffer, with no lock guarding the ArrayList.
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <thread>
#include <optional>

// BROKEN: no synchronization, race condition waiting to happen
class NaiveBuffer {
private:
    int capacity;
    std::vector<int> items;

public:
    explicit NaiveBuffer(int capacity) : capacity(capacity) {
        items.reserve(capacity);
    }

    void produce(int item) {
        // Check and mutate are two separate steps, not atomic together
        if (static_cast<int>(items.size()) < capacity) {
            items.push_back(item);
        }
    }

    std::optional<int> consume() {
        if (items.size() > 0) {
            int item = items.front();
            items.erase(items.begin());
            return item;
        }
        return std::nullopt;
    }

    int size() const {
        return static_cast<int>(items.size());
    }
};

// Several std::thread instances calling produce() concurrently on
// the same NaiveBuffer, with no lock guarding the vector.

int main() {
    int capacity = 100;
    NaiveBuffer buffer(capacity);
    int producerCount = 5;
    int itemsPerProducer = 50; // 250 attempts total against a capacity of 100

    std::vector<std::thread> producers;
    for (int p = 0; p < producerCount; p++) {
        producers.emplace_back([&buffer, itemsPerProducer]() {
            for (int i = 0; i < itemsPerProducer; i++) {
                buffer.produce(i);
            }
        });
    }
    for (auto& t : producers) t.join();

    std::cout << "Capacity was: " << capacity << std::endl;
    std::cout << "Produce attempts from concurrent producers: " << (producerCount * itemsPerProducer) << std::endl;
    std::cout << "(With no locking, the final size can land above capacity, "
              << "below it, or even throw, depending on timing. That is the bug.)" << std::endl;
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
        int capacity = 100;
        NaiveBuffer buffer = new NaiveBuffer(capacity);
        int producerCount = 5;
        int itemsPerProducer = 50;

        Thread[] producers = new Thread[producerCount];
        for (int p = 0; p < producerCount; p++)
        {
            producers[p] = new Thread(() =>
            {
                try
                {
                    for (int i = 0; i < itemsPerProducer; i++)
                    {
                        buffer.Produce(i);
                    }
                }
                catch (Exception)
                {
                }
            });
        }
        foreach (Thread t in producers) t.Start();
        foreach (Thread t in producers) t.Join();

        Console.WriteLine("Capacity was: " + capacity);
        Console.WriteLine("Produce attempts from concurrent producers: " + (producerCount * itemsPerProducer));
        Console.WriteLine("(With no locking, the final size can land above capacity, " +
                "below it, or even throw, depending on timing. That is the bug.)");
    }
}

class NaiveBuffer
{
    private readonly int capacity;
    private readonly List<int> items = new List<int>();

    public NaiveBuffer(int capacity)
    {
        this.capacity = capacity;
    }

    public void Produce(int item)
    {
        if (items.Count < capacity)
        {
            items.Add(item);
        }
    }

    public int? Consume()
    {
        if (items.Count > 0)
        {
            int item = items[0];
            items.RemoveAt(0);
            return item;
        }
        return null;
    }

    public int Size()
    {
        return items.Count;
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

type NaiveBuffer struct {
	capacity int
	items    []int
}

func NewNaiveBuffer(capacity int) *NaiveBuffer {
	return &NaiveBuffer{capacity: capacity}
}

func (b *NaiveBuffer) Produce(item int) {
	if len(b.items) < b.capacity {
		b.items = append(b.items, item)
	}
}

func (b *NaiveBuffer) Consume() (int, bool) {
	if len(b.items) > 0 {
		item := b.items[0]
		b.items = b.items[1:]
		return item, true
	}
	return 0, false
}

func (b *NaiveBuffer) Size() int {
	return len(b.items)
}

func main() {
	capacity := 100
	buffer := NewNaiveBuffer(capacity)
	producerCount := 5
	itemsPerProducer := 50

	var wg sync.WaitGroup
	for p := 0; p < producerCount; p++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for i := 0; i < itemsPerProducer; i++ {
				buffer.Produce(i)
			}
		}()
	}
	wg.Wait()

	fmt.Println("Capacity was:", capacity)
	fmt.Println("Produce attempts from concurrent producers:", producerCount*itemsPerProducer)
	fmt.Println("(With no locking, the final size can land above capacity, " +
		"below it, or even throw, depending on timing. That is the bug.)")
}
```

> 🧪 **What breaks in practice**
> 
> Run this naive buffer with four producer threads and four consumer threads pushing thousands of items each. The final consumed count will almost never match the produced count, and occasionally the program throws an index out of range error from the shift or remove call.

---

## 3. The bounded buffer idea

The fix starts with recognizing that every operation on the shared buffer needs to be treated as one indivisible step, not a sequence of separate reads and writes.

A mutex or lock around the buffer state ensures only one thread can inspect or modify it at a time. That alone solves the corruption problem, but it does not solve waiting.

#### Locking is necessary but not sufficient

If a producer holds the lock and finds the buffer full, it cannot just spin forever holding the lock, because that would block every other thread, including consumers who could free up space.

The thread needs to release the lock, sleep until something changes, and reacquire the lock before checking again. This is exactly what condition variables provide.

| Requirement | Naive list | Bounded buffer with lock and condition variable |
|---|---|---|
| Prevents corrupted state | No | Yes |
| Producer waits when full | No, silently drops or overflows | Yes, blocks until space is free |
| Consumer waits when empty | No, returns null or crashes | Yes, blocks until an item arrives |
| Wakes waiting threads on change | No | Yes, via notify |

---

## 4. Wait and notify coordination

The classic solution pairs a mutex with a condition variable, sometimes exposed in languages as wait, notify, and notifyAll, or as condition.wait and condition.notify.

![A producer acquiring the lock, waiting and releasing it when the buffer is full, then waking and rechecking after a consumer calls notify](../images/producer-consumer-problem/1783512304291-643376554.png)

#### The core rules

1. A producer acquires the lock, then checks if the buffer is full
2. If full, the producer calls wait, which atomically releases the lock and sleeps
3. When a consumer removes an item, it calls notify to wake a sleeping producer
4. The woken producer reacquires the lock and rechecks the condition before proceeding
5. The same pattern applies symmetrically for consumers waiting on an empty buffer

#### Why the recheck matters

A thread that wakes up from wait must always recheck its condition in a loop, not just assume the world is now as it hoped. This protects against spurious wakeups and against another thread sneaking in first and taking the last slot or the last item.

> **Rule of thumb**
> 
> Always wrap wait calls in a while loop that rechecks the condition, never in a plain if statement. This single habit prevents a large share of concurrency bugs.

#### Correct implementation with explicit wait and notify

This version uses a lock plus condition variables directly, so you can see exactly where waiting and waking happen.

**javascript**

```javascript
// CORRECT: explicit wait/notify style using async coordination
// Node has no native condition variables, so we model wait/notify
// with promises that resolve when notify is called.
class BoundedBuffer {
  constructor(capacity) {
    this.capacity = capacity;
    this.items = [];
    this.waitingProducers = [];
    this.waitingConsumers = [];
  }

  async produce(item) {
    while (this.items.length >= this.capacity) {
      await new Promise((resolve) => this.waitingProducers.push(resolve));
    }
    this.items.push(item);
    if (this.waitingConsumers.length > 0) {
      this.waitingConsumers.shift()(); // notify one waiting consumer
    }
  }

  async consume() {
    while (this.items.length === 0) {
      await new Promise((resolve) => this.waitingConsumers.push(resolve));
    }
    const item = this.items.shift();
    if (this.waitingProducers.length > 0) {
      this.waitingProducers.shift()(); // notify one waiting producer
    }
    return item;
  }
}

const buffer = new BoundedBuffer(5);

```

**python**

```python
# CORRECT: explicit wait/notify using threading.Condition
import threading

class BoundedBuffer:
    def __init__(self, capacity):
        self.capacity = capacity
        self.items = []
        self.condition = threading.Condition()

    def produce(self, item):
        with self.condition:
            while len(self.items) >= self.capacity:
                self.condition.wait()  # release lock, sleep, reacquire on wake
            self.items.append(item)
            self.condition.notify_all()  # wake any waiting consumer

    def consume(self):
        with self.condition:
            while len(self.items) == 0:
                self.condition.wait()
            item = self.items.pop(0)
            self.condition.notify_all()  # wake any waiting producer
            return item


if __name__ == "__main__":
    buffer = BoundedBuffer(3)
    producer_log = []
    consumer_log = []

    def produce_five():
        for i in range(1, 6):
            buffer.produce(i)
            producer_log.append(f"produced {i}")

    def consume_five():
        for _ in range(1, 6):
            item = buffer.consume()
            consumer_log.append(f"consumed {item}")

    producer = threading.Thread(target=produce_five)
    consumer = threading.Thread(target=consume_five)
    producer.start()
    consumer.start()
    producer.join()
    consumer.join()

    for line in producer_log:
        print(line)
    for line in consumer_log:
        print(line)
```

**java**

```java
// CORRECT: explicit wait/notify using synchronized and Object monitor
import java.util.ArrayList;
import java.util.LinkedList;
import java.util.List;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        BoundedBuffer buffer = new BoundedBuffer(3);
        List<String> producerLog = new ArrayList<>();
        List<String> consumerLog = new ArrayList<>();

        Thread producer = new Thread(() -> {
            for (int i = 1; i <= 5; i++) {
                try {
                    buffer.produce(i);
                    producerLog.add("produced " + i);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }
        });

        Thread consumer = new Thread(() -> {
            for (int i = 1; i <= 5; i++) {
                try {
                    int item = buffer.consume();
                    consumerLog.add("consumed " + item);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }
        });

        producer.start();
        consumer.start();
        producer.join();
        consumer.join();

        for (String line : producerLog) System.out.println(line);
        for (String line : consumerLog) System.out.println(line);
    }
}

class BoundedBuffer {
    private final int capacity;
    private final LinkedList<Integer> items = new LinkedList<>();
    private final Object lock = new Object();

    BoundedBuffer(int capacity) {
        this.capacity = capacity;
    }

    void produce(int item) throws InterruptedException {
        synchronized (lock) {
            while (items.size() >= capacity) {
                lock.wait(); // release lock, sleep, reacquire on wake
            }
            items.add(item);
            lock.notifyAll(); // wake any waiting consumer
        }
    }

    int consume() throws InterruptedException {
        synchronized (lock) {
            while (items.isEmpty()) {
                lock.wait();
            }
            int item = items.removeFirst();
            lock.notifyAll(); // wake any waiting producer
            return item;
        }
    }
}
```

**cpp**

```cpp
// CORRECT: explicit wait/notify using std::mutex and std::condition_variable
#include <iostream>
#include <deque>
#include <mutex>
#include <condition_variable>
#include <thread>
#include <vector>
#include <string>

class BoundedBuffer {
private:
    int capacity;
    std::deque<int> items;
    std::mutex mtx;
    std::condition_variable cv;

public:
    explicit BoundedBuffer(int capacity) : capacity(capacity) {}

    void produce(int item) {
        std::unique_lock<std::mutex> lock(mtx);
        cv.wait(lock, [this]() { return static_cast<int>(items.size()) < capacity; });
        items.push_back(item);
        cv.notify_all(); // wake any waiting consumer
    }

    int consume() {
        std::unique_lock<std::mutex> lock(mtx);
        cv.wait(lock, [this]() { return !items.empty(); });
        int item = items.front();
        items.pop_front();
        cv.notify_all(); // wake any waiting producer
        return item;
    }
};

int main() {
    BoundedBuffer buffer(3);
    std::vector<std::string> producerLog;
    std::vector<std::string> consumerLog;

    std::thread producer([&buffer, &producerLog]() {
        for (int i = 1; i <= 5; i++) {
            buffer.produce(i);
            producerLog.push_back("produced " + std::to_string(i));
        }
    });

    std::thread consumer([&buffer, &consumerLog]() {
        for (int i = 1; i <= 5; i++) {
            int item = buffer.consume();
            consumerLog.push_back("consumed " + std::to_string(item));
        }
    });

    producer.join();
    consumer.join();

    for (const auto& line : producerLog) std::cout << line << std::endl;
    for (const auto& line : consumerLog) std::cout << line << std::endl;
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
        BoundedBuffer buffer = new BoundedBuffer(3);
        List<string> producerLog = new List<string>();
        List<string> consumerLog = new List<string>();

        Thread producer = new Thread(() =>
        {
            for (int i = 1; i <= 5; i++)
            {
                buffer.Produce(i);
                producerLog.Add("produced " + i);
            }
        });

        Thread consumer = new Thread(() =>
        {
            for (int i = 1; i <= 5; i++)
            {
                int item = buffer.Consume();
                consumerLog.Add("consumed " + item);
            }
        });

        producer.Start();
        consumer.Start();
        producer.Join();
        consumer.Join();

        foreach (string line in producerLog) Console.WriteLine(line);
        foreach (string line in consumerLog) Console.WriteLine(line);
    }
}

class BoundedBuffer
{
    private readonly int capacity;
    private readonly Queue<int> items = new Queue<int>();
    private readonly object lockObj = new object();

    public BoundedBuffer(int capacity)
    {
        this.capacity = capacity;
    }

    public void Produce(int item)
    {
        lock (lockObj)
        {
            while (items.Count >= capacity)
            {
                Monitor.Wait(lockObj);
            }
            items.Enqueue(item);
            Monitor.PulseAll(lockObj);
        }
    }

    public int Consume()
    {
        lock (lockObj)
        {
            while (items.Count == 0)
            {
                Monitor.Wait(lockObj);
            }
            int item = items.Dequeue();
            Monitor.PulseAll(lockObj);
            return item;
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

type BoundedBuffer struct {
	capacity int
	items    []int
	mu       sync.Mutex
	cond     *sync.Cond
}

func NewBoundedBuffer(capacity int) *BoundedBuffer {
	b := &BoundedBuffer{capacity: capacity}
	b.cond = sync.NewCond(&b.mu)
	return b
}

func (b *BoundedBuffer) Produce(item int) {
	b.mu.Lock()
	defer b.mu.Unlock()
	for len(b.items) >= b.capacity {
		b.cond.Wait()
	}
	b.items = append(b.items, item)
	b.cond.Broadcast()
}

func (b *BoundedBuffer) Consume() int {
	b.mu.Lock()
	defer b.mu.Unlock()
	for len(b.items) == 0 {
		b.cond.Wait()
	}
	item := b.items[0]
	b.items = b.items[1:]
	b.cond.Broadcast()
	return item
}

func main() {
	buffer := NewBoundedBuffer(3)
	var producerLog []string
	var consumerLog []string

	var wg sync.WaitGroup
	wg.Add(2)

	go func() {
		defer wg.Done()
		for i := 1; i <= 5; i++ {
			buffer.Produce(i)
			producerLog = append(producerLog, fmt.Sprintf("produced %d", i))
		}
	}()

	go func() {
		defer wg.Done()
		for i := 1; i <= 5; i++ {
			item := buffer.Consume()
			consumerLog = append(consumerLog, fmt.Sprintf("consumed %d", item))
		}
	}()

	wg.Wait()

	for _, line := range producerLog {
		fmt.Println(line)
	}
	for _, line := range consumerLog {
		fmt.Println(line)
	}
}
```

> 🧪 **Why notifyAll over notify**
> 
> notify wakes exactly one waiting thread, chosen arbitrarily, which can be wrong if some waiters are producers and others are consumers on the same condition. notifyAll wakes everyone, and each rechecks its own while loop condition, so it is safer by default even though it wakes a few extra threads.

---

## 5. Visualizing the bounded buffer

The diagram below shows two producers pushing into a bounded buffer of capacity five and two consumers draining it, with the wait states triggered at the full and empty edges.

![Producers and consumers around a bounded buffer, with wait states shown when the buffer is full or empty](../images/producer-consumer-problem/1783494814049-779024583.png)

When the buffer hits capacity, any producer trying to add another item moves into the waiting state instead of overwriting data or spinning uselessly.

Symmetrically, when the buffer is empty, consumers wait rather than reading garbage or busy looping on an empty check.

---

## 6. A full worked example with multiple producers and consumers

Putting it together, here is a complete runnable style example with more than one producer and more than one consumer sharing a single bounded buffer.

#### What to watch for

- Every producer and every consumer shares the exact same buffer instance
- The lock is acquired for the whole check-then-act sequence, never just part of it
- Waking threads always recheck their condition before touching shared state

**javascript**

```javascript
// Full example: 2 producers, 2 consumers, one bounded buffer
async function producerLoop(buffer, id, count) {
  for (let i = 0; i < count; i++) {
    await buffer.produce(`item-${id}-${i}`);
    console.log(`producer ${id} added item ${i}`);
  }
}

async function consumerLoop(buffer, id, count) {
  for (let i = 0; i < count; i++) {
    const item = await buffer.consume();
    console.log(`consumer ${id} took ${item}`);
  }
}

async function run() {
  const buffer = new BoundedBuffer(5);
  await Promise.all([
    producerLoop(buffer, 1, 10),
    producerLoop(buffer, 2, 10),
    consumerLoop(buffer, 1, 10),
    consumerLoop(buffer, 2, 10),
  ]);
}

```

**python**

```python
# Restated from the bounded buffer shown earlier in this topic,
# included here so this example can run on its own
import threading

class BoundedBuffer:
    def __init__(self, capacity):
        self.capacity = capacity
        self.items = []
        self.condition = threading.Condition()

    def produce(self, item):
        with self.condition:
            while len(self.items) >= self.capacity:
                self.condition.wait()
            self.items.append(item)
            self.condition.notify_all()

    def consume(self):
        with self.condition:
            while len(self.items) == 0:
                self.condition.wait()
            item = self.items.pop(0)
            self.condition.notify_all()
            return item

# Full example: 2 producers, 2 consumers, one bounded buffer
def main():
    buffer = BoundedBuffer(5)
    produced = []
    consumed = []
    log_lock = threading.Lock()

    def producer():
        for i in range(10):
            buffer.produce(i)
            with log_lock:
                produced.append(i)

    def consumer():
        for _ in range(10):
            item = buffer.consume()
            with log_lock:
                consumed.append(item)

    p1 = threading.Thread(target=producer)
    p2 = threading.Thread(target=producer)
    c1 = threading.Thread(target=consumer)
    c2 = threading.Thread(target=consumer)
    for t in (p1, p2, c1, c2):
        t.start()
    for t in (p1, p2, c1, c2):
        t.join()

    for item in sorted(produced):
        print(f"produced {item}")
    for item in sorted(consumed):
        print(f"consumed {item}")
    print(f"total produced {len(produced)}, total consumed {len(consumed)}")

if __name__ == "__main__":
    main()
```

**java**

```java
// Restated from the bounded buffer shown earlier in this topic,
// included here so this example can run on its own
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedList;
import java.util.List;

// Full example: 2 producers, 2 consumers, one bounded buffer
public class Main {
    public static void main(String[] args) throws InterruptedException {
        BoundedBuffer buffer = new BoundedBuffer(5);
        List<Integer> produced = Collections.synchronizedList(new ArrayList<>());
        List<Integer> consumed = Collections.synchronizedList(new ArrayList<>());

        Runnable producer = () -> {
            for (int i = 0; i < 10; i++) {
                try {
                    buffer.produce(i);
                    produced.add(i);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }
        };

        Runnable consumer = () -> {
            for (int i = 0; i < 10; i++) {
                try {
                    int item = buffer.consume();
                    consumed.add(item);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }
        };

        Thread p1 = new Thread(producer);
        Thread p2 = new Thread(producer);
        Thread c1 = new Thread(consumer);
        Thread c2 = new Thread(consumer);
        p1.start(); p2.start(); c1.start(); c2.start();
        p1.join(); p2.join(); c1.join(); c2.join();

        Collections.sort(produced);
        Collections.sort(consumed);
        for (int item : produced) System.out.println("produced " + item);
        for (int item : consumed) System.out.println("consumed " + item);
        System.out.println("total produced " + produced.size() + ", total consumed " + consumed.size());
    }
}

class BoundedBuffer {
    private final int capacity;
    private final LinkedList<Integer> items = new LinkedList<>();
    private final Object lock = new Object();

    BoundedBuffer(int capacity) {
        this.capacity = capacity;
    }

    void produce(int item) throws InterruptedException {
        synchronized (lock) {
            while (items.size() >= capacity) {
                lock.wait();
            }
            items.add(item);
            lock.notifyAll();
        }
    }

    int consume() throws InterruptedException {
        synchronized (lock) {
            while (items.isEmpty()) {
                lock.wait();
            }
            int item = items.removeFirst();
            lock.notifyAll();
            return item;
        }
    }
}
```

**cpp**

```cpp
// Restated from the bounded buffer shown earlier in this topic,
// included here so this example can run on its own
#include <iostream>
#include <deque>
#include <mutex>
#include <condition_variable>
#include <thread>
#include <vector>
#include <algorithm>

class BoundedBuffer {
private:
    int capacity;
    std::deque<int> items;
    std::mutex mtx;
    std::condition_variable cv;

public:
    explicit BoundedBuffer(int capacity) : capacity(capacity) {}

    void produce(int item) {
        std::unique_lock<std::mutex> lock(mtx);
        cv.wait(lock, [this]() { return static_cast<int>(items.size()) < capacity; });
        items.push_back(item);
        cv.notify_all();
    }

    int consume() {
        std::unique_lock<std::mutex> lock(mtx);
        cv.wait(lock, [this]() { return !items.empty(); });
        int item = items.front();
        items.pop_front();
        cv.notify_all();
        return item;
    }
};

// Full example: 2 producers, 2 consumers, one bounded buffer
int main() {
    BoundedBuffer buffer(5);
    std::vector<int> produced;
    std::vector<int> consumed;
    std::mutex logMtx;

    auto producer = [&]() {
        for (int i = 0; i < 10; i++) {
            buffer.produce(i);
            std::lock_guard<std::mutex> guard(logMtx);
            produced.push_back(i);
        }
    };

    auto consumer = [&]() {
        for (int i = 0; i < 10; i++) {
            int item = buffer.consume();
            std::lock_guard<std::mutex> guard(logMtx);
            consumed.push_back(item);
        }
    };

    std::thread p1(producer);
    std::thread p2(producer);
    std::thread c1(consumer);
    std::thread c2(consumer);
    p1.join(); p2.join(); c1.join(); c2.join();

    std::sort(produced.begin(), produced.end());
    std::sort(consumed.begin(), consumed.end());
    for (int item : produced) std::cout << "produced " << item << std::endl;
    for (int item : consumed) std::cout << "consumed " << item << std::endl;
    std::cout << "total produced " << produced.size() << ", total consumed " << consumed.size() << std::endl;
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
        BoundedBuffer buffer = new BoundedBuffer(5);
        List<int> produced = new List<int>();
        List<int> consumed = new List<int>();

        ThreadStart producer = () =>
        {
            for (int i = 0; i < 10; i++)
            {
                buffer.Produce(i);
                lock (produced)
                {
                    produced.Add(i);
                }
            }
        };

        ThreadStart consumer = () =>
        {
            for (int i = 0; i < 10; i++)
            {
                int item = buffer.Consume();
                lock (consumed)
                {
                    consumed.Add(item);
                }
            }
        };

        Thread p1 = new Thread(producer);
        Thread p2 = new Thread(producer);
        Thread c1 = new Thread(consumer);
        Thread c2 = new Thread(consumer);
        p1.Start(); p2.Start(); c1.Start(); c2.Start();
        p1.Join(); p2.Join(); c1.Join(); c2.Join();

        produced.Sort();
        consumed.Sort();
        foreach (int item in produced) Console.WriteLine("produced " + item);
        foreach (int item in consumed) Console.WriteLine("consumed " + item);
        Console.WriteLine("total produced " + produced.Count + ", total consumed " + consumed.Count);
    }
}

class BoundedBuffer
{
    private readonly int capacity;
    private readonly Queue<int> items = new Queue<int>();
    private readonly object lockObj = new object();

    public BoundedBuffer(int capacity)
    {
        this.capacity = capacity;
    }

    public void Produce(int item)
    {
        lock (lockObj)
        {
            while (items.Count >= capacity)
            {
                Monitor.Wait(lockObj);
            }
            items.Enqueue(item);
            Monitor.PulseAll(lockObj);
        }
    }

    public int Consume()
    {
        lock (lockObj)
        {
            while (items.Count == 0)
            {
                Monitor.Wait(lockObj);
            }
            int item = items.Dequeue();
            Monitor.PulseAll(lockObj);
            return item;
        }
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"sync"
)

type BoundedBuffer struct {
	capacity int
	items    []int
	mu       sync.Mutex
	cond     *sync.Cond
}

func NewBoundedBuffer(capacity int) *BoundedBuffer {
	b := &BoundedBuffer{capacity: capacity}
	b.cond = sync.NewCond(&b.mu)
	return b
}

func (b *BoundedBuffer) Produce(item int) {
	b.mu.Lock()
	defer b.mu.Unlock()
	for len(b.items) >= b.capacity {
		b.cond.Wait()
	}
	b.items = append(b.items, item)
	b.cond.Broadcast()
}

func (b *BoundedBuffer) Consume() int {
	b.mu.Lock()
	defer b.mu.Unlock()
	for len(b.items) == 0 {
		b.cond.Wait()
	}
	item := b.items[0]
	b.items = b.items[1:]
	b.cond.Broadcast()
	return item
}

func main() {
	buffer := NewBoundedBuffer(5)
	var produced []int
	var consumed []int
	var logMu sync.Mutex
	var wg sync.WaitGroup

	producer := func() {
		defer wg.Done()
		for i := 0; i < 10; i++ {
			buffer.Produce(i)
			logMu.Lock()
			produced = append(produced, i)
			logMu.Unlock()
		}
	}

	consumer := func() {
		defer wg.Done()
		for i := 0; i < 10; i++ {
			item := buffer.Consume()
			logMu.Lock()
			consumed = append(consumed, item)
			logMu.Unlock()
		}
	}

	wg.Add(4)
	go producer()
	go producer()
	go consumer()
	go consumer()
	wg.Wait()

	sort.Ints(produced)
	sort.Ints(consumed)
	for _, item := range produced {
		fmt.Println("produced", item)
	}
	for _, item := range consumed {
		fmt.Println("consumed", item)
	}
	fmt.Printf("total produced %d, total consumed %d\n", len(produced), len(consumed))
}
```

---

## 7. Using a built in blocking queue instead

Writing your own lock and condition variable logic is a great learning exercise, but production code almost always reaches for a language provided blocking queue instead.

A blocking queue bakes in exactly the same semantics, a bounded capacity, producers blocking when full, consumers blocking when empty, but the implementation is tested, tuned, and far less error prone than a hand rolled version.

![Hand rolled mutex and condition variable code compared side by side with a built in blocking queue that provides the same bounded semantics internally](../images/producer-consumer-problem/1783512305949-53157855.png)

#### Same problem, far less code

**javascript**

```javascript
// Using an async queue library concept (Node has no built-in
// blocking queue, but libraries like p-queue or a simple semaphore
// wrapped channel provide the same guarantees).
const { Channel } = require('some-channel-library'); // conceptual

async function main() {
  const channel = new Channel(5); // capacity 5, blocks on full/empty

  async function producer(id) {
    for (let i = 0; i < 10; i++) {
      await channel.send(`item-${id}-${i}`); // blocks if full
    }
  }

  async function consumer(id) {
    for (let i = 0; i < 10; i++) {
      const item = await channel.receive(); // blocks if empty
      console.log(`consumer ${id} got ${item}`);
    }
  }

  await Promise.all([producer(1), producer(2), consumer(1), consumer(2)]);
}

```

**python**

```python
# Using Python's built-in queue.Queue, which is already
# thread-safe and blocking by default.
import threading
import queue

def main():
    q = queue.Queue(maxsize=5)  # bounded, blocks on put/get automatically
    consumed = []
    log_lock = threading.Lock()

    def producer():
        for i in range(10):
            q.put(i)  # blocks here if the queue is full

    def consumer():
        for _ in range(10):
            item = q.get()  # blocks here if the queue is empty
            with log_lock:
                consumed.append(item)

    p1 = threading.Thread(target=producer)
    p2 = threading.Thread(target=producer)
    c1 = threading.Thread(target=consumer)
    c2 = threading.Thread(target=consumer)
    for t in (p1, p2, c1, c2):
        t.start()
    for t in (p1, p2, c1, c2):
        t.join()

    for item in sorted(consumed):
        print(f"consumed {item}")
    print(f"total consumed {len(consumed)}, left in queue {q.qsize()}")

if __name__ == "__main__":
    main()
```

**java**

```java
// Using Java's built-in BlockingQueue, no manual wait/notify needed
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.BlockingQueue;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        BlockingQueue<Integer> queue = new ArrayBlockingQueue<>(5);
        List<Integer> consumed = Collections.synchronizedList(new ArrayList<>());

        Runnable producer = () -> {
            for (int i = 0; i < 10; i++) {
                try {
                    queue.put(i); // blocks automatically if the queue is full
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }
        };

        Runnable consumer = () -> {
            for (int i = 0; i < 10; i++) {
                try {
                    int item = queue.take(); // blocks automatically if empty
                    consumed.add(item);
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                }
            }
        };

        Thread p1 = new Thread(producer);
        Thread p2 = new Thread(producer);
        Thread c1 = new Thread(consumer);
        Thread c2 = new Thread(consumer);
        p1.start(); p2.start(); c1.start(); c2.start();
        p1.join(); p2.join(); c1.join(); c2.join();

        Collections.sort(consumed);
        for (int item : consumed) System.out.println("consumed " + item);
        System.out.println("total consumed " + consumed.size() + ", left in queue " + queue.size());
    }
}
```

**cpp**

```cpp
// C++'s standard library has no built-in blocking queue, so this
// wraps std::queue with a mutex and condition_variable to get the
// same "put blocks when full, get blocks when empty" behavior
#include <iostream>
#include <queue>
#include <mutex>
#include <condition_variable>
#include <thread>
#include <vector>
#include <algorithm>

class BlockingQueue {
private:
    size_t capacity;
    std::queue<int> items;
    std::mutex mtx;
    std::condition_variable cv;

public:
    explicit BlockingQueue(size_t capacity) : capacity(capacity) {}

    void put(int item) {
        std::unique_lock<std::mutex> lock(mtx);
        cv.wait(lock, [this]() { return items.size() < capacity; }); // blocks automatically if full
        items.push(item);
        cv.notify_all();
    }

    int take() {
        std::unique_lock<std::mutex> lock(mtx);
        cv.wait(lock, [this]() { return !items.empty(); }); // blocks automatically if empty
        int item = items.front();
        items.pop();
        cv.notify_all();
        return item;
    }

    size_t size() {
        std::lock_guard<std::mutex> lock(mtx);
        return items.size();
    }
};

int main() {
    BlockingQueue queue(5);
    std::vector<int> consumed;
    std::mutex logMtx;

    auto producer = [&]() {
        for (int i = 0; i < 10; i++) {
            queue.put(i);
        }
    };

    auto consumer = [&]() {
        for (int i = 0; i < 10; i++) {
            int item = queue.take();
            std::lock_guard<std::mutex> guard(logMtx);
            consumed.push_back(item);
        }
    };

    std::thread p1(producer);
    std::thread p2(producer);
    std::thread c1(consumer);
    std::thread c2(consumer);
    p1.join(); p2.join(); c1.join(); c2.join();

    std::sort(consumed.begin(), consumed.end());
    for (int item : consumed) std::cout << "consumed " << item << std::endl;
    std::cout << "total consumed " << consumed.size() << ", left in queue " << queue.size() << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Threading;

public class Program
{
    public static void Main(string[] args)
    {
        BlockingCollection<int> queue = new BlockingCollection<int>(new ConcurrentQueue<int>(), 5);
        List<int> consumed = new List<int>();

        ThreadStart producer = () =>
        {
            for (int i = 0; i < 10; i++)
            {
                queue.Add(i);
            }
        };

        ThreadStart consumer = () =>
        {
            for (int i = 0; i < 10; i++)
            {
                int item = queue.Take();
                lock (consumed)
                {
                    consumed.Add(item);
                }
            }
        };

        Thread p1 = new Thread(producer);
        Thread p2 = new Thread(producer);
        Thread c1 = new Thread(consumer);
        Thread c2 = new Thread(consumer);
        p1.Start(); p2.Start(); c1.Start(); c2.Start();
        p1.Join(); p2.Join(); c1.Join(); c2.Join();

        consumed.Sort();
        foreach (int item in consumed) Console.WriteLine("consumed " + item);
        Console.WriteLine("total consumed " + consumed.Count + ", left in queue " + queue.Count);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"sync"
)

func main() {
	queue := make(chan int, 5)
	var consumed []int
	var logMu sync.Mutex
	var wg sync.WaitGroup

	producer := func() {
		defer wg.Done()
		for i := 0; i < 10; i++ {
			queue <- i
		}
	}

	consumer := func() {
		defer wg.Done()
		for i := 0; i < 10; i++ {
			item := <-queue
			logMu.Lock()
			consumed = append(consumed, item)
			logMu.Unlock()
		}
	}

	wg.Add(4)
	go producer()
	go producer()
	go consumer()
	go consumer()
	wg.Wait()

	sort.Ints(consumed)
	for _, item := range consumed {
		fmt.Println("consumed", item)
	}
	fmt.Printf("total consumed %d, left in queue %d\n", len(consumed), len(queue))
}
```

**✅ Pros**

- No manual lock or condition variable code to get wrong
- Battle tested under heavy concurrent load
- Comes with extra features like timed offers and polls
- Easier to read and review than hand rolled synchronization

**❌ Cons**

- Less control over exact waking behavior
- Harder to customize for unusual fairness requirements
- Still need to understand the underlying model to debug it well

---

## 8. Common mistakes and pitfalls

Even with the right primitives, there are a handful of mistakes that show up again and again in producer consumer code.

#### Missed notifications

If a producer adds an item but forgets to call notify, a sleeping consumer may never wake up, even though data is sitting right there waiting to be read.

#### Using if instead of while

Checking the condition with if instead of a while loop means a thread that wakes up proceeds without rechecking, which can lead to consuming from an empty buffer if another thread grabbed the item first.

#### Spurious wakeups

Some platforms allow a waiting thread to wake up even when nobody called notify, due to implementation details of the underlying operating system. A while loop recheck protects against this for free.

#### Notify versus notifyAll confusion

Calling notify when multiple different conditions share one lock can wake the wrong kind of thread, leaving the correct one asleep indefinitely. This is sometimes called a lost wakeup.

#### Holding the lock too long

Doing slow work like network calls or file writes while still holding the buffer lock blocks every other thread unnecessarily. Copy the item out, release the lock, then do the slow work.

- Forgetting to notify after a state change that another thread is waiting on
- Using if instead of while around a wait call
- Assuming a woken thread has an up to date view of shared state without rechecking
- Doing expensive work inside the critical section instead of just moving data in and out
- Choosing notify when notifyAll is needed because multiple wait conditions share one lock

> **Debugging tip**
> 
> If a producer consumer system occasionally hangs under load but never crashes, suspect a missed notification or an if instead of while bug before anything else. These are the two most common causes of that exact symptom.

---

## 9. Multiple producers, multiple consumers, and fairness

Everything so far generalizes cleanly from one producer and one consumer to many of each, because the buffer, the lock, and the condition variables do not care how many threads are on either side.

#### Thundering herd

Calling notifyAll wakes every waiting thread, but only one of them can actually proceed, since only one slot or one item became available. The rest recheck their while loop, find nothing changed, and go back to sleep.

This is a small amount of wasted wakeup work, but it is usually a fine tradeoff for correctness, and most built in blocking queues handle it more efficiently internally.

![notifyAll waking every sleeping consumer when only one item is available, so only one consumer proceeds while the others recheck and sleep again](../images/producer-consumer-problem/1783512307874-594340705.png)

#### Fairness is not guaranteed by default

Standard condition variables typically do not guarantee that the longest waiting thread wakes first. If strict ordering matters, a fair lock or an explicit ticketing scheme is needed on top.

> 🧪 **Scaling up producers and consumers**
> 
> A logging system might have twenty application threads producing log lines and three background threads consuming and flushing them to disk. The same bounded buffer pattern applies unchanged, just with more threads on each side.

---

## 10. Connecting this to real systems

The producer consumer pattern is not just an interview topic, it is the backbone of a huge amount of real infrastructure.

![The producer consumer pattern branching out into real systems such as message queues, thread pool task queues, and logging pipelines](../images/producer-consumer-problem/1783512309643-543043389.png)

#### Message queues

Systems like Kafka, RabbitMQ, and SQS are producer consumer problems at a distributed scale, with the bounded buffer replaced by durable, partitioned storage, but the same full and empty backpressure ideas still apply.

#### Thread pools

A thread pool is a consumer side pattern where worker threads pull tasks from a shared blocking queue, and callers submitting tasks are effectively producers pushing into that same queue.

#### Logging and metrics pipelines

Application threads produce log lines or metric points faster than a disk or network sink can absorb them, so a bounded in memory queue smooths out the difference and applies backpressure when needed.

Once this pattern clicks, you start noticing it everywhere, from GPU job scheduling to video frame pipelines to the humble print spooler.

The core lesson holds across all of these: never let two threads touch shared mutable state without coordination, and always give both full and empty conditions a proper place to wait.
