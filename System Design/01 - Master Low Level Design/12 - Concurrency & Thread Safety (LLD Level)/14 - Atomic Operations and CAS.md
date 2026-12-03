# Atomic Operations and CAS

*Master Low Level Design › Concurrency & Thread Safety (LLD Level)*

Source: https://algorithmxlr8.io/lld/atomic-operations-and-cas

A bus ticket booking service in Jhansi sells seats for overnight buses to Delhi and Bhopal. Each bus has a counter of seats left. Many booking threads update that counter at the same time when a popular bus opens for sale.

The first version simply read the counter and wrote back the value minus one. During a festival rush two threads read 1 seat left at the same moment. Both saw a free seat and both wrote 0. Two passengers got tickets for the same seat. The conductor had to settle the dispute at the bus stand at midnight. Adding a big lock fixed the double booking but made the booking service slow because every thread waited in a single line.

The team switched to **atomic operations** and **compare and swap**. Each booking now reads the current seat count and asks the CPU to replace it only if nobody changed it in between. If another thread got there first the booking simply tries again with the new value. Double bookings stopped and the service stayed fast because no thread ever blocks on a lock.

![Thread A reads sold equals 41 and thread B also reads sold equals 41 then thread A writes 42 and thread B writes 42 so two tickets were sold but the counter shows only one more](../images/atomic-operations-and-cas/race.png)

*Read then write from two threads loses an update*

This topic explains **atomic operations** and **CAS**. You will learn why a simple increment is not safe and what makes an operation atomic. You will also see atomic counters and CAS retry loops in Java and C++ and Python. Finally you will learn the ABA problem and contention and memory ordering and when locks are still the better choice.

---

## 1. Why count plus one Is Not Safe

The statement count plus one looks like one step. The CPU actually does three.

1. Read the current value from memory into a register.
2. Add one in the register.
3. Write the register back to memory.

If two threads interleave these steps one update is lost. This **race condition** is known as the lost update problem. The **Thread Safety** topic shows more examples.

> 💡 **Think of a Bus Seat Register at the Counter**
> 
> Two clerks share one paper register of seats left. Both look at the page and see 1 seat. Both tell their customers the seat is free and both write 0. One seat is now sold twice.
> 
> A better rule is that a clerk may write the new number only if the page still shows the number he saw. If it changed he must look again before selling. Nobody has to stand in a queue to touch the register.
> 
> **That rule is compare and swap. Change the value only if it is still what you expected and otherwise try again.**

---

## 2. What Atomic Means

An atomic operation happens all at once from the point of view of other threads. No thread can see it half done.

| Operation | Atomic Version |
|---|---|
| Read | atomic load |
| Write | atomic store |
| Add and return | fetch and add or incrementAndGet |
| Swap | atomic exchange |
| Change only if unchanged | compare and swap |

Modern CPUs provide these as special instructions. x86 uses a LOCK prefix and CMPXCHG. ARM uses load linked and store conditional pairs or newer atomic instructions. Languages expose them through atomic types.

---

## 3. Atomic Counters

The simplest fix for the lost update is an atomic counter.

**java**

```java
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.atomic.AtomicLong;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        TicketCounter counter = new TicketCounter();
        List<Thread> threads = new ArrayList<>();
        for (int i = 0; i < 4; i++) {
            Thread t = new Thread(() -> {
                for (int j = 0; j < 1000; j++) {
                    counter.sellOne();
                }
            });
            threads.add(t);
            t.start();
        }
        for (Thread t : threads) {
            t.join();
        }
        System.out.println("Tickets sold: " + counter.total());
    }
}

class TicketCounter {
    private final AtomicLong sold = new AtomicLong();

    long sellOne() {
        return sold.incrementAndGet();
    }

    long total() {
        return sold.get();
    }
}

```

**cpp**

