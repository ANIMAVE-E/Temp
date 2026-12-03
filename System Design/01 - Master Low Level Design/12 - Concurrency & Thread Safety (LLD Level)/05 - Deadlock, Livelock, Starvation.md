# Deadlock, Livelock, Starvation

*Master Low Level Design › Concurrency & Thread Safety (LLD Level)*

Source: https://algorithmxlr8.io/lld/deadlock-livelock-starvation

Locks and semaphores help us solve one problem: correctness**. They ensure that multiple threads do not corrupt shared data by accessing it at the wrong time.

However, once correctness is achieved, a new class of concurrency problems appears. The data remains perfectly safe, but some threads stop making progress.

These issues are often more difficult to debug than race conditions because the application does not crash, throw exceptions, or produce incorrect results. Instead, it simply appears stuck.

The three most common progress-related problems are **deadlock**, **livelock**, and **starvation**.

---

## 1. The One-Sentence Difference

Although all three involve a lack of progress, the reason behind the failure is different.

In a **deadlock**, threads are completely blocked because each thread is waiting for a resource held by another thread.

In a **livelock**, threads are actively running and responding to each other, but their actions continuously prevent any useful work from being completed.

In **starvation**, the system as a whole continues to run, but one unlucky thread keeps getting denied the resources it needs and never gets a chance to proceed.

A simple way to remember them is:

- **Deadlock:** Nobody moves.
- **Livelock:** Everybody moves, but nobody gets anywhere.
- **Starvation:** Everyone else moves, but one thread never gets a turn.

---

## 2. Deadlock

A deadlock occurs when two or more threads are waiting for resources held by each other, creating a dependency cycle that can never be resolved.

Each thread is blocked, waiting for something another thread owns. Since no thread can proceed, no thread can release its resource, and the entire system becomes permanently stuck.

The threads are not consuming CPU time. They are simply waiting forever.

---

### The Four Conditions Required for Deadlock

A deadlock can only occur when all four of the following conditions exist simultaneously.

- Mutual Exclusion:** The resource can be held by only one thread at a time. A lock naturally satisfies this condition because only one thread can own it.
- Hold and Wait: **A thread already holding one resource continues to hold it while waiting for another resource.
- No Preemption: **A resource cannot be forcibly taken away from a thread. The thread must voluntarily release it.
- Circular Wait: **A cycle exists where each thread waits for a resource held by another thread in the cycle.

This is the condition that usually creates the deadlock.

---

### How Deadlock Happens

Imagine two locks: **Lock1** and **Lock2**.

Thread A acquires Lock1 and then tries to acquire Lock2.

At the same time, Thread B acquires Lock2 and then tries to acquire Lock1.

Now:

- Thread A waits for Lock2.
- Thread B waits for Lock1.

Neither thread can continue.

Neither thread can release its current lock.

The application is stuck forever.

**java**

```java
import java.util.concurrent.locks.Lock;
import java.util.concurrent.locks.ReentrantLock;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        Transfers transfers = new Transfers();
        Thread a = new Thread(() -> {
            try {
                transfers.transferAtoB();
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        });
        Thread b = new Thread(() -> {
            try {
                transfers.transferBtoA();
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
            }
        });
        a.setDaemon(true);
        b.setDaemon(true);
        a.start();
        b.start();
        a.join(300);
        b.join(300);
        System.out.println("Thread A finished: " + !a.isAlive());
        System.out.println("Thread B finished: " + !b.isAlive());
        if (a.isAlive() && b.isAlive()) {
            System.out.println("Deadlock: A holds Lock 1 and waits for Lock 2, B holds Lock 2 and waits for Lock 1");
        }
    }
}

class Transfers {
    final Lock lock1 = new ReentrantLock();
    final Lock lock2 = new ReentrantLock();

    // Thread A's code

    void transferAtoB() throws InterruptedException {

        lock1.lock();                 // A acquires Lock 1 first

        try {

            Thread.sleep(50);          // gives B time to acquire Lock 2, makes the race visible

            lock2.lock();             // A now wants Lock 2, but B has it, and never releases

            try { /* transfer */ } finally { lock2.unlock(); }

        } finally { lock1.unlock(); }
    }

    // Thread B's code, acquires the SAME two locks in the OPPOSITE order

    void transferBtoA() throws InterruptedException {

        lock2.lock();                 // B acquires Lock 2 first

        try {
            Thread.sleep(50);

            lock1.lock();             // B now wants Lock 1, but A has it, DEADLOCK

            try { /* transfer */ } finally { lock1.unlock(); }

        } finally { lock2.unlock(); }
    }
}

```

**python**

```python
import threading
import time


class Transfers:
    def __init__(self):
        self.lock1 = threading.Lock()
        self.lock2 = threading.Lock()

    # Thread A's code

    def transfer_a_to_b(self):

        self.lock1.acquire()                 # A acquires Lock 1 first

        try:

            time.sleep(0.05)                 # gives B time to acquire Lock 2, makes the race visible

            self.lock2.acquire()             # A now wants Lock 2, but B has it, and never releases

            try:
                pass
            finally:
                self.lock2.release()

        finally:
            self.lock1.release()

    # Thread B's code, acquires the SAME two locks in the OPPOSITE order

    def transfer_b_to_a(self):

        self.lock2.acquire()                 # B acquires Lock 2 first

        try:
            time.sleep(0.05)

            self.lock1.acquire()             # B now wants Lock 1, but A has it, DEADLOCK

            try:
                pass
            finally:
                self.lock1.release()

        finally:
            self.lock2.release()


def main():
    transfers = Transfers()
    a = threading.Thread(target=transfers.transfer_a_to_b, daemon=True)
    b = threading.Thread(target=transfers.transfer_b_to_a, daemon=True)
    a.start()
    b.start()
    a.join(0.3)
    b.join(0.3)
    print("Thread A finished: " + str(not a.is_alive()).lower())
    print("Thread B finished: " + str(not b.is_alive()).lower())
    if a.is_alive() and b.is_alive():
        print("Deadlock: A holds Lock 1 and waits for Lock 2, B holds Lock 2 and waits for Lock 1")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <atomic>
#include <chrono>
#include <iostream>
#include <mutex>
#include <thread>

std::mutex lock1;
std::mutex lock2;

// Thread A's code

void transferAtoB() {

    lock1.lock();                 // A acquires Lock 1 first

    std::this_thread::sleep_for(std::chrono::milliseconds(50)); // gives B time to acquire Lock 2

    lock2.lock();                 // A now wants Lock 2, but B has it, and never releases

    /* transfer */

    lock2.unlock();
    lock1.unlock();
}

// Thread B's code, acquires the SAME two locks in the OPPOSITE order

void transferBtoA() {

    lock2.lock();                 // B acquires Lock 2 first

    std::this_thread::sleep_for(std::chrono::milliseconds(50));

    lock1.lock();                 // B now wants Lock 1, but A has it, DEADLOCK

    /* transfer */

    lock1.unlock();
    lock2.unlock();
}

int main() {
    std::atomic<bool> finishedA{false};
    std::atomic<bool> finishedB{false};
    std::thread a([&finishedA] { transferAtoB(); finishedA = true; });
    std::thread b([&finishedB] { transferBtoA(); finishedB = true; });
    a.detach();
    b.detach();
    std::this_thread::sleep_for(std::chrono::milliseconds(300));
    bool doneA = finishedA;
    bool doneB = finishedB;
    std::cout << "Thread A finished: " << (doneA ? "true" : "false") << std::endl;
    std::cout << "Thread B finished: " << (doneB ? "true" : "false") << std::endl;
    if (!doneA && !doneB) {
        std::cout << "Deadlock: A holds Lock 1 and waits for Lock 2, B holds Lock 2 and waits for Lock 1" << std::endl;
    }
    std::cout.flush();
    std::_Exit(0);
}

```

