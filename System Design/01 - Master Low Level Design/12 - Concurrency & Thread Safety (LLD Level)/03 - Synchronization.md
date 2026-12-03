# Synchronization

*Master Low Level Design › Concurrency & Thread Safety (LLD Level)*

Source: https://algorithmxlr8.io/lld/synchronization

If you have already studied thread safety, you know that a lock (mutex) solves one specific problem: making sure only one thread touches a piece of shared data at a time.

> **Synchronization** is the bigger toolbox this lesson is about the set of tools that let threads coordinate with each other, not just take turns.

**Coordination means things like:** "**wait until there is something for me to do**," "**let at most 5 of you run at once**," or "**nobody moves to the next stage until everyone has finished this one.**" A plain lock cannot express any of those.

---

## 1. What is Synchronization?

**Synchronization** is the process of coordinating multiple threads so that shared resources are accessed in a safe and predictable manner. It ensures that only the appropriate threads can access or modify shared data at a given time, preventing race conditions, data corruption, and inconsistent results.

Synchronization controls how threads interact with shared resources, ensuring that concurrent operations produce correct and deterministic outcomes even when multiple threads execute simultaneously.

---

## 2. Why a lock by itself is not enough

**A lock guarantees mutual exclusion:** only one thread is inside the protected section at a time. But a lock has no concept of waiting for a condition. Imagine a shared to-do list between two threads one thread adds tasks, the other removes and processes them.

The processing thread needs to do nothing when the list is empty, rather than constantly opening the list, finding it empty, closing it, and checking again a moment later.

That repeated checking is called busy-waiting, and it is wasteful: the CPU spins doing pointless work instead of sitting idle, and it also adds delay, because the checking thread might not glance at the list at exactly the moment a new task arrives.

What is actually needed is a way for a thread to say "**put me to sleep, and wake me up specifically when there is a task to process**" and that is precisely what a condition variable provides. This is the first and most important idea in this lesson, so it gets the most detailed treatment.

---

## 3. Condition variables

A **condition variable** lets a thread sleep until a specific condition becomes true. While waiting, it automatically releases the lock so other threads can make progress. When another thread updates the shared state, it sends a signal, waking the waiting thread, which re-acquires the lock and checks the condition again.