```cpp
#include <atomic>
#include <iostream>
#include <thread>
#include <vector>

class TicketCounter {
public:
    long sellOne() {
        return sold_.fetch_add(1) + 1;
    }

    long total() const {
        return sold_.load();
    }

private:
    std::atomic<long> sold_{0};
};

int main() {
    TicketCounter counter;
    std::vector<std::thread> threads;
    for (int i = 0; i < 4; i++) {
        threads.emplace_back([&counter]() {
            for (int j = 0; j < 1000; j++) {
                counter.sellOne();
            }
        });
    }
    for (auto& t : threads) {
        t.join();
    }
    std::cout << "Tickets sold: " << counter.total() << std::endl;
    return 0;
}

```

**python**

```python
import threading


class TicketCounter:
    def __init__(self):
        self._sold = 0
        self._lock = threading.Lock()

    def sell_one(self):
        with self._lock:
            self._sold += 1
            return self._sold

    def total(self):
        with self._lock:
            return self._sold


def main():
    counter = TicketCounter()

    def worker():
        for _ in range(1000):
            counter.sell_one()

    threads = [threading.Thread(target=worker) for _ in range(4)]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    print("Tickets sold: " + str(counter.total()))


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
        TicketCounter counter = new TicketCounter();
        List<Thread> threads = new List<Thread>();
        for (int i = 0; i < 4; i++)
        {
            Thread t = new Thread(() =>
            {
                for (int j = 0; j < 1000; j++)
                {
                    counter.SellOne();
                }
            });
            threads.Add(t);
            t.Start();
        }
        foreach (Thread t in threads)
        {
            t.Join();
        }
        Console.WriteLine("Tickets sold: " + counter.Total());
    }
}

class TicketCounter
{
    private long sold = 0;

    public long SellOne()
    {
        return Interlocked.Increment(ref sold);
    }

    public long Total()
    {
        return Interlocked.Read(ref sold);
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

type TicketCounter struct {
	sold int64
}

func (c *TicketCounter) SellOne() int64 {
	return atomic.AddInt64(&c.sold, 1)
}

func (c *TicketCounter) Total() int64 {
	return atomic.LoadInt64(&c.sold)
}

func main() {
	counter := &TicketCounter{}
	var wg sync.WaitGroup
	for i := 0; i < 4; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for j := 0; j < 1000; j++ {
				counter.SellOne()
			}
		}()
	}
	wg.Wait()
	fmt.Println("Tickets sold:", counter.Total())
}

```

Java AtomicLong and C++ std::atomic use a single hardware instruction. Python has no public atomic integer type so a small lock is the normal approach. The lock is short and protects one variable so it rarely becomes a bottleneck.

---

## 4. Compare and Swap

CAS takes three inputs. A memory location and the value you expect and the new value. It sets the new value only if the location still holds the expected value and tells you whether it worked.

![Read current seats left 10 then compute next as 10 minus 2 is 8 then CAS checks whether it is still 10 and if yes sets 8 and the booking succeeds with seats left 8 and if someone changed it the thread retries with the new value](../images/atomic-operations-and-cas/cas.png)

*Read then compute then CAS and retry when another thread won*

### 4.1 CAS in Plain Words

Think of CAS as a question to the CPU. Is this seat count still 10? If yes make it 8 and tell me it worked. If no leave it alone and tell me it failed. The CPU answers and acts in one indivisible step so no other thread can sneak in between the check and the change.

Atomic counters handle simple increments. CAS handles any update that depends on the current value such as booking only if enough seats remain.

**java**

```java
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.atomic.AtomicInteger;

public class Main {
    public static void main(String[] args) throws InterruptedException {
        SeatInventory inventory = new SeatInventory(10);
        AtomicInteger booked = new AtomicInteger();
        AtomicInteger failed = new AtomicInteger();
        List<Thread> threads = new ArrayList<>();
        for (int i = 0; i < 8; i++) {
            Thread t = new Thread(() -> {
                if (inventory.book(2)) {
                    booked.incrementAndGet();
                } else {
                    failed.incrementAndGet();
                }
            });
            threads.add(t);
            t.start();
        }
        for (Thread t : threads) {
            t.join();
        }
        System.out.println("Bookings that worked: " + booked.get());
        System.out.println("Bookings refused: " + failed.get());
        System.out.println("Book 1 more seat: " + inventory.book(1));
    }
}

class SeatInventory {
    private final AtomicInteger seatsLeft;

    SeatInventory(int seats) {
        this.seatsLeft = new AtomicInteger(seats);
    }

    boolean book(int count) {
        while (true) {
            int current = seatsLeft.get();
            if (current < count) {
                return false;
            }
            int next = current - count;
            if (seatsLeft.compareAndSet(current, next)) {
                return true;
            }
        }
    }
}

```

