# Design Bounded Blocking Queue

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: queues · Category: Queues

> Brute force to optimized: a naive busy-wait loop versus the classic mutex-plus-condition-variables producer-consumer synchronization pattern.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-bounded-blocking-queue  
Code editor: https://algorithmxlr8.io/solve-dsa/design-bounded-blocking-queue

## 1. Problem Statement

Implement a thread-safe BOUNDED BLOCKING QUEUE with a fixed capacity, supporting concurrent producer and consumer threads: enqueue(element) adds an element, BLOCKING (waiting, not failing) if the queue is currently full; dequeue() removes and returns the front element, BLOCKING if the queue is currently empty; size() returns the current number of elements. The queue must correctly coordinate MULTIPLE threads calling these methods concurrently, without corrupting its internal state or losing/duplicating elements.

![](../images/design-bounded-blocking-queue/1785055469574-49574325.png)

*A capacity-limited queue where full/empty conditions cause a calling thread to WAIT (block) rather than fail, correctly resuming once the condition changes*

| Aspect | Detail |
|---|---|
| Input | A capacity, and concurrent calls to enqueue/dequeue/size from multiple threads |
| Output | Elements dequeued in FIFO order, with threads correctly blocking (not failing) when the queue is full or empty |
| Goal | Correctly and efficiently coordinate concurrent access, without busy-waiting (wasting CPU) or race conditions |
| Constraints | 1 <= Number of Threads <= 4; 1 <= size(), capacity <= 1000; 1 <= numberOfOperations to perform |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Block" (wait), not fail, when a capacity condition is violated | Condition variables (or semaphores), which let a thread efficiently SLEEP until woken, rather than repeatedly checking in a busy-loop |
| Multiple threads accessing shared state concurrently | A mutex/lock protecting all access, ensuring no two threads corrupt the queue's internal state simultaneously |

---

## 3. Understand the Problem

This is fundamentally a CONCURRENCY problem: multiple threads may call enqueue and dequeue simultaneously, and the queue must correctly coordinate them, making a thread WAIT (not error out) when the queue is momentarily full (for enqueue) or empty (for dequeue), efficiently waking it once the condition resolves.

> **A Note on This Judge's Simulation**
> 
> Since this platform's judge executes solutions in a single, sequential process (reading operations from standard input one at a time), it cannot directly test TRUE multi-threaded blocking behavior. The version presented here for hands-on practice simulates the SEQUENCE of enqueue/dequeue/size calls in order, always guaranteed to be well-formed (no enqueue ever occurs while already at capacity, no dequeue ever occurs while empty), letting you focus on the underlying queue mechanics; the explanation below covers the FULL, real multi-threaded solution as it would be implemented in a genuine concurrent environment.

![](../images/design-bounded-blocking-queue/1785055471504-211389684.png)

*A full queue makes an enqueuing thread wait; a dequeue frees a slot and wakes it; symmetrically, an empty queue makes a dequeuing thread wait until an enqueue wakes it*

---

## 4. Understand with Examples

### Example: capacity = 2; enqueue(1), enqueue(2), dequeue(), dequeue()

| Call | Queue state | Result |
|---|---|---|
| enqueue(1) | [1] | - |
| enqueue(2) | [1,2] (now at capacity) | - |
| dequeue() | [2] | 1 |
| dequeue() | [] | 2 |

> **In a truly concurrent scenario**
> 
> If a THIRD enqueue(3) had been attempted while the queue was still at capacity [1,2], that calling thread would BLOCK (pause) until one of the dequeue() calls freed up space, then automatically proceed once woken.

---

## 5. How Should We Think?

Before using a naive "busy-wait" loop (repeatedly re-checking a condition in a tight loop, wasting CPU the entire time), notice that CONDITION VARIABLES let a thread efficiently sleep until a specific condition becomes true, waking up only when actually notified.