**javascript**

```javascript
// Thread A's code

void transferAtoB() {

    lock1.lock();                 // A acquires Lock 1 first

    try {

        Thread.sleep(10);          // gives B time to acquire Lock 2 — makes the race 
visible

        lock2.lock();             // A now wants Lock 2 — but B has it, and never releases

        try { /* transfer */ } finally { lock2.unlock(); }

    } finally { lock1.unlock(); }
}

// Thread B's code — acquires the SAME two locks in the OPPOSITE order

void transferBtoA() {

    lock2.lock();                 // B acquires Lock 2 first

    try {
        Thread.sleep(10);

        lock1.lock();             // B now wants Lock 1 — but A has it — DEADLOCK

        try { /* transfer */ } finally { lock1.unlock(); }

    } finally { lock2.unlock(); }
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
        Transfers transfers = new Transfers();
        Thread a = new Thread(transfers.TransferAtoB);
        Thread b = new Thread(transfers.TransferBtoA);
        a.IsBackground = true;
        b.IsBackground = true;
        a.Start();
        b.Start();
        a.Join(300);
        b.Join(300);
        Console.WriteLine("Thread A finished: " + (!a.IsAlive ? "true" : "false"));
        Console.WriteLine("Thread B finished: " + (!b.IsAlive ? "true" : "false"));
        if (a.IsAlive && b.IsAlive)
        {
            Console.WriteLine("Deadlock: A holds Lock 1 and waits for Lock 2, B holds Lock 2 and waits for Lock 1");
        }
    }
}

class Transfers
{
    private readonly object lock1 = new object();
    private readonly object lock2 = new object();

    // Thread A's code

    public void TransferAtoB()
    {

        Monitor.Enter(lock1);                 // A acquires Lock 1 first

        try
        {

            Thread.Sleep(50);                 // gives B time to acquire Lock 2, makes the race visible

            Monitor.Enter(lock2);             // A now wants Lock 2, but B has it, and never releases

            try { /* transfer */ } finally { Monitor.Exit(lock2); }

        }
        finally { Monitor.Exit(lock1); }
    }

    // Thread B's code, acquires the SAME two locks in the OPPOSITE order

    public void TransferBtoA()
    {

        Monitor.Enter(lock2);                 // B acquires Lock 2 first

        try
        {
            Thread.Sleep(50);

            Monitor.Enter(lock1);             // B now wants Lock 1, but A has it, DEADLOCK

            try { /* transfer */ } finally { Monitor.Exit(lock1); }

        }
        finally { Monitor.Exit(lock2); }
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

type Transfers struct {
	lock1 sync.Mutex
	lock2 sync.Mutex
}

// Thread A's code

func (t *Transfers) TransferAtoB() {

	t.lock1.Lock() // A acquires Lock 1 first
	defer t.lock1.Unlock()

	time.Sleep(50 * time.Millisecond) // gives B time to acquire Lock 2, makes the race visible

	t.lock2.Lock() // A now wants Lock 2, but B has it, and never releases
	defer t.lock2.Unlock()
}

// Thread B's code, acquires the SAME two locks in the OPPOSITE order

func (t *Transfers) TransferBtoA() {

	t.lock2.Lock() // B acquires Lock 2 first
	defer t.lock2.Unlock()

	time.Sleep(50 * time.Millisecond)

	t.lock1.Lock() // B now wants Lock 1, but A has it, DEADLOCK
	defer t.lock1.Unlock()
}

func main() {
	transfers := &Transfers{}
	var finishedA, finishedB int32
	go func() {
		transfers.TransferAtoB()
		atomic.StoreInt32(&finishedA, 1)
	}()
	go func() {
		transfers.TransferBtoA()
		atomic.StoreInt32(&finishedB, 1)
	}()
	time.Sleep(300 * time.Millisecond)
	doneA := atomic.LoadInt32(&finishedA) == 1
	doneB := atomic.LoadInt32(&finishedB) == 1
	fmt.Printf("Thread A finished: %t\n", doneA)
	fmt.Printf("Thread B finished: %t\n", doneB)
	if !doneA && !doneB {
		fmt.Println("Deadlock: A holds Lock 1 and waits for Lock 2, B holds Lock 2 and waits for Lock 1")
	}
}

```

Both methods look correct when viewed individually.

The bug only appears because they acquire the same locks in the opposite order.

---

### Why Deadlocks Are Difficult to Debug

Deadlocks often occur only under very specific timing conditions.

The application may run successfully thousands of times before two threads happen to acquire resources in exactly the wrong order.

This makes deadlocks difficult to reproduce and even harder to diagnose in production systems.

---

### Preventing Deadlocks

Deadlocks can be prevented by breaking at least one of the conditions required for a deadlock to occur. The most common techniques are:

**Consistent Lock Ordering: **Always acquire multiple locks in the same order throughout the entire application. If every thread acquires Lock1 before Lock2, a circular dependency can never form.

**Acquire All Resources Together: **Obtain every required lock before starting work. If all locks cannot be acquired, release everything and retry later. This prevents a thread from holding one resource while waiting for another.

**Use Lock Timeouts: **Instead of waiting forever, attempt to acquire a lock for a limited period. If the lock cannot be acquired, release any held resources and retry. This converts a permanent freeze into a recoverable failure.

**Hold Fewer Locks: **The simplest solution is often architectural. The fewer locks a thread holds simultaneously, the lower the chance of creating a dependency cycle.

**In many cases**, redesigning the code to avoid nested locking eliminates the entire category of deadlock problems.

---

## 3. Livelock

A livelock occurs when two or more threads remain active and continuously respond to each other, but never make any actual progress.

Unlike a deadlock, no thread is blocked or waiting forever. Every thread is running, consuming CPU cycles, and repeatedly retrying its work. However, their actions keep interfering with one another in such a way that none of them can ever complete.

A simple way to think about livelock is:

> The threads are moving, but they are not moving forward.

---

### How Livelock Happens

Livelock often appears when threads are designed to be "polite."

Imagine two threads trying to acquire two resources.

To avoid deadlock, each thread follows a strategy:

1. Acquire the first resource.
2. Try to acquire the second resource.
3. If the second resource is unavailable, release the first resource.
4. Retry again.

This sounds reasonable because threads never wait forever.

The problem occurs when both threads perform the exact same actions at the exact same time.

Thread A acquires Resource 1. Thread B acquires Resource 2. Both attempt to acquire the other's resource. Both fail. Both release their resources. Both retry immediately.

The same sequence repeats again and again. Neither thread is blocked. Neither thread crashes. Neither thread completes its work.

The application appears busy, but useful work never gets done.

---

## Why Livelock Is Harder to Detect Than Deadlock

Deadlocks are relatively easy to identify because blocked threads appear in thread dumps and diagnostic tools.

**Livelocks** are different. The threads are continuously running, so monitoring tools show active threads and normal CPU activity.

In some cases, CPU usage may even become unusually high because the threads are constantly retrying. From the outside, the application looks healthy.

Internally, however, no meaningful progress is being made.

**java**