**cpp**

```cpp
#include <atomic>
#include <iostream>
#include <thread>
#include <vector>

class SeatInventory {
public:
    explicit SeatInventory(int seats) : seatsLeft_(seats) {}

    bool book(int count) {
        int current = seatsLeft_.load();
        while (true) {
            if (current < count) {
                return false;
            }
            int next = current - count;
            if (seatsLeft_.compare_exchange_weak(current, next)) {
                return true;
            }
        }
    }

private:
    std::atomic<int> seatsLeft_;
};

int main() {
    SeatInventory inventory(10);
    std::atomic<int> booked{0};
    std::atomic<int> failed{0};
    std::vector<std::thread> threads;
    for (int i = 0; i < 8; i++) {
        threads.emplace_back([&]() {
            if (inventory.book(2)) {
                booked.fetch_add(1);
            } else {
                failed.fetch_add(1);
            }
        });
    }
    for (auto& t : threads) {
        t.join();
    }
    std::cout << "Bookings that worked: " << booked.load() << std::endl;
    std::cout << "Bookings refused: " << failed.load() << std::endl;
    std::cout << "Book 1 more seat: " << (inventory.book(1) ? "true" : "false") << std::endl;
    return 0;
}

```

**python**

```python
import threading


class AtomicInt:
    def __init__(self, value):
        self._value = value
        self._lock = threading.Lock()

    def get(self):
        with self._lock:
            return self._value

    def compare_and_set(self, expected, new):
        with self._lock:
            if self._value != expected:
                return False
            self._value = new
            return True

    def increment_and_get(self):
        with self._lock:
            self._value += 1
            return self._value


class SeatInventory:
    def __init__(self, seats):
        self._seats_left = AtomicInt(seats)

    def book(self, count):
        while True:
            current = self._seats_left.get()
            if current < count:
                return False
            if self._seats_left.compare_and_set(current, current - count):
                return True


def main():
    inventory = SeatInventory(10)
    booked = AtomicInt(0)
    failed = AtomicInt(0)

    def worker():
        if inventory.book(2):
            booked.increment_and_get()
        else:
            failed.increment_and_get()

    threads = [threading.Thread(target=worker) for _ in range(8)]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    print("Bookings that worked: " + str(booked.get()))
    print("Bookings refused: " + str(failed.get()))
    print("Book 1 more seat: " + str(inventory.book(1)).lower())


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
        SeatInventory inventory = new SeatInventory(10);
        int booked = 0;
        int failed = 0;
        List<Thread> threads = new List<Thread>();
        for (int i = 0; i < 8; i++)
        {
            Thread t = new Thread(() =>
            {
                if (inventory.Book(2))
                {
                    Interlocked.Increment(ref booked);
                }
                else
                {
                    Interlocked.Increment(ref failed);
                }
            });
            threads.Add(t);
            t.Start();
        }
        foreach (Thread t in threads)
        {
            t.Join();
        }
        Console.WriteLine("Bookings that worked: " + booked);
        Console.WriteLine("Bookings refused: " + failed);
        Console.WriteLine("Book 1 more seat: " + (inventory.Book(1) ? "true" : "false"));
    }
}

class SeatInventory
{
    private int seatsLeft;

    public SeatInventory(int seats)
    {
        seatsLeft = seats;
    }

    public bool Book(int count)
    {
        while (true)
        {
            int current = Volatile.Read(ref seatsLeft);
            if (current < count)
            {
                return false;
            }
            int next = current - count;
            if (Interlocked.CompareExchange(ref seatsLeft, next, current) == current)
            {
                return true;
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
	"sync"
	"sync/atomic"
)

type SeatInventory struct {
	seatsLeft int32
}

func NewSeatInventory(seats int32) *SeatInventory {
	return &SeatInventory{seatsLeft: seats}
}

func (s *SeatInventory) Book(count int32) bool {
	for {
		current := atomic.LoadInt32(&s.seatsLeft)
		if current < count {
			return false
		}
		next := current - count
		if atomic.CompareAndSwapInt32(&s.seatsLeft, current, next) {
			return true
		}
	}
}

func main() {
	inventory := NewSeatInventory(10)
	var booked int32
	var failed int32
	var wg sync.WaitGroup
	for i := 0; i < 8; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			if inventory.Book(2) {
				atomic.AddInt32(&booked, 1)
			} else {
				atomic.AddInt32(&failed, 1)
			}
		}()
	}
	wg.Wait()
	fmt.Println("Bookings that worked:", atomic.LoadInt32(&booked))
	fmt.Println("Bookings refused:", atomic.LoadInt32(&failed))
	fmt.Println("Book 1 more seat:", inventory.Book(1))
}

```