> 💡 **Building the Intuition**
> 
> Observation 1: A shared mutable queue accessed by multiple threads needs a LOCK (mutex) to prevent simultaneous modifications from corrupting its internal state.  
>   
> Observation 2: "Blocking" specifically means a thread should efficiently WAIT (not busy-loop, not error) when its desired operation cannot proceed yet; a condition variable is precisely the primitive designed for this: a thread can atomically release the lock and go to sleep, waking only when signaled.  
>   
> Observation 3: Two DISTINCT waiting conditions exist here: "queue is full" (enqueue must wait) and "queue is empty" (dequeue must wait); using two separate condition variables (or one shared one, checked with different predicates) lets threads wait for exactly the right condition.  
>   
> Observation 4: Whenever an operation CHANGES the condition that another thread might be waiting on (a dequeue frees a slot; an enqueue adds an item), that operation must NOTIFY the relevant waiting threads, so they can wake up and re-check their condition.

This is the classic producer-consumer synchronization pattern: a mutex protects shared state, and condition variables let threads efficiently wait for (and be notified of) specific state changes, rather than busy-waiting.

---

## 6. Brute Force Solution

Use a plain queue with a simple BUSY-WAIT loop for blocking: repeatedly check the condition in a tight loop until it becomes false, then proceed. (Shown here for a sequential simulation, since this platform cannot execute true concurrent threads; the loop illustrates the naive, inefficient concurrency approach conceptually.)

### Step by step algorithm

- enqueue: repeatedly check if the queue is full (in a tight loop, wasting CPU the whole time); once not full, add the element.
- dequeue: repeatedly check if the queue is empty (same busy-wait pattern); once not empty, remove and return the front element.

**python**

```python
class BoundedBlockingQueue:
    def __init__(self, capacity):
        self.capacity = capacity
        self.queue = []                                                    # NOT thread-safe: two threads could corrupt this simultaneously

    def enqueue(self, element):
        while len(self.queue) >= self.capacity:                           # busy-wait: repeatedly re-check, wasting CPU the whole time
            pass
        self.queue.append(element)

    def dequeue(self):
        while len(self.queue) == 0:                                       # busy-wait here too: no actual thread coordination at all
            pass
        return self.queue.pop(0)

    def size(self):
        return len(self.queue)


if __name__ == "__main__":
    bq = BoundedBlockingQueue(2)
    bq.enqueue(1)
    print(bq.size())
    bq.enqueue(2)
    print(bq.size())
    print(bq.dequeue())
    print(bq.dequeue())
```

**java**

```java
import java.util.*;

public class Main {
    class BoundedBlockingQueue {
        int capacity;
        List<Integer> queue = new ArrayList<>();                                    // NOT thread-safe: two threads could corrupt this simultaneously

        BoundedBlockingQueue(int capacity) { this.capacity = capacity; }

        void enqueue(int element) throws InterruptedException {
            while (queue.size() >= capacity) { }                                        // busy-wait: repeatedly re-check, wasting CPU the whole time
            queue.add(element);
        }

        int dequeue() throws InterruptedException {
            while (queue.isEmpty()) { }                                                 // busy-wait here too: no actual thread coordination at all
            return queue.remove(0);
        }

        int size() {
            return queue.size();
        }
    }

    public static void main(String[] args) {
        BoundedBlockingQueue bq = new BoundedBlockingQueue(2);
        bq.enqueue(1);
        System.out.println(bq.size());
        bq.enqueue(2);
        System.out.println(bq.size());
        System.out.println(bq.dequeue());
        System.out.println(bq.dequeue());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class BoundedBlockingQueue {
public:
    int capacity;
    vector<int> queue;                                                                // NOT thread-safe: two threads could corrupt this simultaneously

    BoundedBlockingQueue(int capacity) : capacity(capacity) {}

    void enqueue(int element) {
        while ((int)queue.size() >= capacity) { }                                        // busy-wait: repeatedly re-check, wasting CPU the whole time
        queue.push_back(element);
    }

    int dequeue() {
        while (queue.empty()) { }                                                        // busy-wait here too: no actual thread coordination at all
        int front = queue.front();
        queue.erase(queue.begin());
        return front;
    }

    int size() {
        return queue.size();
    }
};

int main() {
    BoundedBlockingQueue bq(2);
    bq.enqueue(1);
    cout << bq.size() << endl;
    bq.enqueue(2);
    cout << bq.size() << endl;
    cout << bq.dequeue() << endl;
    cout << bq.dequeue() << endl;
    return 0;
}
```

### Why the code is written this way