```java
import java.util.concurrent.CyclicBarrier;
import java.util.concurrent.locks.Lock;
import java.util.concurrent.locks.ReentrantLock;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        Lock lock1 = new ReentrantLock();
        Lock lock2 = new ReentrantLock();
        int rounds = 3;
        CyclicBarrier step = new CyclicBarrier(2);
        boolean[] gotA = new boolean[rounds];
        boolean[] gotB = new boolean[rounds];
        Thread a = new Thread(() -> {
            for (int r = 0; r < rounds; r++) {
                gotA[r] = lockstepRound(lock1, lock2, step);
            }
        });
        Thread b = new Thread(() -> {
            for (int r = 0; r < rounds; r++) {
                gotB[r] = lockstepRound(lock2, lock1, step);
            }
        });
        a.start();
        b.start();
        a.join();
        b.join();
        for (int r = 0; r < rounds; r++) {
            System.out.println("Round " + (r + 1) + ": A got Lock 2: " + gotA[r] + ", B got Lock 1: " + gotB[r] + ", both back off");
        }
        System.out.println("The retries stay in lockstep, so nobody makes progress: livelock");

        Thread soloA = new Thread(() -> politeAcquire(lock1, lock2));
        soloA.start();
        soloA.join();
        System.out.println("Thread A alone: work done with both locks");
        Thread soloB = new Thread(() -> politeAcquire(lock2, lock1));
        soloB.start();
        soloB.join();
        System.out.println("Thread B alone: work done with both locks");
    }

    static boolean lockstepRound(Lock myLock, Lock otherLock, CyclicBarrier step) {
        myLock.lock();
        try {
            step.await();
            boolean got = otherLock.tryLock();
            step.await();
            if (got) {
                otherLock.unlock();
            }
            return got;
        } catch (Exception e) {
            throw new RuntimeException(e);
        } finally {
            myLock.unlock();
        }
    }

    // Two threads, each trying not to deadlock by backing off politely,
    // but the backoff is perfectly symmetric, so they fall into lockstep forever

    static void politeAcquire(Lock myLock, Lock otherLock) {

        while (true) {
            myLock.lock();
            if (!otherLock.tryLock()) {              // other lock is taken

                myLock.unlock();                       // back off, release what I have, to be polite

                continue;                              // and try the whole thing again immediately

            }

            try { /* do work with both locks */ return; }
            finally { otherLock.unlock(); myLock.unlock(); }
        }
    }
    // If both threads run this same logic and their timing stays synchronized,
    // each one's "polite" retry collides with the other's, every single time
}

```

**python**

```python
import threading


def lockstep_round(my_lock, other_lock, step):
    my_lock.acquire()
    try:
        step.wait()
        got = other_lock.acquire(blocking=False)
        step.wait()
        if got:
            other_lock.release()
        return got
    finally:
        my_lock.release()


# Two threads, each trying not to deadlock by backing off politely,
# but the backoff is perfectly symmetric, so they fall into lockstep forever

def polite_acquire(my_lock, other_lock):

    while True:
        my_lock.acquire()
        if not other_lock.acquire(blocking=False):   # other lock is taken

            my_lock.release()                          # back off, release what I have, to be polite

            continue                                   # and try the whole thing again immediately

        try:
            return                                     # do work with both locks
        finally:
            other_lock.release()
            my_lock.release()
# If both threads run this same logic and their timing stays synchronized,
# each one's "polite" retry collides with the other's, every single time


def main():
    lock1 = threading.Lock()
    lock2 = threading.Lock()
    rounds = 3
    step = threading.Barrier(2)
    got_a = [False] * rounds
    got_b = [False] * rounds

    def run_a():
        for r in range(rounds):
            got_a[r] = lockstep_round(lock1, lock2, step)

    def run_b():
        for r in range(rounds):
            got_b[r] = lockstep_round(lock2, lock1, step)

    a = threading.Thread(target=run_a)
    b = threading.Thread(target=run_b)
    a.start()
    b.start()
    a.join()
    b.join()
    for r in range(rounds):
        print("Round " + str(r + 1) + ": A got Lock 2: " + str(got_a[r]).lower()
              + ", B got Lock 1: " + str(got_b[r]).lower() + ", both back off")
    print("The retries stay in lockstep, so nobody makes progress: livelock")

    solo_a = threading.Thread(target=polite_acquire, args=(lock1, lock2))
    solo_a.start()
    solo_a.join()
    print("Thread A alone: work done with both locks")
    solo_b = threading.Thread(target=polite_acquire, args=(lock2, lock1))
    solo_b.start()
    solo_b.join()
    print("Thread B alone: work done with both locks")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <condition_variable>
#include <iostream>
#include <mutex>
#include <string>
#include <thread>

class Barrier {
    std::mutex m;
    std::condition_variable cv;
    int count;
    int waiting = 0;
    int generation = 0;

public:
    explicit Barrier(int n) : count(n) {}
    void await() {
        std::unique_lock<std::mutex> lk(m);
        int gen = generation;
        if (++waiting == count) {
            waiting = 0;
            generation++;
            cv.notify_all();
            return;
        }
        cv.wait(lk, [&] { return gen != generation; });
    }
};

bool lockstepRound(std::mutex& myLock, std::mutex& otherLock, Barrier& step) {
    myLock.lock();
    step.await();
    bool got = otherLock.try_lock();
    step.await();
    if (got) {
        otherLock.unlock();
    }
    myLock.unlock();
    return got;
}

// Two threads, each trying not to deadlock by backing off politely,
// but the backoff is perfectly symmetric, so they fall into lockstep forever

void politeAcquire(std::mutex& myLock, std::mutex& otherLock) {

    while (true) {
        myLock.lock();
        if (!otherLock.try_lock()) {             // other lock is taken

            myLock.unlock();                     // back off, release what I have, to be polite

            continue;                            // and try the whole thing again immediately
        }

        /* do work with both locks */
        otherLock.unlock();
        myLock.unlock();
        return;
    }
}
// If both threads run this same logic and their timing stays synchronized,
// each one's "polite" retry collides with the other's, every single time

int main() {
    std::mutex lock1;
    std::mutex lock2;
    const int rounds = 3;
    Barrier step(2);
    bool gotA[rounds];
    bool gotB[rounds];
    std::thread a([&] {
        for (int r = 0; r < rounds; r++) {
            gotA[r] = lockstepRound(lock1, lock2, step);
        }
    });
    std::thread b([&] {
        for (int r = 0; r < rounds; r++) {
            gotB[r] = lockstepRound(lock2, lock1, step);
        }
    });
    a.join();
    b.join();
    for (int r = 0; r < rounds; r++) {
        std::cout << "Round " << (r + 1) << ": A got Lock 2: " << (gotA[r] ? "true" : "false")
                  << ", B got Lock 1: " << (gotB[r] ? "true" : "false") << ", both back off" << std::endl;
    }
    std::cout << "The retries stay in lockstep, so nobody makes progress: livelock" << std::endl;

    std::thread soloA([&] { politeAcquire(lock1, lock2); });
    soloA.join();
    std::cout << "Thread A alone: work done with both locks" << std::endl;
    std::thread soloB([&] { politeAcquire(lock2, lock1); });
    soloB.join();
    std::cout << "Thread B alone: work done with both locks" << std::endl;
    return 0;
}

```

**javascript**

```javascript
// Two threads, each trying not to deadlock by backing off politely —

// but the backoff is perfectly symmetric, so they fall into lockstep forever

void politeAcquire(Lock myLock, Lock otherLock) {

    while (true) {
        myLock.lock();
        if (!otherLock.tryLock()) {              // other lock is taken

            myLock.unlock();                       // back off — release what I have, to 
be polite

            continue;                              // and try the whole thing again 
immediately

        }

        try { /* do work with both locks */ return; }
        finally { otherLock.unlock(); myLock.unlock(); }
    }
}
// If both threads run this same logic and their timing stays synchronized,
// each one's "polite" retry collides with the other's, every single time
```

**csharp**

