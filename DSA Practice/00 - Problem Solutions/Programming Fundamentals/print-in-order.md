# Print in Order

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: concurrency, threads, synchronization · Category: Programming Fundamentals

> Brute force to optimized: spinning on a shared counter versus blocking on semaphores that release each step in order.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/print-in-order  
Code editor: https://algorithmxlr8.io/solve-dsa/print-in-order

## 1. Problem Statement

**Problem Summary:** Three threads call first(), second() and third() on the same object in an unknown order. Make sure the prints always come out as "firstsecondthird".

| Aspect | Detail |
|---|---|
| Input | Three threads that start in any order |
| Output | Always "firstsecondthird" |
| Key Insight | Each step waits for a signal from the step before it |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Thread B must run after thread A" | A happens before relationship, built with a semaphore, latch or event |
| The start order is unknown | Waiting must block, not assume an order |
| Exactly three fixed steps | Two one time gates are enough |

---

## 3. Understand the Problem

We cannot control when each thread starts. What we can control is when each method is allowed to print. first() can always print right away. second() must wait until first() is done, and third() must wait until second() is done. So we need two gates that start closed: first() opens gate 1 after printing, second() waits for gate 1, prints, then opens gate 2, and third() waits for gate 2 before printing.

> **Analogy: A Relay Race**
> 
> In a relay race the second runner cannot start until the baton arrives, no matter how early they reach the track. The baton handover is the signal. Semaphores play the role of the baton between first(), second() and third().

---

## 4. Understand with Examples

### Example: Threads start in the order 1, 2, 3

first() prints and opens gate 1, second() passes it and opens gate 2, third() passes gate 2. Output: firstsecondthird.

### Example: Threads start in the order 3, 2, 1

third() blocks on gate 2 and second() blocks on gate 1. first() prints and opens gate 1, which wakes second(), which opens gate 2 and wakes third(). Output: firstsecondthird.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Correctness cannot depend on the start order, so every wait must truly block until a condition holds.  
>   
> Observation 2: There are only two dependencies: first before second, and second before third.  
>   
> Observation 3: Busy waiting (looping on a flag) works logically but burns CPU and needs memory visibility guarantees.

The clean answer is a blocking primitive that starts closed and is opened exactly once.

---

## 6. Brute Force Solution

Keep a shared counter that says which step may run next. Each method spins in a loop until the counter equals its step number, prints, then increments the counter. The counter must be volatile or atomic so other threads see the change.

**python**

```python
import threading


class Foo:
    def __init__(self):
        self.step = 1

    def first(self, printFirst):
        printFirst()
        self.step = 2

    def second(self, printSecond):
        while self.step != 2:
            pass
        printSecond()
        self.step = 3

    def third(self, printThird):
        while self.step != 3:
            pass
        printThird()
```

**java**

```java
class Foo {
    private volatile int step = 1;

    public Foo() {}

    public void first(Runnable printFirst) throws InterruptedException {
        printFirst.run();
        step = 2;
    }

    public void second(Runnable printSecond) throws InterruptedException {
        while (step != 2) { Thread.onSpinWait(); }
        printSecond.run();
        step = 3;
    }

    public void third(Runnable printThird) throws InterruptedException {
        while (step != 3) { Thread.onSpinWait(); }
        printThird.run();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Foo {
    atomic<int> step{1};
public:
    Foo() {}

    void first(function<void()> printFirst) {
        printFirst();
        step = 2;
    }

    void second(function<void()> printSecond) {
        while (step.load() != 2) this_thread::yield();
        printSecond();
        step = 3;
    }

    void third(function<void()> printThird) {
        while (step.load() != 3) this_thread::yield();
        printThird();
    }
};
```

### Why the code is written this way

- The counter encodes which step is allowed to run.
- volatile in Java and atomic in C++ make the update visible to the waiting threads.
- Each waiting thread keeps checking in a loop, which is called busy waiting.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(1) work per method, but waiting threads keep the CPU busy the whole time they wait.  
> **Space:** O(1).

**Limitation:** spinning wastes CPU cycles and, without proper volatile or atomic variables, is easy to get wrong. A blocking primitive lets waiting threads sleep until they are needed.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Replace the spinning with blocking signals. Create two gates that start closed: a semaphore with 0 permits, a CountDownLatch of 1, or a threading.Event. first() prints and releases gate 1. second() acquires gate 1 (sleeping until it is released), prints, and releases gate 2. third() acquires gate 2 and prints. The operating system wakes each waiting thread only when its gate opens.

Two closed gates express exactly the two "happens before" rules, with no CPU wasted on waiting.

---

## 9. Optimized Solution

### Dry run for threads started in the order 3, 1, 2

| Event | gate1 | gate2 | Printed so far |
|---|---|---|---|
| third() starts, waits on gate2 | closed | closed |  |
| first() prints, opens gate1 | open | closed | first |
| second() passes gate1, prints, opens gate2 | used | open | firstsecond |
| third() wakes, passes gate2, prints | used | used | firstsecondthird |

**python**

```python
import threading


class Foo:
    def __init__(self):
        self.done_first = threading.Event()
        self.done_second = threading.Event()

    def first(self, printFirst):
        printFirst()
        self.done_first.set()

    def second(self, printSecond):
        self.done_first.wait()
        printSecond()
        self.done_second.set()

    def third(self, printThird):
        self.done_second.wait()
        printThird()
```

**java**