- The busy-wait loop directly (if inefficiently) implements "block until the condition changes," by simply re-checking repeatedly.
- This approach is NOT thread-safe as written (no locking at all), and would waste enormous CPU resources if actually run concurrently, making it purely illustrative of the naive idea, not production-ready.

---

## 7. Analyze the Brute Force

Conceptually blocks correctly (eventually proceeding once the condition changes), but is neither thread-safe (no locking around shared state) nor efficient (wastes CPU continuously while waiting).

> **Time and Space Complexity**
> 
> **Time:** O(1) per successful operation, but potentially UNBOUNDED wasted CPU cycles while busy-waiting.  
> **Space:** O(capacity), for the queue.

**Limitation:** lacks both thread-safety (a proper lock) and efficient waiting (condition variables instead of busy-waiting); a proper mutex-plus-condition-variable design solves both issues.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force busy-waits without any real locking. Instead, use a mutex to protect all access to the shared queue, plus condition variables for each waiting reason (not-full, for enqueue; not-empty, for dequeue). A thread that cannot proceed atomically releases the lock and sleeps efficiently via the condition variable's wait(), only re-checking once explicitly notified by the operation that changed the relevant condition.

Maintain a queue, a mutex, and (in languages without a single combined monitor) two condition variables. enqueue: acquire the lock; while full, wait on notFull; add the element; notify notEmpty. dequeue: acquire the lock; while empty, wait on notEmpty; remove the front element; notify notFull. size: acquire the lock; return the current count.

---

## 9. Optimized Solution

Use a mutex to protect shared state, and condition variables to let threads efficiently wait for (and be notified of) exactly the right condition change.

### Conceptual trace for capacity = 2; threads calling enqueue(1), enqueue(2), enqueue(3), dequeue()

| Event | What happens |
|---|---|
| enqueue(1), enqueue(2) | Both succeed immediately; queue is now [1,2], at capacity |
| enqueue(3) (a third thread) | The queue is full: this thread WAITS on notFull, efficiently sleeping (no CPU wasted) |
| dequeue() (another thread) | Removes 1, queue becomes [2]; notifies notFull, waking the waiting enqueue(3) thread |
| The woken enqueue(3) thread | Re-checks the condition (queue is no longer full), proceeds: queue becomes [2,3] |

> **Sequential-simulation output (this judge)**
> 
> For the guaranteed-well-formed operation sequences this judge tests, size(), enqueue(), and dequeue() behave exactly like a standard capacity-bounded FIFO queue, since blocking never actually needs to occur.

**python**

```python
import threading
from collections import deque

class BoundedBlockingQueue:
    def __init__(self, capacity):
        self.capacity = capacity
        self.queue = deque()
        self.lock = threading.Lock()
        self.not_full = threading.Condition(self.lock)                     # signaled when a slot frees up (a dequeue happened)
        self.not_empty = threading.Condition(self.lock)                    # signaled when an item arrives (an enqueue happened)

    def enqueue(self, element):
        with self.not_full:
            while len(self.queue) >= self.capacity:
                self.not_full.wait()                                       # sleeps efficiently, no CPU wasted, until notified
            self.queue.append(element)
            self.not_empty.notify()                                        # wake up one thread waiting to dequeue

    def dequeue(self):
        with self.not_empty:
            while len(self.queue) == 0:
                self.not_empty.wait()                                      # sleeps efficiently until notified
            val = self.queue.popleft()
            self.not_full.notify()                                         # wake up one thread waiting to enqueue
            return val

    def size(self):
        with self.lock:
            return len(self.queue)


if __name__ == "__main__":
    bq = BoundedBlockingQueue(2)
    bq.enqueue(1)
    print(bq.size())
    bq.enqueue(2)
    print(bq.size())
    print(bq.dequeue())
    print(bq.dequeue())
```

**java**