> **Note**
> 
> **A real-world analogy.** Picture a single fitting room at a clothing store with one staff member holding the key (that's the mutex only one customer is ever inside). 
> 
> A customer who wants to try on clothes but finds the room occupied does not stand there yanking the door handle every second (that would be busy-waiting). 
> 
> Instead, they give their name to the staff member and sit down in the waiting area (that's calling wait on the condition variable) and they hand back any claim on the room while they wait. 
> 
> When the current customer leaves and unlocks the door, the staff member calls the next name (that's signal) and that customer gets the key and re-enters.

---

## 4. How a Condition Variable Works

- Step 1:** A thread acquires the mutex (lock).
- Step 2:** The thread checks whether the required condition is true (for example, whether the queue contains data).
- Step 3:** If the condition is not satisfied, the thread calls `wait()`.
- Step 4:** `wait()` atomically releases the mutex and puts the thread to sleep.
- Step 5:** Another thread acquires the mutex and modifies the shared state (for example, adds an item to the queue).
- Step 6:** After updating the state, that thread calls `signal()` (or `notify()`).
- Step 7:** The sleeping thread is awakened.
- Step 8:** Before continuing, the awakened thread must re-acquire the mutex.
- Step 9:** Once the mutex is acquired, the thread checks the condition again.
- Step 10:** If the condition is now true, the thread continues its work.
- Step 11:** If the condition is still false, the thread goes back to waiting.

This process ensures that threads sleep efficiently while waiting for a state change and wake up safely when another thread signals that progress can be made.

---

## 5. Why Re-check After Waking Up?

A thread should never assume that waking up means the condition is now true. After waking up, it must always check the condition again before proceeding.

### Scenario A: Spurious Wakeup

Sometimes the operating system can wake a thread even though no `signal()` or `notify()` was sent.

This is called a spurious wakeup**. When the thread checks the condition again, it may find that nothing has changed and simply go back to waiting.

---

### Scenario B: Stolen Wakeup

Imagine two consumer threads are waiting for an item in a queue. A producer adds one item and sends a signal. Both consumers wake up and compete for the lock.

The first consumer acquires the lock, takes the only item, and releases the lock. When the second consumer finally gets the lock, it finds the queue empty again. Without re-checking the condition, it would proceed incorrectly.

---

## 6. Producer-Consumer Pattern

The Producer-Consumer pattern is used when one or more producer threads generate data and one or more consumer threads process that data. Both communicate through a shared buffer. Producers must wait when the buffer is full, and consumers must wait when the buffer is empty.

### Producer Flow (`put()`)

- Step 1: Acquire the Lock: **The producer acquires the lock before accessing the shared buffer.
- Step 2: Check if the Buffer is Full: **The producer checks whether the queue has reached its maximum capacity.
- Step 3: Wait if Full: **If the buffer is full, the producer goes to sleep and releases the lock until space becomes available.
- Step 4: Add the Item: **Once space is available, the producer adds the item to the queue.
- Step 5: Notify a Consumer: **The producer signals `notEmpty` to wake up a consumer waiting for data.
- Step 6: Release the Lock: **The producer releases the lock and finishes its work.

---

### Consumer Flow (`take()`)

- Step 1: Acquire the Lock: **The consumer acquires the lock before accessing the shared buffer.
- Step 2: Check if the Buffer is Empty: **The consumer checks whether there is any item available in the queue.
- Step 3: Wait if Empty: **If the buffer is empty, the consumer goes to sleep and releases the lock until an item arrives.
- Step 4: Remove the Item: **Once an item is available, the consumer removes it from the queue.
- Step 5: Notify a Producer: **The consumer signals `notFull` to wake up a producer waiting for free space.
- Step 6: Release the Lock: **The consumer releases the lock and returns the item.

**javascript**

```javascript
class BoundedBuffer<T> {

    private final Queue<T> queue = new LinkedList<>();
    private final int capacity;
    private final ReentrantLock lock = new ReentrantLock();
    private final Condition notFull  = lock.newCondition();
    private final Condition notEmpty = lock.newCondition();

    void put(T item) throws InterruptedException {
        lock.lock();                                  // step 1: acquire the lock
        try {
            while (queue.size() == capacity) {       // step 2: check condition
                notFull.await();                       // step 2b: release lock + sleep, as ONE action
            }                                          // step 5: re-check happens because this is a while, not an if
            queue.add(item);                          // condition true — safe to proceed
            notEmpty.signal();                       // step 3: wake a sleeping consumer
        } finally { lock.unlock(); }
    }

    T take() throws InterruptedException {
        lock.lock();
        try {
            while (queue.isEmpty()) {
                notEmpty.await();
            }
            T item = queue.poll();
            notFull.signal();                        // wake a sleeping producer
            return item;
        } finally { lock.unlock(); }
    }
}
```

**python**

```python
import threading
from collections import deque


class BoundedBuffer:
    def __init__(self, capacity):
        self.queue = deque()
        self.capacity = capacity
        self.lock = threading.Lock()
        self.not_full = threading.Condition(self.lock)
        self.not_empty = threading.Condition(self.lock)

    def put(self, item):
        with self.not_full:                        # step 1: acquire the lock
            while len(self.queue) == self.capacity:  # step 2: check condition
                self.not_full.wait()                 # step 2b: release lock + sleep, as ONE action
            # step 5: re-check happens because this is a while, not an if
            self.queue.append(item)                  # condition true, safe to proceed
            self.not_empty.notify()                  # step 3: wake a sleeping consumer

    def take(self):
        with self.not_empty:
            while not self.queue:
                self.not_empty.wait()
            item = self.queue.popleft()
            self.not_full.notify()                   # wake a sleeping producer
            return item


if __name__ == "__main__":
    buffer = BoundedBuffer(2)

    buffer.put(1)
    buffer.put(2)
    print("Buffer filled with 2 items")

    print(f"Took: {buffer.take()}")
    print(f"Took: {buffer.take()}")
```

**java**

```java
import java.util.*;
import java.util.concurrent.locks.*;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        BoundedBuffer<Integer> buffer = new BoundedBuffer<>(2);

        buffer.put(1);
        buffer.put(2);
        System.out.println("Buffer filled with 2 items");

        System.out.println("Took: " + buffer.take());
        System.out.println("Took: " + buffer.take());
    }
}

class BoundedBuffer<T> {
    private final Queue<T> queue = new LinkedList<>();
    private final int capacity;
    private final ReentrantLock lock = new ReentrantLock();
    private final Condition notFull  = lock.newCondition();
    private final Condition notEmpty = lock.newCondition();

    BoundedBuffer(int capacity) {
        this.capacity = capacity;
    }

    void put(T item) throws InterruptedException {
        lock.lock();                                  // step 1: acquire the lock
        try {
            while (queue.size() == capacity) {       // step 2: check condition
                notFull.await();                       // step 2b: release lock + sleep, as ONE action
            }                                          // step 5: re-check happens because this is a while, not an if
            queue.add(item);                          // condition true, safe to proceed
            notEmpty.signal();                       // step 3: wake a sleeping consumer
        } finally { lock.unlock(); }
    }

    T take() throws InterruptedException {
        lock.lock();
        try {
            while (queue.isEmpty()) {
                notEmpty.await();
            }
            T item = queue.poll();
            notFull.signal();                        // wake a sleeping producer
            return item;
        } finally { lock.unlock(); }
    }
}

```

**cpp**

```cpp
#include <condition_variable>
#include <deque>
#include <iostream>
#include <mutex>
using namespace std;

template <typename T>
class BoundedBuffer {
    deque<T> queue;
    int capacity;
    mutex mtx;
    condition_variable notFull, notEmpty;
public:
    BoundedBuffer(int capacity) : capacity(capacity) {}

    void put(T item) {
        unique_lock<mutex> lock(mtx);                       // step 1: acquire the lock
        notFull.wait(lock, [&]() { return (int)queue.size() < capacity; });  // step 2+5: wait releases lock, re-checks on wake
        queue.push_back(item);                              // condition true, safe to proceed
        notEmpty.notify_one();                               // step 3: wake a sleeping consumer
    }

    T take() {
        unique_lock<mutex> lock(mtx);
        notEmpty.wait(lock, [&]() { return !queue.empty(); });
        T item = queue.front();
        queue.pop_front();
        notFull.notify_one();                                // wake a sleeping producer
        return item;
    }
};

int main() {
    BoundedBuffer<int> buffer(2);

    buffer.put(1);
    buffer.put(2);
    cout << "Buffer filled with 2 items" << endl;

    cout << "Took: " << buffer.take() << endl;
    cout << "Took: " << buffer.take() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Threading;

class BoundedBuffer<T>
{
    private readonly Queue<T> queue = new Queue<T>();
    private readonly int capacity;
    private readonly object lockObj = new object();

    public BoundedBuffer(int capacity)
    {
        this.capacity = capacity;
    }

    public void Put(T item)
    {
        lock (lockObj)
        {
            while (queue.Count == capacity)
            {
                Monitor.Wait(lockObj);
            }
            queue.Enqueue(item);
            Monitor.PulseAll(lockObj);
        }
    }

    public T Take()
    {
        lock (lockObj)
        {
            while (queue.Count == 0)
            {
                Monitor.Wait(lockObj);
            }
            T item = queue.Dequeue();
            Monitor.PulseAll(lockObj);
            return item;
        }
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        BoundedBuffer<int> buffer = new BoundedBuffer<int>(2);

        buffer.Put(1);
        buffer.Put(2);
        Console.WriteLine("Buffer filled with 2 items");

        Console.WriteLine("Took: " + buffer.Take());
        Console.WriteLine("Took: " + buffer.Take());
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
	queue    []int
	capacity int
	lock     sync.Mutex
	notFull  *sync.Cond
	notEmpty *sync.Cond
}

func NewBoundedBuffer(capacity int) *BoundedBuffer {
	b := &BoundedBuffer{capacity: capacity}
	b.notFull = sync.NewCond(&b.lock)
	b.notEmpty = sync.NewCond(&b.lock)
	return b
}

func (b *BoundedBuffer) Put(item int) {
	b.lock.Lock()
	defer b.lock.Unlock()
	for len(b.queue) == b.capacity {
		b.notFull.Wait()
	}
	b.queue = append(b.queue, item)
	b.notEmpty.Signal()
}

func (b *BoundedBuffer) Take() int {
	b.lock.Lock()
	defer b.lock.Unlock()
	for len(b.queue) == 0 {
		b.notEmpty.Wait()
	}
	item := b.queue[0]
	b.queue = b.queue[1:]
	b.notFull.Signal()
	return item
}

func main() {
	buffer := NewBoundedBuffer(2)

	buffer.Put(1)
	buffer.Put(2)
	fmt.Println("Buffer filled with 2 items")

	fmt.Println("Took:", buffer.Take())
	fmt.Println("Took:", buffer.Take())
}

```

---

### Why Use `while` Instead of `if`?

A thread may wake up even when the condition is still false. Therefore, after every wakeup, the thread must check the condition again.

Using `while` ensures the thread keeps waiting until the condition is actually satisfied, preventing synchronization bugs caused by spurious or stolen wakeups.

---

> **Note**
> 
> Real-World Analogy
> Imagine a parking garage with **10 parking spots**. Cars can enter as long as a spot is available. Once all 10 spots are occupied, any new car must wait outside until someone leaves. Every time a car exits, a spot becomes free and one waiting car can enter. A semaphore works in exactly the same way it controls access to a limited number of resources using a counter.

---

## 7. What is a Semaphore?

A semaphore is a synchronization mechanism that controls access to a shared resource using a counter called **permits**.

Unlike a mutex, which allows only one thread at a time, a semaphore can allow multiple threads to proceed simultaneously up to a configured limit.

Each `acquire()` operation consumes a permit. If no permits are available, the thread waits. Each `release()` operation returns a permit and may wake a waiting thread.

### Semaphore Example (3 Permits)

- Step 1: Initial State: **The semaphore starts with 3 permits** available.
- Step 2: Threads Acquire Permits**

Thread A acquires a permit and starts running.  
Thread B acquires a permit and starts running.  
Thread C acquires a permit and starts running.

- Step 3: No Permits Left: **All 3 permits are now in use, so the permit count becomes 0.
- Step 4: Another Thread Arrives: **Thread D tries to acquire a permit but must wait because none are available.
- Step 5: A Permit is Released: **Thread A finishes its work and releases its permit.
- Step 6: Waiting Thread Continues: **The permit count becomes 1, Thread D wakes up, acquires the permit, and starts running.

---

### Connection Pool Example

- Step 1: Create a Semaphore with 10 Permits: **The semaphore is initialized with 10 permits, representing 10 available database connections.
- Step 2: Request a Connection: **When a thread calls `acquire()`, it consumes one permit.
- Step 3: Check Permit Availability: **If permits are available, the thread gets a connection immediately. If all permits are in use, the thread waits.
- Step 4: Return the Connection: **When the thread finishes using the connection, it calls `release()`.
- Step 5: Wake Waiting Threads: **The released permit becomes available again and a waiting thread can proceed.

**javascript**

```javascript
import java.util.concurrent.Semaphore;

class ConnectionPool {
    // starts with 10 permits — at most 10 connections checked out at once
    private final Semaphore permits = new Semaphore(10);

    Connection acquire() throws InterruptedException {
        permits.acquire();   // decrements the counter; sleeps if it would go below 0
        return createOrReuseConnection();
    }

    void release(Connection conn) {
        returnToPool(conn);
        permits.release();   // increments the counter; wakes one sleeper if any are waiting
    }
}
```

**python**

```python
import threading


class Connection:
    def __init__(self, conn_id):
        self.id = conn_id


class ConnectionPool:
    def __init__(self):
        # starts with a count of 10, at most 10 connections checked out at once
        self.semaphore = threading.Semaphore(10)
        self.next_id = 0

    def acquire(self):
        self.semaphore.acquire()   # decrements the counter; sleeps if it would go below 0
        return self._create_or_reuse_connection()

    def release(self, conn):
        self._return_to_pool(conn)
        self.semaphore.release()   # increments the counter; wakes one sleeper if any are waiting

    def _create_or_reuse_connection(self):
        conn = Connection(self.next_id)
        self.next_id += 1
        return conn

    def _return_to_pool(self, conn):
        print(f"Connection {conn.id} returned to pool")


if __name__ == "__main__":
    pool = ConnectionPool()
    conn = pool.acquire()
    print(f"Acquired connection {conn.id}")
    pool.release(conn)
```

**java**

```java
import java.util.concurrent.Semaphore;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        ConnectionPool pool = new ConnectionPool();
        Connection conn = pool.acquire();
        System.out.println("Acquired connection " + conn.id);
        pool.release(conn);
    }
}

class Connection {
    int id;
    Connection(int id) { this.id = id; }
}

class ConnectionPool {
    // starts with a count of 10, at most 10 connections checked out at once
    private final Semaphore semaphore = new Semaphore(10);
    private int nextId = 0;

    Connection acquire() throws InterruptedException {
        semaphore.acquire();   // decrements the counter; sleeps if it would go below 0
        return createOrReuseConnection();
    }

    void release(Connection conn) {
        returnToPool(conn);
        semaphore.release();   // increments the counter; wakes one sleeper if any are waiting
    }

    private Connection createOrReuseConnection() {
        return new Connection(nextId++);
    }

    private void returnToPool(Connection conn) {
        System.out.println("Connection " + conn.id + " returned to pool");
    }
}

```

**cpp**

```cpp
#include <condition_variable>
#include <iostream>
#include <mutex>
using namespace std;

struct Connection {
    int id;
};

class Semaphore {
    mutex mtx;
    condition_variable cv;
    int count;
public:
    explicit Semaphore(int semaphore) : count(semaphore) {}

    void acquire() {
        unique_lock<mutex> lock(mtx);
        cv.wait(lock, [&]() { return count > 0; });
        count--;
    }

    void release() {
        lock_guard<mutex> lock(mtx);
        count++;
        cv.notify_one();
    }
};

class ConnectionPool {
    // starts with a count of 10, at most 10 connections checked out at once
    Semaphore semaphore{10};
    int nextId = 0;
public:
    Connection acquire() {
        semaphore.acquire();   // decrements the counter; blocks if it would go below 0
        return createOrReuseConnection();
    }

    void release(const Connection& conn) {
        returnToPool(conn);
        semaphore.release();   // increments the counter; wakes one waiter if any are blocked
    }

private:
    Connection createOrReuseConnection() {
        return {nextId++};
    }

    void returnToPool(const Connection& conn) {
        cout << "Connection " << conn.id << " returned to pool" << endl;
    }
};

int main() {
    ConnectionPool pool;
    Connection conn = pool.acquire();
    cout << "Acquired connection " << conn.id << endl;
    pool.release(conn);
    return 0;
}

```

**csharp**

```csharp
using System;
using System.Threading;

class Connection
{
    public int Id;

    public Connection(int id)
    {
        Id = id;
    }
}

class ConnectionPool
{
    private readonly SemaphoreSlim semaphore = new SemaphoreSlim(10, 10);
    private int nextId = 0;

    public Connection Acquire()
    {
        semaphore.Wait();
        return CreateOrReuseConnection();
    }

    public void Release(Connection conn)
    {
        ReturnToPool(conn);
        semaphore.Release();
    }

    private Connection CreateOrReuseConnection()
    {
        return new Connection(nextId++);
    }

    private void ReturnToPool(Connection conn)
    {
        Console.WriteLine("Connection " + conn.Id + " returned to pool");
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        ConnectionPool pool = new ConnectionPool();
        Connection conn = pool.Acquire();
        Console.WriteLine("Acquired connection " + conn.Id);
        pool.Release(conn);
    }
}

```

**go**

```go
package main

import "fmt"

type Connection struct {
	id int
}

type ConnectionPool struct {
	semaphore chan struct{}
	nextID  int
}

func NewConnectionPool() *ConnectionPool {
	return &ConnectionPool{semaphore: make(chan struct{}, 10)}
}

func (p *ConnectionPool) Acquire() Connection {
	p.semaphore <- struct{}{}
	return p.createOrReuseConnection()
}

func (p *ConnectionPool) Release(conn Connection) {
	p.returnToPool(conn)
	<-p.semaphore
}

func (p *ConnectionPool) createOrReuseConnection() Connection {
	conn := Connection{id: p.nextID}
	p.nextID++
	return conn
}

func (p *ConnectionPool) returnToPool(conn Connection) {
	fmt.Printf("Connection %d returned to pool\n", conn.id)
}

func main() {
	pool := NewConnectionPool()
	conn := pool.Acquire()
	fmt.Printf("Acquired connection %d\n", conn.id)
	pool.Release(conn)
}

```

### 

### Semaphore vs Mutex

A **mutex** allows only one thread inside the critical section at a time and usually requires the same thread that acquired the lock to release it.

A **semaphore** uses a counter and does not track ownership. Any thread can release a permit, even if it was not the thread that acquired it.

Because of this, semaphores are ideal for controlling a fixed number of resources, such as database connections, API request limits, worker slots, or parking spaces.

---

> **Note**
> 
> Real-World Analogy
> Imagine four students working on different sections of a group project. Even if three students finish early, they cannot start the presentation until the fourth student also finishes their part. Everyone waits at a common meeting point before moving to the next phase. This is exactly what a **barrier** does.

## 

## 8. What is a Barrier?

A barrier is a synchronization mechanism that forces multiple threads to wait until all participating threads reach the same point in execution. Once the last thread arrives, all waiting threads are released together and can continue to the next phase.

---

### Barrier Flow

- Step 1: Start Phase 1: **All worker threads begin their Phase 1 work independently.
- Step 2: Reach the Barrier: **As each thread finishes Phase 1, it arrives at the barrier.
- Step 3: Wait for Others: **Threads that arrive early must wait for the remaining threads.
- Step 4: Last Thread Arrives: **When the final thread reaches the barrier, the waiting condition is satisfied.
- Step 5: Release Everyone: **The barrier releases all waiting threads simultaneously.
- Step 6: Start Phase 2: **All threads proceed to Phase 2 together.

---

### Barrier Example

1. Step 1: **Worker A, B, C, and D start Phase 1.
2. Step 2: **A, B, and C finish quickly and reach the barrier.
3. Step 3: **A, B, and C wait because D is still working.
4. Step 4: **D eventually finishes and reaches the barrier.
5. Step 5: **The barrier releases all four workers.
6. Step 6: **Phase 2 begins for everyone at the same time.

**javascript**

```javascript
import java.util.concurrent.CyclicBarrier;

int numWorkers = 4;
CyclicBarrier barrier = new CyclicBarrier(numWorkers,
    () -> System.out.println("All 4 workers arrived — phase 2 begins"));

Runnable worker = () -> {
    runPhaseOneComputation();             // each worker finishes at its own pace
    try {
        barrier.await();                   // blocks here until ALL 4 have called await()
    } catch (Exception e) { throw new RuntimeException(e); }
    runPhaseTwoComputation();             // only runs after everyone clears the barrier
};
```

**python**

```python
import threading
import time

NUM_WORKERS = 4
phase_one_log = [None] * NUM_WORKERS
phase_two_log = [None] * NUM_WORKERS


def run_phase_one_computation(worker_id):
    time.sleep((NUM_WORKERS - worker_id) * 0.002)
    phase_one_log[worker_id] = f"Worker-{worker_id} finished phase 1"


def run_phase_two_computation(worker_id):
    phase_two_log[worker_id] = f"Worker-{worker_id} running phase 2"


def phase_complete():
    for line in phase_one_log:
        print(line)
    print("All 4 workers arrived, phase 2 begins")


def main():
    num_workers = NUM_WORKERS
    barrier = threading.Barrier(num_workers, action=phase_complete)

    def worker(worker_id):
        run_phase_one_computation(worker_id)  # each worker finishes at its own pace
        barrier.wait()                        # blocks here until ALL 4 have called wait()
        run_phase_two_computation(worker_id)  # only runs after everyone clears the barrier

    threads = [threading.Thread(target=worker, args=(i,), name=f"Worker-{i}") for i in range(num_workers)]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    for line in phase_two_log:
        print(line)


if __name__ == "__main__":
    main()

```

**java**

```java
import java.util.concurrent.*;

public class Main {
    static final int NUM_WORKERS = 4;
    static final String[] phaseOneLog = new String[NUM_WORKERS];
    static final String[] phaseTwoLog = new String[NUM_WORKERS];

    static void runPhaseOneComputation(int id) throws InterruptedException {
        Thread.sleep((NUM_WORKERS - id) * 2);
        phaseOneLog[id] = "Worker-" + id + " finished phase 1";
    }

    static void runPhaseTwoComputation(int id) {
        phaseTwoLog[id] = "Worker-" + id + " running phase 2";
    }

    public static void main(String[] args) throws InterruptedException {
        int numWorkers = NUM_WORKERS;
        CyclicBarrier barrier = new CyclicBarrier(numWorkers, () -> {
            for (String line : phaseOneLog) System.out.println(line);
            System.out.println("All 4 workers arrived, phase 2 begins");
        });

        Thread[] threads = new Thread[numWorkers];
        for (int i = 0; i < numWorkers; i++) {
            final int id = i;
            threads[i] = new Thread(() -> {
                try {
                    runPhaseOneComputation(id);   // each worker finishes at its own pace
                    barrier.await();               // blocks here until ALL 4 have called await()
                } catch (Exception e) { throw new RuntimeException(e); }
                runPhaseTwoComputation(id);       // only runs after everyone clears the barrier
            });
            threads[i].start();
        }
        for (Thread t : threads) t.join();
        for (String line : phaseTwoLog) System.out.println(line);
    }
}

```

**cpp**

```cpp
#include <chrono>
#include <condition_variable>
#include <functional>
#include <iostream>
#include <mutex>
#include <string>
#include <thread>
#include <vector>
using namespace std;

const int NUM_WORKERS = 4;
vector<string> phaseOneLog(NUM_WORKERS);
vector<string> phaseTwoLog(NUM_WORKERS);

class CyclicBarrier {
    mutex mtx;
    condition_variable cv;
    int parties;
    int waiting = 0;
    int generation = 0;
    function<void()> action;
public:
    CyclicBarrier(int parties, function<void()> action) : parties(parties), action(action) {}

    void await() {
        unique_lock<mutex> lock(mtx);
        int gen = generation;
        if (++waiting == parties) {
            action();
            waiting = 0;
            generation++;
            cv.notify_all();
            return;
        }
        cv.wait(lock, [&]() { return gen != generation; });
    }
};

void runPhaseOneComputation(int id) {
    this_thread::sleep_for(chrono::milliseconds((NUM_WORKERS - id) * 2));
    phaseOneLog[id] = "Worker-" + to_string(id) + " finished phase 1";
}

void runPhaseTwoComputation(int id) {
    phaseTwoLog[id] = "Worker-" + to_string(id) + " running phase 2";
}

int main() {
    int numWorkers = NUM_WORKERS;
    CyclicBarrier barrier(numWorkers, []() {
        for (const string& line : phaseOneLog) cout << line << endl;
        cout << "All 4 workers arrived, phase 2 begins" << endl;
    });

    vector<thread> threads;
    for (int i = 0; i < numWorkers; i++) {
        threads.emplace_back([&barrier, i]() {
            runPhaseOneComputation(i);        // each worker finishes at its own pace
            barrier.await();                  // blocks here until ALL 4 have arrived
            runPhaseTwoComputation(i);        // only runs after everyone clears the barrier
        });
    }
    for (auto& t : threads) t.join();
    for (const string& line : phaseTwoLog) cout << line << endl;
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
    const int NUM_WORKERS = 4;
    static readonly string[] phaseOneLog = new string[NUM_WORKERS];
    static readonly string[] phaseTwoLog = new string[NUM_WORKERS];

    static void RunPhaseOneComputation(int id)
    {
        Thread.Sleep((NUM_WORKERS - id) * 2);
        phaseOneLog[id] = "Worker-" + id + " finished phase 1";
    }

    static void RunPhaseTwoComputation(int id)
    {
        phaseTwoLog[id] = "Worker-" + id + " running phase 2";
    }

    public static void Main(string[] args)
    {
        int numWorkers = NUM_WORKERS;
        Barrier barrier = new Barrier(numWorkers, b =>
        {
            foreach (string line in phaseOneLog) Console.WriteLine(line);
            Console.WriteLine("All 4 workers arrived, phase 2 begins");
        });

        List<Thread> threads = new List<Thread>();
        for (int i = 0; i < numWorkers; i++)
        {
            int id = i;
            Thread t = new Thread(() =>
            {
                RunPhaseOneComputation(id);
                barrier.SignalAndWait();
                RunPhaseTwoComputation(id);
            });
            threads.Add(t);
            t.Start();
        }
        foreach (Thread t in threads) t.Join();
        foreach (string line in phaseTwoLog) Console.WriteLine(line);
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

const NumWorkers = 4

var phaseOneLog = make([]string, NumWorkers)
var phaseTwoLog = make([]string, NumWorkers)

type CyclicBarrier struct {
	mu         sync.Mutex
	cond       *sync.Cond
	parties    int
	waiting    int
	generation int
	action     func()
}

func NewCyclicBarrier(parties int, action func()) *CyclicBarrier {
	b := &CyclicBarrier{parties: parties, action: action}
	b.cond = sync.NewCond(&b.mu)
	return b
}

func (b *CyclicBarrier) Await() {
	b.mu.Lock()
	defer b.mu.Unlock()
	gen := b.generation
	b.waiting++
	if b.waiting == b.parties {
		b.action()
		b.waiting = 0
		b.generation++
		b.cond.Broadcast()
		return
	}
	for gen == b.generation {
		b.cond.Wait()
	}
}

func runPhaseOneComputation(id int) {
	time.Sleep(time.Duration((NumWorkers-id)*2) * time.Millisecond)
	phaseOneLog[id] = fmt.Sprintf("Worker-%d finished phase 1", id)
}

func runPhaseTwoComputation(id int) {
	phaseTwoLog[id] = fmt.Sprintf("Worker-%d running phase 2", id)
}

func main() {
	numWorkers := NumWorkers
	barrier := NewCyclicBarrier(numWorkers, func() {
		for _, line := range phaseOneLog {
			fmt.Println(line)
		}
		fmt.Println("All 4 workers arrived, phase 2 begins")
	})

	var wg sync.WaitGroup
	for i := 0; i < numWorkers; i++ {
		wg.Add(1)
		go func(id int) {
			defer wg.Done()
			runPhaseOneComputation(id)
			barrier.Await()
			runPhaseTwoComputation(id)
		}(i)
	}
	wg.Wait()
	for _, line := range phaseTwoLog {
		fmt.Println(line)
	}
}

```

## 

## 9. What is a Monitor?

A monitor is not a new synchronization primitive. It is a design pattern that combines:

- Shared state
- A mutex (lock)
- Condition variables

into a single class.

The goal is to ensure that all access to shared data happens through methods that already handle synchronization correctly.

---

### How a Monitor Works

- Step 1: **Store the shared data inside a class.
- Step 2: **Keep the lock and condition variables private.
- Step 3: **Expose public methods such as `put()` and `take()`.
- Step 4: **Perform locking and unlocking inside those methods.
- Step 5: **Prevent external code from directly accessing the shared state.
- Step 6: **Guarantee thread safety through the class design itself.

---

### Example: Bounded Buffer

The `BoundedBuffer` class is a monitor because it contains:

- The shared queue
- The lock protecting the queue
- The condition variables used for waiting

Clients simply call `put()` and `take()` without worrying about locks. The monitor hides the synchronization details and ensures the shared data is accessed safely.

---

## 10. Picking the right tool

1. Mutex:** You need exactly one rule: only one thread touches this data at a time. No waiting for a condition, no counting, no phases. The simplest and most common need.
2. Condition variable:** A thread needs to go to sleep until some specific fact about shared state becomes true buffer not empty, task finished, flag set and be woken efficiently rather than polling.
3. Semaphore**: You need to allow up to N things at once, not just one a pool of resources, a concurrency limit or you need one thread to signal another without an ownership relationship between them.
4. Barrier**: A fixed group of threads must all complete the current phase before any of them is allowed to start the next phase. Common in parallel simulations and batch processing pipelines.
5. Monitor**: Not a separate primitive a way of packaging a mutex and its condition variables together with the data they protect, so every caller is forced through correct synchronization automatically.

---

## 11. Common mistakes

**Mistake 1: Using `if` Instead of **`**whil**e`

A thread can wake up even when the condition is still false. Using `if` checks the condition only once, while `while` keeps checking until the condition is actually true.

---

**Mistake 2: Signalling Before Updating State**

Always update the shared state before calling `signal()` or `notify()`. Otherwise, a waking thread may not see the expected change and go back to sleep.

---

**Mistake 3: Unbalanced `acquire()` and `release()`**

Every `acquire()` must have a matching `release()`. Missing a release can block all future threads, while extra releases can allow more access than intended.

---

**Mistake 4: Using `signal()` Instead of `notifyAll()`**

If multiple threads are waiting for different conditions, waking only one thread may wake the wrong one. Use `notifyAll()`when multiple waiters could be affected.

---

**Mistake 5: Busy Waiting Instead of Using Condition Variables**

Continuously checking a condition in a loop wastes CPU and adds unnecessary delays. Condition variables allow threads to sleep efficiently until the state actually changes.

---

## 12. Quick reference

- Mutex: **One thread at a time. The foundation everything else in this lesson builds on top of.
- Condition variable: **Sleep until a condition is true, paired with a mutex. Always re-check in a loop after waking never assume one wakeup means success.
- Semaphore: **A counter with acquire/release. Bounds concurrency to N, or signals across threads with no ownership requirement.
- Barrier: **All N threads block until all N arrive, then everyone is released together. For phase-based parallel work.
- Monitor: **Shared state plus its lock plus its conditions, bundled in one class so every caller goes through correct synchronization automatically.
- Default approach: **Start with a mutex. Add a condition variable the moment a thread needs to wait for a state change. Add a semaphore when bounding concurrency to more than one.