```csharp
using System;
using System.Threading;

public class Program
{
    public static void Main(string[] args)
    {
        object lock1 = new object();
        object lock2 = new object();
        int rounds = 3;
        Barrier step = new Barrier(2);
        bool[] gotA = new bool[rounds];
        bool[] gotB = new bool[rounds];
        Thread a = new Thread(() =>
        {
            for (int r = 0; r < rounds; r++)
            {
                gotA[r] = LockstepRound(lock1, lock2, step);
            }
        });
        Thread b = new Thread(() =>
        {
            for (int r = 0; r < rounds; r++)
            {
                gotB[r] = LockstepRound(lock2, lock1, step);
            }
        });
        a.Start();
        b.Start();
        a.Join();
        b.Join();
        for (int r = 0; r < rounds; r++)
        {
            Console.WriteLine("Round " + (r + 1) + ": A got Lock 2: " + (gotA[r] ? "true" : "false")
                + ", B got Lock 1: " + (gotB[r] ? "true" : "false") + ", both back off");
        }
        Console.WriteLine("The retries stay in lockstep, so nobody makes progress: livelock");

        Thread soloA = new Thread(() => PoliteAcquire(lock1, lock2));
        soloA.Start();
        soloA.Join();
        Console.WriteLine("Thread A alone: work done with both locks");
        Thread soloB = new Thread(() => PoliteAcquire(lock2, lock1));
        soloB.Start();
        soloB.Join();
        Console.WriteLine("Thread B alone: work done with both locks");
    }

    static bool LockstepRound(object myLock, object otherLock, Barrier step)
    {
        Monitor.Enter(myLock);
        try
        {
            step.SignalAndWait();
            bool got = Monitor.TryEnter(otherLock);
            step.SignalAndWait();
            if (got)
            {
                Monitor.Exit(otherLock);
            }
            return got;
        }
        finally
        {
            Monitor.Exit(myLock);
        }
    }

    // Two threads, each trying not to deadlock by backing off politely,
    // but the backoff is perfectly symmetric, so they fall into lockstep forever

    static void PoliteAcquire(object myLock, object otherLock)
    {

        while (true)
        {
            Monitor.Enter(myLock);
            if (!Monitor.TryEnter(otherLock))          // other lock is taken
            {

                Monitor.Exit(myLock);                  // back off, release what I have, to be polite

                continue;                              // and try the whole thing again immediately

            }

            try { /* do work with both locks */ return; }
            finally { Monitor.Exit(otherLock); Monitor.Exit(myLock); }
        }
    }
    // If both threads run this same logic and their timing stays synchronized,
    // each one's "polite" retry collides with the other's, every single time
}

```

**go**

```go
package main

import (
	"fmt"
	"sync"
)

type Lock struct {
	ch chan struct{}
}

func NewLock() *Lock {
	return &Lock{ch: make(chan struct{}, 1)}
}

func (l *Lock) Lock() {
	l.ch <- struct{}{}
}

func (l *Lock) TryLock() bool {
	select {
	case l.ch <- struct{}{}:
		return true
	default:
		return false
	}
}

func (l *Lock) Unlock() {
	<-l.ch
}

type Barrier struct {
	mu         sync.Mutex
	cond       *sync.Cond
	count      int
	waiting    int
	generation int
}

func NewBarrier(n int) *Barrier {
	b := &Barrier{count: n}
	b.cond = sync.NewCond(&b.mu)
	return b
}

func (b *Barrier) Await() {
	b.mu.Lock()
	defer b.mu.Unlock()
	gen := b.generation
	b.waiting++
	if b.waiting == b.count {
		b.waiting = 0
		b.generation++
		b.cond.Broadcast()
		return
	}
	for gen == b.generation {
		b.cond.Wait()
	}
}

func lockstepRound(myLock, otherLock *Lock, step *Barrier) bool {
	myLock.Lock()
	step.Await()
	got := otherLock.TryLock()
	step.Await()
	if got {
		otherLock.Unlock()
	}
	myLock.Unlock()
	return got
}

// Two threads, each trying not to deadlock by backing off politely,
// but the backoff is perfectly symmetric, so they fall into lockstep forever

func politeAcquire(myLock, otherLock *Lock) {

	for {
		myLock.Lock()
		if !otherLock.TryLock() { // other lock is taken

			myLock.Unlock() // back off, release what I have, to be polite

			continue // and try the whole thing again immediately
		}

		/* do work with both locks */
		otherLock.Unlock()
		myLock.Unlock()
		return
	}
}

// If both threads run this same logic and their timing stays synchronized,
// each one's "polite" retry collides with the other's, every single time

func main() {
	lock1 := NewLock()
	lock2 := NewLock()
	rounds := 3
	step := NewBarrier(2)
	gotA := make([]bool, rounds)
	gotB := make([]bool, rounds)
	var wg sync.WaitGroup
	wg.Add(2)
	go func() {
		defer wg.Done()
		for r := 0; r < rounds; r++ {
			gotA[r] = lockstepRound(lock1, lock2, step)
		}
	}()
	go func() {
		defer wg.Done()
		for r := 0; r < rounds; r++ {
			gotB[r] = lockstepRound(lock2, lock1, step)
		}
	}()
	wg.Wait()
	for r := 0; r < rounds; r++ {
		fmt.Printf("Round %d: A got Lock 2: %t, B got Lock 1: %t, both back off\n", r+1, gotA[r], gotB[r])
	}
	fmt.Println("The retries stay in lockstep, so nobody makes progress: livelock")

	done := make(chan struct{})
	go func() {
		politeAcquire(lock1, lock2)
		close(done)
	}()
	<-done
	fmt.Println("Thread A alone: work done with both locks")
	done = make(chan struct{})
	go func() {
		politeAcquire(lock2, lock1)
		close(done)
	}()
	<-done
	fmt.Println("Thread B alone: work done with both locks")
}

```

If two threads execute this same logic simultaneously, they can repeatedly acquire one lock, fail to acquire the second, release everything, and retry in perfect synchronization.

As a result, both threads remain active forever without completing their work.

---

### Preventing Livelock

**Add Randomized Backoff: **The most effective solution is to wait for a small random amount of time before retrying. Instead of immediately trying again, each thread pauses for a slightly different duration.

This breaks the synchronization that causes both threads to collide repeatedly.

**java**

```java
import java.util.concurrent.ThreadLocalRandom;
import java.util.concurrent.locks.Lock;
import java.util.concurrent.locks.ReentrantLock;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        Lock lock1 = new ReentrantLock();
        Lock lock2 = new ReentrantLock();
        Thread a = new Thread(() -> politeAcquire(lock1, lock2));
        Thread b = new Thread(() -> politeAcquire(lock2, lock1));
        a.start();
        b.start();
        a.join();
        b.join();
        System.out.println("Thread A finished its work");
        System.out.println("Thread B finished its work");
        System.out.println("Random backoff broke the lockstep, so both threads made progress");
    }

    static void politeAcquire(Lock myLock, Lock otherLock) {
        while (true) {
            myLock.lock();
            if (!otherLock.tryLock()) {
                myLock.unlock();
                try {
                    Thread.sleep(ThreadLocalRandom.current()
                            .nextInt(10, 100));
                } catch (InterruptedException e) {
                    Thread.currentThread().interrupt();
                    return;
                }
                continue;
            }
            try {
                return;
            } finally {
                otherLock.unlock();
                myLock.unlock();
            }
        }
    }
}

```

**python**