```java
import java.util.*;

public class Main {
    class BoundedBlockingQueue {
        int capacity;
        Deque<Integer> queue = new ArrayDeque<>();
        final Object lock = new Object();                                                  // a single monitor lock guards all access

        BoundedBlockingQueue(int capacity) { this.capacity = capacity; }

        void enqueue(int element) throws InterruptedException {
            synchronized (lock) {
                while (queue.size() >= capacity) {
                    lock.wait();                                                                // sleeps efficiently, no CPU wasted, until notified
                }
                queue.addLast(element);
                lock.notifyAll();                                                              // wake up any thread waiting to dequeue (or enqueue)
            }
        }

        int dequeue() throws InterruptedException {
            synchronized (lock) {
                while (queue.isEmpty()) {
                    lock.wait();                                                                // sleeps efficiently until notified
                }
                int val = queue.pollFirst();
                lock.notifyAll();                                                              // wake up any thread waiting to enqueue (or dequeue)
                return val;
            }
        }

        int size() {
            synchronized (lock) {
                return queue.size();
            }
        }
    }

    public static void main(String[] args) {
        BoundedBlockingQueue bq = new BoundedBlockingQueue(2);
        bq.enqueue(1);
        System.out.println(bq.size());
        bq.enqueue(2);
        System.out.println(bq.size());
        System.out.println(bq.dequeue());
        System.out.println(bq.dequeue());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class BoundedBlockingQueue {
public:
    int capacity;
    deque<int> queue;
    mutex mtx;
    condition_variable notFull, notEmpty;                                                  // separate condition variables for each waiting reason

    BoundedBlockingQueue(int capacity) : capacity(capacity) {}

    void enqueue(int element) {
        unique_lock<mutex> lock(mtx);
        notFull.wait(lock, [this] { return (int)queue.size() < capacity; });                    // sleeps efficiently until the predicate holds
        queue.push_back(element);
        notEmpty.notify_one();                                                                     // wake up one thread waiting to dequeue
    }

    int dequeue() {
        unique_lock<mutex> lock(mtx);
        notEmpty.wait(lock, [this] { return !queue.empty(); });                                     // sleeps efficiently until the predicate holds
        int val = queue.front();
        queue.pop_front();
        notFull.notify_one();                                                                          // wake up one thread waiting to enqueue
        return val;
    }

    int size() {
        unique_lock<mutex> lock(mtx);
        return queue.size();
    }
};

int main() {
    BoundedBlockingQueue bq(2);
    bq.enqueue(1);
    cout << bq.size() << endl;
    bq.enqueue(2);
    cout << bq.size() << endl;
    cout << bq.dequeue() << endl;
    cout << bq.dequeue() << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(1) per operation once able to proceed (excluding legitimate wait time when actually blocked); no wasted CPU while waiting.  
> **Space:** O(capacity), for the queue.

### Why This Works

The mutex ensures only ONE thread ever modifies the queue's internal state at a time, preventing corruption. Condition variables let a thread that cannot yet proceed release the lock and sleep EFFICIENTLY (using no CPU) until specifically notified, rather than repeatedly re-checking in a wasteful loop. Using the CORRECT condition variable (notFull vs. notEmpty) for each operation, and notifying the OPPOSITE one whenever an operation succeeds, correctly wakes exactly the threads that might now be able to proceed.

| Case | What happens |
|---|---|
| enqueue() when the queue is full | The calling thread waits on notFull, sleeping until a dequeue() frees a slot and notifies it |
| dequeue() when the queue is empty | The calling thread waits on notEmpty, sleeping until an enqueue() adds an item and notifies it |
| size() | Simply reads the current count under the lock, needing no waiting at all |

### Code walkthrough

- The wait() call on a condition variable is used in a WHILE loop (not a single if), since a woken thread must always RE-CHECK its condition (spurious wakeups, or another thread "stealing" the freed slot first, are both real possibilities in genuine concurrent systems).
- Notifying the OPPOSITE condition variable after a successful operation (enqueue notifies notEmpty; dequeue notifies notFull) is what allows waiting threads on the OTHER operation to make progress.
- The lock must be held for the ENTIRE check-wait-modify-notify sequence, ensuring no other thread can interleave and cause a race condition.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (busy-wait, no locking) | O(1) + wasted CPU while waiting | O(capacity) | Not thread-safe, and wastes CPU continuously while blocked |
| Optimized (mutex + condition variables) | O(1) + efficient (CPU-free) waiting | O(capacity) | Thread-safe and efficient: threads sleep rather than busy-loop |

---

## 11. Key Takeaways

Implementing a "blocking" concurrent data structure requires BOTH a lock (protecting shared state from simultaneous modification) AND condition variables (letting threads efficiently wait for, and be notified of, specific state changes), rather than a naive busy-wait loop.

### Common mistakes

- Using a single "if" check instead of a "while" loop around a condition-variable wait(), missing the need to RE-CHECK after waking (spurious wakeups or lost races are real possibilities).
- Forgetting to notify the correct (opposite) condition variable after a successful operation, leaving waiting threads on the other side stuck forever.
- Using a busy-wait loop for "blocking" instead of a genuine condition variable, wasting CPU resources continuously while a thread waits.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| capacity = 1 | The queue can hold exactly one element at a time; every enqueue after that blocks until a dequeue happens |
| Multiple threads waiting on the SAME condition simultaneously | Each successful operation notifies (at minimum) one waiting thread, which then re-checks and either proceeds or waits again if another thread got there first |
| size() called concurrently with enqueue/dequeue | Correctly protected by the same lock, always returning a consistent snapshot of the current count |

### Interview tips

- Explicitly naming this as "the producer-consumer pattern" and describing the mutex-plus-condition-variables design demonstrates recognizing this as a well-known, standard concurrency problem, not something to solve from first principles.

> **If The Interviewer Says This, Think This**
> 
> "A queue that BLOCKS (not fails) when full or empty, used by multiple threads" points directly to the mutex-plus-condition-variables producer-consumer pattern.

### Interview Follow-up Questions

- How would you implement this using SEMAPHORES instead of condition variables? Two counting semaphores (one tracking available slots, one tracking available items) directly model the same blocking behavior, often considered a cleaner fit for this specific bounded-buffer problem.
- Why must the condition-variable wait be inside a WHILE loop, not an IF? Because a woken thread is not guaranteed the condition still holds by the time it actually resumes (another thread might have already consumed the available slot/item, or a spurious wakeup occurred), so it must re-verify before proceeding.
- How would you extend this to support MULTIPLE producers and MULTIPLE consumers correctly? The same mutex-plus-condition-variables design already handles this correctly, since the lock serializes all access regardless of how many threads are involved, and notifying (rather than a single direct handoff) lets any waiting thread be the one to proceed.

### Pattern Connections

- The classic bounded-buffer producer-consumer synchronization pattern, a foundational concurrency problem distinct from the purely sequential queue-simulation problems elsewhere in this category.

> **Complexity Summary**
> 
> Brute force: O(1) + wasted CPU while busy-waiting; O(capacity) space.  
> Optimized (mutex + condition variables): O(1) + efficient waiting; O(capacity) space.

---

## 12. Final Summary

- **Pattern:** Producer-consumer synchronization via a mutex and condition variables
- **Core Idea:** A lock protects shared state; condition variables let a thread efficiently wait for a specific condition (not full / not empty), waking only when notified by the operation that changed it
- **Time:** O(1) per operation (excluding legitimate wait time)
- **Space:** O(capacity)
- **Most Important Observation:** A woken thread must RE-CHECK its condition in a while loop, never assuming it can immediately proceed just because it was notified
- **Interview Difficulty:** Hard
- **One-line memory trick:** Lock + while(condition) wait(); modify; notify(the opposite condition)

---

# Practice in the code editor

## Problem

Implement a thread safe bounded blocking queue that has the following methods:
- BoundedBlockingQueue(int capacity) The constructor initializes the queue with a maximum capacity.
- void enqueue(int element) Adds an element to the queue. If the queue is full, the calling thread is blocked until the queue is no longer full.
- int dequeue() Returns the oldest element in the queue and removes it. If the queue is empty, the calling thread is blocked until the queue is no longer empty.
- int size() Returns the number of elements currently in the queue.

The queue is first in first out: elements leave in the same order they were added.

On LeetCode the methods are called from several producer and consumer threads. On this site the calls are given as one sequence and are run one after another in a single thread. The sequences are built so that no call would ever need to wait: enqueue is never called while the queue is full, and dequeue is never called while it is empty.

Input format: the first line contains two integers capacity and q, the capacity of the queue and the number of operations. Each of the next q lines is one operation: enqueue element, dequeue, or size.

Output format: for every dequeue and size operation print the returned value on its own line, in order. enqueue prints nothing.

## Examples

**Example 1**

```
Input:  capacity = 2, operations = [enqueue(1), size(), enqueue(2), size(), dequeue(), dequeue()]
Output: [1,2,1,2]
```

enqueue(1) gives [1] and size() returns 1. enqueue(2) gives [1, 2] and size() returns 2. The two dequeue() calls return 1 and then 2, the order the elements were added.
**Example 2**

```
Input:  capacity = 3, operations = [enqueue(5), enqueue(6), enqueue(7), dequeue(), size()]
Output: [5,2]
```

The queue holds [5,6,7], which fills its capacity of 3. dequeue() removes and returns the oldest element 5, leaving [6,7], so size() returns 2.

## Constraints

- `1 <= capacity <= 30`
- `0 <= element <= 20`
- `The number of calls to enqueue is greater than or equal to the number of calls to dequeue.`
- `At most 40 calls will be made to enqueue, dequeue, and size.`
- `dequeue is never called on an empty queue.`

## Hints

<details><summary>Hint 1</summary>

In a real concurrent system: use a mutex to protect shared state, plus condition variables for 'not full' and 'not empty'.

</details>

<details><summary>Hint 2</summary>

enqueue: while the queue is full, wait on 'not full'; then add the element and notify 'not empty'.

</details>

<details><summary>Hint 3</summary>

dequeue: while the queue is empty, wait on 'not empty'; then remove the front element and notify 'not full'. For this judge, simply simulate the FIFO queue sequentially.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int capacity, q;
    cin >> capacity >> q;
    cin.ignore();

    // Write your solution here.
    // Read q operation lines, each starting with one of: enqueue <val>,
    // dequeue, size. Implement a capacity-bounded FIFO queue. (In a
    // real multi-threaded system, enqueue would BLOCK if full and
    // dequeue would BLOCK if empty, using a mutex + condition
    // variables; the operation sequences given here are guaranteed
    // well-formed, so no actual blocking is ever required.) Print one
    // line of output for each "dequeue" or "size" call.
    for (int i = 0; i < q; i++) {
        string line;
        getline(cin, line);
        // parse "line" into an operation name and its arguments here
    }

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int capacity = sc.nextInt();
        int q = sc.nextInt();
        sc.nextLine();

        // Write your solution here.
        // Read q operation lines, each starting with one of: enqueue <val>,
        // dequeue, size. Implement a capacity-bounded FIFO queue. (In a
        // real multi-threaded system, enqueue would BLOCK if full and
        // dequeue would BLOCK if empty, using a mutex + condition
        // variables; the operation sequences given here are guaranteed
        // well-formed, so no actual blocking is ever required.) Print one
        // line of output for each "dequeue" or "size" call.
        for (int i = 0; i < q; i++) {
            String line = sc.nextLine();
            // parse "line" into an operation name and its arguments here
        }
    }
}

```