```java
import java.util.concurrent.Semaphore;

class Foo {
    private final Semaphore afterFirst = new Semaphore(0);
    private final Semaphore afterSecond = new Semaphore(0);

    public Foo() {}

    public void first(Runnable printFirst) throws InterruptedException {
        printFirst.run();
        afterFirst.release();
    }

    public void second(Runnable printSecond) throws InterruptedException {
        afterFirst.acquire();
        printSecond.run();
        afterSecond.release();
    }

    public void third(Runnable printThird) throws InterruptedException {
        afterSecond.acquire();
        printThird.run();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Foo {
    mutex m;
    condition_variable cv;
    int step = 1;
public:
    Foo() {}

    void first(function<void()> printFirst) {
        unique_lock<mutex> lock(m);
        printFirst();
        step = 2;
        cv.notify_all();
    }

    void second(function<void()> printSecond) {
        unique_lock<mutex> lock(m);
        cv.wait(lock, [this] { return step == 2; });
        printSecond();
        step = 3;
        cv.notify_all();
    }

    void third(function<void()> printThird) {
        unique_lock<mutex> lock(m);
        cv.wait(lock, [this] { return step == 3; });
        printThird();
    }
};
```

### Why This Works

A thread blocked on a closed gate cannot continue until the previous step opens it. first() never waits, so it always prints first. second() can only pass after first() has printed, and third() can only pass after second() has printed, whatever order the threads start in. Releasing a semaphore or setting an event also publishes the memory writes made before it, so visibility is handled for us.

> **Time and Space Complexity**
> 
> **Time:** O(1) work per method; waiting threads sleep instead of spinning.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Busy waiting on a shared counter | O(1) work, CPU burned while waiting | O(1) | Mention it to show you know why it is wasteful. |
| Semaphores, events or a latch | O(1) | O(1) | Recommended: blocking and clearly correct. |
| Mutex with a condition variable | O(1) | O(1) | Also good, especially in C++. |

---

## 11. Key Takeaways

Ordering threads is about building "happens before" edges. Each edge is a signal that starts closed and is opened by the earlier step, and the later step blocks on it.

### Common Mistakes

- Using a plain boolean without volatile or atomic, so the waiting thread never sees the update.
- Waiting on a condition variable without a predicate, which breaks on spurious wake ups.
- Assuming threads start in the order they are created.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Threads start in order 1, 2, 3 | No thread ever blocks. |
| Threads start in order 3, 2, 1 | Both second and third block until first runs. |
| first() runs long before the others start | The gate stays open, so second() passes immediately. |

### Interview Tips

Name the primitive you use and say what its initial state means, for example "a semaphore with zero permits is a closed gate". It shows you understand the mechanism, not just the API.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"now the three methods are called repeatedly in a loop"**, think: Print FooBar Alternately, where gates must be closed again after each round, so use semaphores that are acquired and released every iteration.

### Interview Follow-up Questions

- How would you print "foobar" n times with two threads (Print FooBar Alternately)?
- Why is a condition variable wait usually written inside a loop or with a predicate?
- What goes wrong if you use a non volatile flag in Java?

### Pattern Connections

- Print FooBar Alternately (repeated ordering between two threads).
- Print Zero Even Odd (three way coordination).
- Building H2O (barrier style synchronisation).

> **Complexity Summary**
> 
> Busy waiting wastes CPU while waiting; blocking signals give O(1) work per method with sleeping waiters.

---

## 12. Final Summary

- **Pattern:** thread ordering with signals.
- **Gates:** one after first(), one after second().
- **Tools:** Semaphore(0), Event, CountDownLatch or condition variable.
- **Cost:** O(1) per call.

---

# Practice in the code editor

## Problem

Suppose we have a class:

public class Foo {
  public void first() { print("first"); }
  public void second() { print("second"); }
  public void third() { print("third"); }
}

The same instance of Foo will be passed to three different threads. Thread A will call first(), thread B will call second(), and thread C will call third(). Design a mechanism and modify the program to ensure that second() is executed after first(), and third() is executed after second().

The threads may be started in any order, and the operating system can switch between them at any moment. Your synchronisation must make the output correct for every possible schedule.

On this website the threads are simulated: the input tells you the order in which the threads are started, and your program must print what the correctly synchronised program prints.

Input format: one line with three integers, a permutation of 1, 2 and 3. Value 1 is the thread that calls first(), 2 calls second() and 3 calls third(), listed in the order the threads start.

Output format: the single line printed by the synchronised program.

## Examples

**Example 1**

```
Input:  nums = [1,2,3]
Output: "firstsecondthird"
```

Thread A calls first(), thread B calls second() and thread C calls third(). The output is "firstsecondthird".
**Example 2**

```
Input:  nums = [1,3,2]
Output: "firstsecondthird"
```

Thread C starts before thread B, but third() must wait until second() has run, so the output is still "firstsecondthird".

## Constraints

- `nums is a permutation of [1, 2, 3].`

## Hints

<details><summary>Hint 1</summary>

second() must block until first() has finished.

</details>

<details><summary>Hint 2</summary>

Use one signal per step: a semaphore, an event or a latch that starts closed.

</details>

<details><summary>Hint 3</summary>

first() opens the first gate, second() waits on it and then opens the second gate.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
1 2 3
```

Expected output:

```
firstsecondthird
```
**Test 2**

Input:

```
1 3 2
```

Expected output:

```
firstsecondthird
```