### 4.2 Reading the Retry Loop

- **Read:** take a snapshot of seats left.
- **Check:** refuse at once if there are not enough seats.
- **Compute:** work out the new value from the snapshot.
- **CAS:** install it only if the snapshot is still current.
- **Retry:** if CAS failed another thread changed the value so loop again.

C++ compare_exchange_weak updates current with the latest value on failure so the loop does not need a separate read. The weak version may fail spuriously on some CPUs which is fine inside a loop.

---

## 5. Lock Free Data Structures

CAS is the building block for data structures that never block.

| Structure | How CAS Is Used |
|---|---|
| Treiber stack | CAS the top pointer to push and pop |
| Michael and Scott queue | CAS head and tail pointers |
| Java ConcurrentHashMap | CAS to fill empty buckets without locking |
| Atomic reference swap | Build a new immutable object and CAS the reference |

There is also a stronger guarantee called wait free. Every thread finishes in a bounded number of steps whatever the others are doing. Wait free algorithms are rare and complex. Most practical lock free code only guarantees that the system as a whole keeps moving.

Lock free means at least one thread always makes progress. If a thread is paused by the OS the others keep working. With locks a paused lock holder stops everyone waiting for it.

---

## 6. The ABA Problem

CAS only checks the value. It cannot tell if the value changed and then changed back.

![Thread A reads that the stack top is node X and pauses then thread B pops X and pops Y and pushes X back then thread A does a CAS of the top from X to Y which succeeds but Y was already removed so the stack is now broken](../images/atomic-operations-and-cas/aba.png)

*The value looks unchanged but the structure underneath has changed*

- **Version stamps:** store a counter with the pointer and CAS both together. Java AtomicStampedReference works this way.
- **Garbage collection:** in Java a node cannot be reused while a thread holds a reference which avoids many ABA cases.
- **Hazard pointers and epochs:** C++ techniques that delay freeing memory until no thread can see it.

Simple counters do not suffer from ABA in a harmful way. It matters most for pointer based structures such as stacks and queues.

---

## 7. Contention and Its Cost

CAS is fast when few threads compete. Under heavy contention many CAS attempts fail and threads spin.

| Situation | Behaviour | Fix |
|---|---|---|
| Few writers | Almost every CAS succeeds | Use CAS freely |
| Many writers on one counter | Many retries and cache line bouncing | Use LongAdder or striped counters |
| Long computation before CAS | Snapshot often stale | Use a lock instead |

Java LongAdder keeps several cells and different threads update different cells. Reading the total sums the cells. It is much faster than AtomicLong for very busy counters. This is the same sharding idea as in the **Distributed Counters** topic but inside one machine.

---

## 8. Memory Ordering

Atomics also control what other memory writes become visible.

| Ordering | Meaning |
|---|---|
| Sequentially consistent | The default and easiest to reason about |
| Acquire | Reads after this load cannot move before it |
| Release | Writes before this store cannot move after it |
| Relaxed | Only the atomic value itself is safe |