```python
import random
import threading
import time


def polite_acquire(my_lock, other_lock):
    while True:
        my_lock.acquire()
        if not other_lock.acquire(blocking=False):
            my_lock.release()
            time.sleep(random.randint(10, 99) / 1000)
            continue
        try:
            return
        finally:
            other_lock.release()
            my_lock.release()


def main():
    lock1 = threading.Lock()
    lock2 = threading.Lock()
    a = threading.Thread(target=polite_acquire, args=(lock1, lock2))
    b = threading.Thread(target=polite_acquire, args=(lock2, lock1))
    a.start()
    b.start()
    a.join()
    b.join()
    print("Thread A finished its work")
    print("Thread B finished its work")
    print("Random backoff broke the lockstep, so both threads made progress")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <chrono>
#include <iostream>
#include <mutex>
#include <random>
#include <thread>

void politeAcquire(std::mutex& myLock, std::mutex& otherLock) {
    thread_local std::mt19937 rng(std::random_device{}());
    while (true) {
        myLock.lock();
        if (!otherLock.try_lock()) {
            myLock.unlock();
            std::this_thread::sleep_for(std::chrono::milliseconds(
                    std::uniform_int_distribution<int>(10, 99)(rng)));
            continue;
        }
        otherLock.unlock();
        myLock.unlock();
        return;
    }
}

int main() {
    std::mutex lock1;
    std::mutex lock2;
    std::thread a([&] { politeAcquire(lock1, lock2); });
    std::thread b([&] { politeAcquire(lock2, lock1); });
    a.join();
    b.join();
    std::cout << "Thread A finished its work" << std::endl;
    std::cout << "Thread B finished its work" << std::endl;
    std::cout << "Random backoff broke the lockstep, so both threads made progress" << std::endl;
    return 0;
}

```

**javascript**

```javascript
Thread.sleep(ThreadLocalRandom.current()
        .nextInt(10, 100));
```

**csharp**

```csharp
using System;
using System.Threading;

public class Program
{
    private static readonly Random random = new Random();
    private static readonly object randomLock = new object();

    public static void Main(string[] args)
    {
        object lock1 = new object();
        object lock2 = new object();
        Thread a = new Thread(() => PoliteAcquire(lock1, lock2));
        Thread b = new Thread(() => PoliteAcquire(lock2, lock1));
        a.Start();
        b.Start();
        a.Join();
        b.Join();
        Console.WriteLine("Thread A finished its work");
        Console.WriteLine("Thread B finished its work");
        Console.WriteLine("Random backoff broke the lockstep, so both threads made progress");
    }

    static int NextDelay(int min, int max)
    {
        lock (randomLock)
        {
            return random.Next(min, max);
        }
    }

    static void PoliteAcquire(object myLock, object otherLock)
    {
        while (true)
        {
            Monitor.Enter(myLock);
            if (!Monitor.TryEnter(otherLock))
            {
                Monitor.Exit(myLock);
                Thread.Sleep(NextDelay(10, 100));
                continue;
            }
            try
            {
                return;
            }
            finally
            {
                Monitor.Exit(otherLock);
                Monitor.Exit(myLock);
            }
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math/rand"
	"sync"
	"time"
)

type Lock struct {
	ch chan struct{}
}

func NewLock() *Lock {
	return &Lock{ch: make(chan struct{}, 1)}
}

func (l *Lock) Lock() {
	l.ch <- struct{}{}
}

func (l *Lock) TryLock() bool {
	select {
	case l.ch <- struct{}{}:
		return true
	default:
		return false
	}
}

func (l *Lock) Unlock() {
	<-l.ch
}

func politeAcquire(myLock, otherLock *Lock) {
	for {
		myLock.Lock()
		if !otherLock.TryLock() {
			myLock.Unlock()
			time.Sleep(time.Duration(10+rand.Intn(90)) * time.Millisecond)
			continue
		}
		otherLock.Unlock()
		myLock.Unlock()
		return
	}
}

func main() {
	rand.Seed(time.Now().UnixNano())
	lock1 := NewLock()
	lock2 := NewLock()
	var wg sync.WaitGroup
	wg.Add(2)
	go func() {
		defer wg.Done()
		politeAcquire(lock1, lock2)
	}()
	go func() {
		defer wg.Done()
		politeAcquire(lock2, lock1)
	}()
	wg.Wait()
	fmt.Println("Thread A finished its work")
	fmt.Println("Thread B finished its work")
	fmt.Println("Random backoff broke the lockstep, so both threads made progress")
}

```

Once the retries become slightly different, one thread eventually succeeds and the livelock disappears.

---

**Introduce Asymmetry: **Livelocks often occur because both threads behave identically. A simple fix is to make one thread behave differently.

For example:

- Thread A always retries immediately.
- Thread B always waits before retrying.

Because the behavior is no longer perfectly symmetric, the endless retry cycle is broken.

---

**Limit Retry Attempts: **Instead of retrying forever, set a maximum number of attempts. If the retry limit is reached, switch to a different strategy such as:

- Blocking until the resource becomes available.
- Acquiring locks in a fixed order.
- Reporting an error.

This converts an infinite retry loop into a bounded and recoverable situation.

> **Note**
> 
> Key Takeaway
> In a **deadlock**, threads are blocked and waiting forever.
> 
> In a **livelock**, threads are actively running but continuously undo each other's progress.
> 
> The system looks busy, CPU usage remains high, and yet no useful work is completed.
> 
> That is what makes livelock one of the most deceptive concurrency bugs.

---

## 4. Starvation

Starvation occurs when a thread waits indefinitely for a resource because other threads continuously receive access before it does.

- Unlike a deadlock, there is no dependency cycle.
- Unlike a livelock, threads are not repeatedly interfering with one another.

The problem is simply that one thread keeps getting skipped while other threads continue to make progress.

The resource becomes available again and again, but every time it does, some other thread gets it first.

As a result, the starved thread may wait forever even though the system itself is running normally.

---

### How Starvation Happens

Starvation is usually caused by an unfair scheduling or locking policy.

Imagine a shared resource that becomes free repeatedly. Several high-priority threads are waiting for it, along with one low-priority thread. Whenever the resource becomes available, the scheduler always chooses one of the high-priority threads first.

The high-priority threads continue making progress. The low-priority thread continues waiting.

Eventually, the low-priority thread may never get a chance to run at all. The system is healthy. The resource is available. Work is being completed.

Yet one unlucky thread is permanently ignored.

---

### Common Causes of Starvation

**Unfair Locks: **Some lock implementations favor recently arrived threads over threads that have been waiting longer. A thread that has already waited for a long time can be repeatedly overtaken by newer arrivals.

**Priority-Based Scheduling: **Operating systems and thread schedulers often prefer higher-priority threads. If high-priority threads continuously arrive, low-priority threads may never get CPU time.

**Resource Contention: **When many threads compete for a limited resource, an unfair allocation strategy can cause certain threads to wait indefinitely while others repeatedly succeed.

---

### Example

The following simplified lock implementation uses a Last-In-First-Out (LIFO) strategy.

Newly arrived threads are placed at the front of the queue and get served first.

**java**