**python**

```python
def main():
    capacity, q = map(int, input().split())

    # Write your solution here.
    # Read q operation lines, each starting with one of: enqueue <val>,
    # dequeue, size. Implement a capacity-bounded FIFO queue. (In a
    # real multi-threaded system, enqueue would BLOCK if full and
    # dequeue would BLOCK if empty, using a mutex + condition
    # variables; the operation sequences given here are guaranteed
    # well-formed, so no actual blocking is ever required.) Print one
    # line of output for each "dequeue" or "size" call.
    for _ in range(q):
        line = input().split()
        # parse "line" into an operation name and its arguments here


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [capacity, q] = data[0].split(' ').map(Number);

// Write your solution here.
// Read q operation lines, each starting with one of: enqueue <val>,
// dequeue, size. Implement a capacity-bounded FIFO queue. (In a
// real multi-threaded system, enqueue would BLOCK if full and
// dequeue would BLOCK if empty, using a mutex + condition
// variables; the operation sequences given here are guaranteed
// well-formed, so no actual blocking is ever required.) Print one
// line of output for each "dequeue" or "size" call.
for (let i = 0; i < q; i++) {
  const parts = data[1 + i].split(' ');
  // parse "parts" into an operation name and its arguments here
}

```

## Sample test cases

**Test 1**

Input:

```
2 6
enqueue 1
size
enqueue 2
size
dequeue
dequeue
```

Expected output:

```
1
2
1
2
```
**Test 2**

Input:

```
3 5
enqueue 5
enqueue 6
enqueue 7
dequeue
size
```

Expected output:

```
5
2
```