Java atomics and volatile give strong ordering out of the box. C++ lets you choose weaker orders for speed but mistakes are very hard to find. Stick to the default unless profiling proves a need. The **Memory Visibility** topic explains why ordering matters.

---

## 9. Atomics or Locks

Choose the simplest tool that is correct.

| Need | Choose |
|---|---|
| One counter or flag | Atomic variable |
| Update depending on current value of one variable | CAS loop |
| Several variables changed together | Lock |
| Long or blocking work inside the critical section | Lock |
| Very hot counter read rarely | LongAdder or striped counters |

Atomics also make neat flags. An AtomicBoolean initialised flag with a CAS from false to true lets exactly one thread run a setup step even when many threads call it at once. The winner does the work and the losers skip it safely.

CAS works on one memory location. If seats left and bookings list must change together a lock is clearer and safer.

---

## 10. A Worked Example

Here is the Jhansi booking service after the change.

> 💡 **Dry Run**
> 
> - **Bus:** 40 seats opening for a festival weekend.
> - **Traffic:** about 300 booking attempts in the first 10 seconds.
> - **Before:** read then write caused occasional double bookings. A global lock fixed it but bookings queued for up to 2 seconds.
> - **After:** each bus has an AtomicInteger seat count updated with a CAS loop.
> - **Retries:** about 12 percent of CAS attempts retried once during the rush and almost none retried twice.
> - **Sold out:** once seats reach 0 every new attempt returns false immediately.
> - **Result:** zero double bookings and booking time under 5 ms even at peak.

| Measure | Read Then Write | Global Lock | CAS |
|---|---|---|---|
| Double bookings | Yes | None | None |
| Booking time at peak | Fast | Up to 2 seconds | Under 5 ms |
| Threads blocked | None | Many | None |

---

## 11. Real World Examples

Atomics are used everywhere in concurrent software.

| Example | Use |
|---|---|
| Java atomic package | AtomicInteger and AtomicReference and LongAdder |
| C++ std::atomic | Atomic types with chosen memory ordering |
| Go sync/atomic | Atomic add and load and compare and swap |
| ConcurrentHashMap | CAS for lock free bucket updates |
| Reference counting in C++ shared_ptr | Atomic increments and decrements |

---

## 12. Common Mistakes

These mistakes undo atomic safety.

- **Separate get and set:** reading and then setting is not atomic even on an atomic type.
- **Several atomics updated together:** each is safe alone but the pair is not.
- **Ignoring CAS failure:** the update is silently lost.
- **Spinning forever under heavy contention:** CPU burns with little progress.
- **Ignoring ABA in pointer structures:** stacks and queues get corrupted.
- **Relaxed ordering without proof:** rare bugs that tests miss.
- **Assuming Python += is atomic:** it is several bytecodes and can interleave.

---

## 13. Questions Interviewers Ask

Atomics and CAS are common in concurrency interviews.

- **Why is count plus one unsafe?** It is a read and an add and a write that can interleave.
- **What is an atomic operation?** One that other threads see as all done or not done.
- **What is CAS?** Set a new value only if the location still holds the expected value.
- **Why a retry loop?** Another thread may change the value between read and CAS.
- **What is the ABA problem?** A value changes and changes back so CAS cannot notice.
- **How do you fix ABA?** Version stamps or safe memory reclamation.
- **When is LongAdder better than AtomicLong?** Very hot counters with many writers.
- **When should you use a lock instead?** When several variables must change together.

> **Golden Rule**
> 
> Use atomics for single variables and CAS loops for updates that depend on the current value. Switch to a lock when more than one value must change together.

---

## 14. Quick Revision

Use this table to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Lost update | Read and add and write interleave |
| Atomic | All or nothing to other threads |
| Counter | incrementAndGet or fetch_add |
| CAS | Set only if still expected |
| Retry loop | Read then compute then CAS |
| Lock free | Some thread always progresses |
| ABA | Changed and changed back |
| ABA fix | Stamps or hazard pointers |
| Contention | LongAdder spreads updates |
| Ordering | Keep the default strong order |
| Python | Use a small lock |
| Use a lock | Several variables together |