```java
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Deque;
import java.util.List;
import java.util.concurrent.locks.ReentrantLock;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        String[] names = {"Old-Waiter", "Newcomer-1", "Newcomer-2"};

        UnfairLock unfairLock = new UnfairLock();
        for (String name : names) {
            Thread t = new Thread(unfairLock::lock, name);
            t.start();
            t.join();
        }
        List<String> unfairOrder = new ArrayList<>();
        for (Thread t : unfairLock.waitQueue) {
            unfairOrder.add(t.getName());
        }
        System.out.println("Unfair lock serves: " + String.join(", ", unfairOrder));
        System.out.println(names[0] + " is overtaken by every newcomer: starvation");

        // The fix: use a fair lock, which serves threads in arrival order (FIFO)

        ReentrantLock fairLock = new ReentrantLock(true);  // true = fairness enabled

        // with fairness on, the longest-waiting thread is always served next

        List<String> fairOrder = new ArrayList<>();
        List<Thread> waiters = new ArrayList<>();
        fairLock.lock();
        for (int i = 0; i < names.length; i++) {
            String name = names[i];
            Thread t = new Thread(() -> {
                fairLock.lock();
                try {
                    fairOrder.add(name);
                } finally {
                    fairLock.unlock();
                }
            }, name);
            t.start();
            while (fairLock.getQueueLength() < i + 1) {
                Thread.sleep(1);
            }
            waiters.add(t);
        }
        fairLock.unlock();
        for (Thread t : waiters) {
            t.join();
        }
        System.out.println("Fair lock serves: " + String.join(", ", fairOrder));
    }
}

// A naive lock implementation that always wakes the most recently waiting
// thread (last-in-first-out) instead of the longest-waiting one, a thread
// that has been waiting a long time can be perpetually overtaken by newcomers

class UnfairLock {

    Deque<Thread> waitQueue = new ArrayDeque<>();

    void lock() {

        waitQueue.addFirst(Thread.currentThread());   // added to the FRONT
        // whoever arrives next also goes to the front and gets served first,
        // the thread at the back can starve indefinitely under steady arrivals
    }
}

```

**python**

```python
import threading
import time
from collections import deque


# A naive lock implementation that always wakes the most recently waiting
# thread (last-in-first-out) instead of the longest-waiting one, a thread
# that has been waiting a long time can be perpetually overtaken by newcomers

class UnfairLock:

    def __init__(self):
        self.wait_queue = deque()

    def lock(self):

        self.wait_queue.appendleft(threading.current_thread())   # added to the FRONT
        # whoever arrives next also goes to the front and gets served first,
        # the thread at the back can starve indefinitely under steady arrivals


# The fix: use a fair lock, which serves threads in arrival order (FIFO)

class FairLock:

    def __init__(self):
        self._cond = threading.Condition()
        self._next_ticket = 0
        self._now_serving = 0

    def lock(self):
        with self._cond:
            my_ticket = self._next_ticket
            self._next_ticket += 1
            while self._now_serving != my_ticket:
                self._cond.wait()

    def unlock(self):
        with self._cond:
            self._now_serving += 1
            self._cond.notify_all()

    def get_queue_length(self):
        with self._cond:
            if self._next_ticket > self._now_serving:
                return self._next_ticket - self._now_serving - 1
            return 0

# with fairness on, the longest-waiting thread is always served next


def main():
    names = ["Old-Waiter", "Newcomer-1", "Newcomer-2"]

    unfair_lock = UnfairLock()
    for name in names:
        t = threading.Thread(target=unfair_lock.lock, name=name)
        t.start()
        t.join()
    unfair_order = [t.name for t in unfair_lock.wait_queue]
    print("Unfair lock serves: " + ", ".join(unfair_order))
    print(names[0] + " is overtaken by every newcomer: starvation")

    fair_lock = FairLock()
    fair_order = []
    waiters = []

    def worker(name):
        fair_lock.lock()
        try:
            fair_order.append(name)
        finally:
            fair_lock.unlock()

    fair_lock.lock()
    for i, name in enumerate(names):
        t = threading.Thread(target=worker, args=(name,), name=name)
        t.start()
        while fair_lock.get_queue_length() < i + 1:
            time.sleep(0.001)
        waiters.append(t)
    fair_lock.unlock()
    for t in waiters:
        t.join()
    print("Fair lock serves: " + ", ".join(fair_order))


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <atomic>
#include <deque>
#include <future>
#include <iostream>
#include <map>
#include <string>
#include <thread>
#include <vector>

// A naive lock implementation that always wakes the most recently waiting
// thread (last in first out) instead of the longest waiting one, a thread
// that has been waiting a long time can be perpetually overtaken by newcomers

class UnfairLock {
public:
    std::deque<std::thread::id> waitQueue;

    void lock() {
        waitQueue.push_front(std::this_thread::get_id());   // added to the FRONT
        // whoever arrives next also goes to the front and gets served first,
        // the thread at the back can starve indefinitely under steady arrivals
    }
};

// The fix: hand out tickets and serve them in arrival order (FIFO)

class FairLock {
    std::atomic<unsigned> nextTicket{0};
    std::atomic<unsigned> nowServing{0};

public:
    void lock() {
        const unsigned myTicket = nextTicket.fetch_add(1);
        while (nowServing.load(std::memory_order_acquire) != myTicket) {
            std::this_thread::yield();
        }
    }
    void unlock() { nowServing.fetch_add(1, std::memory_order_release); }
    unsigned getQueueLength() const {
        unsigned issued = nextTicket.load();
        unsigned served = nowServing.load();
        return issued > served ? issued - served - 1 : 0;
    }
};

// with a ticket lock, the longest waiting thread is always served next

int main() {
    std::vector<std::string> names = {"Old-Waiter", "Newcomer-1", "Newcomer-2"};

    UnfairLock unfairLock;
    std::map<std::thread::id, std::string> threadNames;
    std::promise<void> release;
    std::shared_future<void> released = release.get_future().share();
    std::vector<std::thread> arrivals;
    for (const std::string& name : names) {
        std::promise<void> queued;
        std::future<void> isQueued = queued.get_future();
        arrivals.emplace_back([&unfairLock, queued = std::move(queued), released]() mutable {
            unfairLock.lock();
            queued.set_value();
            released.wait();
        });
        threadNames[arrivals.back().get_id()] = name;
        isQueued.wait();
    }
    release.set_value();
    for (std::thread& t : arrivals) {
        t.join();
    }
    std::cout << "Unfair lock serves: ";
    for (size_t i = 0; i < unfairLock.waitQueue.size(); i++) {
        std::cout << (i ? ", " : "") << threadNames[unfairLock.waitQueue[i]];
    }
    std::cout << std::endl;
    std::cout << names[0] << " is overtaken by every newcomer: starvation" << std::endl;

    FairLock fairLock;
    std::vector<std::string> fairOrder;
    std::vector<std::thread> waiters;
    fairLock.lock();
    for (size_t i = 0; i < names.size(); i++) {
        std::string name = names[i];
        waiters.emplace_back([&fairLock, &fairOrder, name] {
            fairLock.lock();
            fairOrder.push_back(name);
            fairLock.unlock();
        });
        while (fairLock.getQueueLength() < i + 1) {
            std::this_thread::yield();
        }
    }
    fairLock.unlock();
    for (std::thread& t : waiters) {
        t.join();
    }
    std::cout << "Fair lock serves: ";
    for (size_t i = 0; i < fairOrder.size(); i++) {
        std::cout << (i ? ", " : "") << fairOrder[i];
    }
    std::cout << std::endl;
    return 0;
}

```

**javascript**

```javascript
// A naive lock implementation that always wakes the most recently waiting
// thread (last-in-first-out) instead of the longest-waiting one — a thread
// that has been waiting a long time can be perpetually overtaken by newcomers

class UnfairLock {

    Deque<Thread> waitQueue = new ArrayDeque<>();

    void lock() {

        waitQueue.addFirst(Thread.currentThread());   // added to the FRONT
        // whoever arrives next also goes to the front and gets served first —
        // the thread at the back can starve indefinitely under steady arrivals
    }
}

// The fix: use a fair lock, which serves threads in arrival order (FIFO)

import java.util.concurrent.locks.ReentrantLock;

ReentrantLock fairLock = new ReentrantLock(true);  // true = fairness enabled

// with fairness on, the longest-waiting thread is always served next
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;

public class Program
{
    public static void Main(string[] args)
    {
        string[] names = { "Old-Waiter", "Newcomer-1", "Newcomer-2" };

        UnfairLock unfairLock = new UnfairLock();
        foreach (string name in names)
        {
            Thread t = new Thread(unfairLock.Lock);
            t.Name = name;
            t.Start();
            t.Join();
        }
        List<string> unfairOrder = unfairLock.WaitQueue.Select(t => t.Name).ToList();
        Console.WriteLine("Unfair lock serves: " + string.Join(", ", unfairOrder));
        Console.WriteLine(names[0] + " is overtaken by every newcomer: starvation");

        FairLock fairLock = new FairLock();
        List<string> fairOrder = new List<string>();
        List<Thread> waiters = new List<Thread>();
        fairLock.Lock();
        for (int i = 0; i < names.Length; i++)
        {
            string name = names[i];
            Thread t = new Thread(() =>
            {
                fairLock.Lock();
                try
                {
                    fairOrder.Add(name);
                }
                finally
                {
                    fairLock.Unlock();
                }
            });
            t.Name = name;
            t.Start();
            while (fairLock.GetQueueLength() < i + 1)
            {
                Thread.Sleep(1);
            }
            waiters.Add(t);
        }
        fairLock.Unlock();
        foreach (Thread t in waiters)
        {
            t.Join();
        }
        Console.WriteLine("Fair lock serves: " + string.Join(", ", fairOrder));
    }
}

// A naive lock implementation that always wakes the most recently waiting
// thread (last-in-first-out) instead of the longest-waiting one, a thread
// that has been waiting a long time can be perpetually overtaken by newcomers

class UnfairLock
{
    public LinkedList<Thread> WaitQueue = new LinkedList<Thread>();

    public void Lock()
    {

        WaitQueue.AddFirst(Thread.CurrentThread);   // added to the FRONT
        // whoever arrives next also goes to the front and gets served first,
        // the thread at the back can starve indefinitely under steady arrivals
    }
}

// The fix: use a fair lock, which serves threads in arrival order (FIFO)

class FairLock
{
    private readonly object gate = new object();
    private int nextTicket = 0;
    private int nowServing = 0;

    public void Lock()
    {
        lock (gate)
        {
            int myTicket = nextTicket;
            nextTicket++;
            while (nowServing != myTicket)
            {
                Monitor.Wait(gate);
            }
        }
    }

    public void Unlock()
    {
        lock (gate)
        {
            nowServing++;
            Monitor.PulseAll(gate);
        }
    }

    public int GetQueueLength()
    {
        lock (gate)
        {
            return nextTicket > nowServing ? nextTicket - nowServing - 1 : 0;
        }
    }
}

// with fairness on, the longest-waiting thread is always served next

```

**go**

```go
package main

import (
	"fmt"
	"strings"
	"sync"
	"time"
)

// A naive lock implementation that always wakes the most recently waiting
// thread (last-in-first-out) instead of the longest-waiting one, a thread
// that has been waiting a long time can be perpetually overtaken by newcomers

type UnfairLock struct {
	waitQueue []string
}

func (u *UnfairLock) Lock(name string) {
	u.waitQueue = append([]string{name}, u.waitQueue...) // added to the FRONT
	// whoever arrives next also goes to the front and gets served first,
	// the thread at the back can starve indefinitely under steady arrivals
}

// The fix: use a fair lock, which serves threads in arrival order (FIFO)

type FairLock struct {
	mu         sync.Mutex
	cond       *sync.Cond
	nextTicket int
	nowServing int
}

func NewFairLock() *FairLock {
	f := &FairLock{}
	f.cond = sync.NewCond(&f.mu)
	return f
}

func (f *FairLock) Lock() {
	f.mu.Lock()
	defer f.mu.Unlock()
	myTicket := f.nextTicket
	f.nextTicket++
	for f.nowServing != myTicket {
		f.cond.Wait()
	}
}

func (f *FairLock) Unlock() {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.nowServing++
	f.cond.Broadcast()
}

func (f *FairLock) GetQueueLength() int {
	f.mu.Lock()
	defer f.mu.Unlock()
	if f.nextTicket > f.nowServing {
		return f.nextTicket - f.nowServing - 1
	}
	return 0
}

// with fairness on, the longest-waiting thread is always served next

func main() {
	names := []string{"Old-Waiter", "Newcomer-1", "Newcomer-2"}

	unfairLock := &UnfairLock{}
	for _, name := range names {
		done := make(chan struct{})
		go func(n string) {
			unfairLock.Lock(n)
			close(done)
		}(name)
		<-done
	}
	fmt.Println("Unfair lock serves: " + strings.Join(unfairLock.waitQueue, ", "))
	fmt.Println(names[0] + " is overtaken by every newcomer: starvation")

	fairLock := NewFairLock()
	var fairOrder []string
	var wg sync.WaitGroup
	fairLock.Lock()
	for i, name := range names {
		wg.Add(1)
		go func(n string) {
			defer wg.Done()
			fairLock.Lock()
			fairOrder = append(fairOrder, n)
			fairLock.Unlock()
		}(name)
		for fairLock.GetQueueLength() < i+1 {
			time.Sleep(time.Millisecond)
		}
	}
	fairLock.Unlock()
	wg.Wait()
	fmt.Println("Fair lock serves: " + strings.Join(fairOrder, ", "))
}

```

If new threads continue arriving, a thread at the back of the queue can be overtaken indefinitely.

This is starvation.

---

### Fair Lock Solution

A fair lock serves threads in the order they arrived.

The longest-waiting thread is always given the next opportunity to acquire the lock.

Java provides fairness support directly through `ReentrantLock`.

**java**

```java
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.locks.ReentrantLock;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        ReentrantLock fairLock =
                new ReentrantLock(true);

        System.out.println("Fairness enabled: " + fairLock.isFair());
        String[] names = {"Old-Waiter", "Newcomer-1", "Newcomer-2"};
        List<String> order = new ArrayList<>();
        List<Thread> waiters = new ArrayList<>();
        fairLock.lock();
        for (int i = 0; i < names.length; i++) {
            String name = names[i];
            Thread t = new Thread(() -> {
                fairLock.lock();
                try {
                    order.add(name);
                } finally {
                    fairLock.unlock();
                }
            });
            t.start();
            while (fairLock.getQueueLength() < i + 1) {
                Thread.sleep(1);
            }
            waiters.add(t);
        }
        fairLock.unlock();
        for (Thread t : waiters) {
            t.join();
        }
        System.out.println("Served in arrival order: " + String.join(", ", order));
    }
}

```

**python**

```python
import threading
import time


class FairLock:

    def __init__(self):
        self._cond = threading.Condition()
        self._next_ticket = 0
        self._now_serving = 0

    def lock(self):
        with self._cond:
            my_ticket = self._next_ticket
            self._next_ticket += 1
            while self._now_serving != my_ticket:
                self._cond.wait()

    def unlock(self):
        with self._cond:
            self._now_serving += 1
            self._cond.notify_all()

    def is_fair(self):
        return True

    def get_queue_length(self):
        with self._cond:
            if self._next_ticket > self._now_serving:
                return self._next_ticket - self._now_serving - 1
            return 0


def main():
    fair_lock = FairLock()

    print("Fairness enabled: " + str(fair_lock.is_fair()).lower())
    names = ["Old-Waiter", "Newcomer-1", "Newcomer-2"]
    order = []
    waiters = []

    def worker(name):
        fair_lock.lock()
        try:
            order.append(name)
        finally:
            fair_lock.unlock()

    fair_lock.lock()
    for i, name in enumerate(names):
        t = threading.Thread(target=worker, args=(name,))
        t.start()
        while fair_lock.get_queue_length() < i + 1:
            time.sleep(0.001)
        waiters.append(t)
    fair_lock.unlock()
    for t in waiters:
        t.join()
    print("Served in arrival order: " + ", ".join(order))


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <atomic>
#include <iostream>
#include <string>
#include <thread>
#include <vector>

class FairLock {                       // ticket lock: FIFO by construction
    std::atomic<unsigned> nextTicket{0};
    std::atomic<unsigned> nowServing{0};
public:
    void lock() {
        const unsigned myTicket = nextTicket.fetch_add(1);
        while (nowServing.load(std::memory_order_acquire) != myTicket)
            std::this_thread::yield();
    }
    void unlock() { nowServing.fetch_add(1, std::memory_order_release); }
    bool isFair() const { return true; }
    unsigned getQueueLength() const {
        unsigned issued = nextTicket.load();
        unsigned served = nowServing.load();
        return issued > served ? issued - served - 1 : 0;
    }
};

FairLock fairLock;

int main() {
    std::cout << "Fairness enabled: " << (fairLock.isFair() ? "true" : "false") << std::endl;
    std::vector<std::string> names = {"Old-Waiter", "Newcomer-1", "Newcomer-2"};
    std::vector<std::string> order;
    std::vector<std::thread> waiters;
    fairLock.lock();
    for (size_t i = 0; i < names.size(); i++) {
        std::string name = names[i];
        waiters.emplace_back([&order, name] {
            fairLock.lock();
            order.push_back(name);
            fairLock.unlock();
        });
        while (fairLock.getQueueLength() < i + 1) {
            std::this_thread::yield();
        }
    }
    fairLock.unlock();
    for (std::thread& t : waiters) {
        t.join();
    }
    std::cout << "Served in arrival order: ";
    for (size_t i = 0; i < order.size(); i++) {
        std::cout << (i ? ", " : "") << order[i];
    }
    std::cout << std::endl;
    return 0;
}

```

**javascript**

```javascript
import java.util.concurrent.locks.ReentrantLock;

ReentrantLock fairLock =
        new ReentrantLock(true);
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
        FairLock fairLock =
                new FairLock();

        Console.WriteLine("Fairness enabled: " + (fairLock.IsFair() ? "true" : "false"));
        string[] names = { "Old-Waiter", "Newcomer-1", "Newcomer-2" };
        List<string> order = new List<string>();
        List<Thread> waiters = new List<Thread>();
        fairLock.Lock();
        for (int i = 0; i < names.Length; i++)
        {
            string name = names[i];
            Thread t = new Thread(() =>
            {
                fairLock.Lock();
                try
                {
                    order.Add(name);
                }
                finally
                {
                    fairLock.Unlock();
                }
            });
            t.Start();
            while (fairLock.GetQueueLength() < i + 1)
            {
                Thread.Sleep(1);
            }
            waiters.Add(t);
        }
        fairLock.Unlock();
        foreach (Thread t in waiters)
        {
            t.Join();
        }
        Console.WriteLine("Served in arrival order: " + string.Join(", ", order));
    }
}

class FairLock
{
    private readonly object gate = new object();
    private int nextTicket = 0;
    private int nowServing = 0;

    public void Lock()
    {
        lock (gate)
        {
            int myTicket = nextTicket;
            nextTicket++;
            while (nowServing != myTicket)
            {
                Monitor.Wait(gate);
            }
        }
    }

    public void Unlock()
    {
        lock (gate)
        {
            nowServing++;
            Monitor.PulseAll(gate);
        }
    }

    public bool IsFair()
    {
        return true;
    }

    public int GetQueueLength()
    {
        lock (gate)
        {
            return nextTicket > nowServing ? nextTicket - nowServing - 1 : 0;
        }
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
	"sync"
	"time"
)

type FairLock struct {
	mu         sync.Mutex
	cond       *sync.Cond
	nextTicket int
	nowServing int
}

func NewFairLock() *FairLock {
	f := &FairLock{}
	f.cond = sync.NewCond(&f.mu)
	return f
}

func (f *FairLock) Lock() {
	f.mu.Lock()
	defer f.mu.Unlock()
	myTicket := f.nextTicket
	f.nextTicket++
	for f.nowServing != myTicket {
		f.cond.Wait()
	}
}

func (f *FairLock) Unlock() {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.nowServing++
	f.cond.Broadcast()
}

func (f *FairLock) IsFair() bool {
	return true
}

func (f *FairLock) GetQueueLength() int {
	f.mu.Lock()
	defer f.mu.Unlock()
	if f.nextTicket > f.nowServing {
		return f.nextTicket - f.nowServing - 1
	}
	return 0
}

func main() {
	fairLock := NewFairLock()

	fmt.Printf("Fairness enabled: %t\n", fairLock.IsFair())
	names := []string{"Old-Waiter", "Newcomer-1", "Newcomer-2"}
	var order []string
	var wg sync.WaitGroup
	fairLock.Lock()
	for i, name := range names {
		wg.Add(1)
		go func(n string) {
			defer wg.Done()
			fairLock.Lock()
			order = append(order, n)
			fairLock.Unlock()
		}(name)
		for fairLock.GetQueueLength() < i+1 {
			time.Sleep(time.Millisecond)
		}
	}
	fairLock.Unlock()
	wg.Wait()
	fmt.Println("Served in arrival order: " + strings.Join(order, ", "))
}

```

Passing `true` enables fairness.

With fairness enabled, threads are served in FIFO order, making starvation much less likely.

---

### Preventing Starvation

**Use Fair Locks: **A fair lock serves waiting threads in arrival order. Since the longest-waiting thread is always chosen next, a thread cannot be skipped forever.

**Use Aging: **In priority-based systems, a thread's priority can gradually increase the longer it waits. Eventually, even a low-priority thread becomes important enough to be selected. This technique is known as aging**.

**Avoid Unnecessary Priorities: **Many systems do not actually require strict priority scheduling.

In such cases, a simple FIFO queue is often a better choice because it naturally distributes opportunities fairly among waiting threads.

---

## 5. Comparing all three side by side

![ChatGPT Image Jun 18, 2026 at 05_56_08 PM.png](../images/deadlock-livelock-starvation/inline-3.png)

---

## 6. Common mistakes

****

**Mistake 1: Relying Only on Testing: **A deadlock may never appear during testing but still occur in production. Prevention should rely on proper lock ordering, not just extensive testing.

**Mistake 2: Confusing Livelock with High CPU Usage: **In a livelock, threads are actively running but making no real progress. High CPU usage combined with no completed work is a common warning sign.

**Mistake 3: Retrying Without Random Delays: **If multiple threads retry at the same time using the same delay, they can repeatedly collide and create a livelock. Adding random jitter helps avoid this.

**Mistake 4: Assuming Thread-Safe Means Fair: **A lock may prevent data corruption but still allow some threads to wait much longer than others. Thread safety and fairness are separate concepts.

---

## 7. Quick reference

- Deadlock: **Threads frozen in a circular wait, each holding what the other needs. Fix: consistent lock ordering.
- Livelock: **Threads actively running but undoing each other's progress via synchronized backoff. Fix: randomized retry delay.
- Starvation: **One thread indefinitely denied a resource while others are served normally. Fix: fair (FIFO) locks or priority aging.
- The four deadlock conditions: **Mutual exclusion, hold and wait, no preemption, circular wait break any one and deadlock becomes impossible.
- Detecting livelock: **Look for high, steady CPU usage paired with zero forward progress on actual work not just high CPU alone.
- Correctness vs fairness: **A lock can be perfectly correct (no data corruption) and still be unfair (a specific thread can starve). They are separate guarantees.
