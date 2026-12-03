# Implement Stack using Queues

Difficulty: **Beginner** · Level 4 · 9 min read · Tags: design, stack, queue · Category: Data Structure Design

> Brute force to optimized: two queues rebuilt on every push versus a single queue rotated in place to keep the newest element at the front.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/implement-stack-using-queues  
Code editor: https://algorithmxlr8.io/solve-dsa/implement-stack-using-queues

## 1. Problem Statement

**Problem Summary:** Implement a Last-In-First-Out (LIFO) stack using only the standard operations of a queue (push to the back, pop from the front, peek the front, and check if empty). The implemented stack should support push, pop (removing and returning the top element), top (returning the top element without removing it), and empty.

![](../images/implement-stack-using-queues/1785417548848-902252589.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of push, pop, top, empty operations |
| Output | Stack-correct (LIFO) results for pop and top, using only queue primitives internally |
| Goal | Simulate LIFO behavior using only FIFO-supporting queue operations |
| Constraints | At most 100 calls to push, pop, top, and empty |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Implement X using only Y's primitive operations" | Simulate the target structure's behavior by cleverly rearranging elements using only the allowed primitive's operations |
| LIFO (stack) needed, FIFO (queue) provided | Rotate the queue after each push so the newest element ends up at the front, mimicking LIFO order |

---

## 3. Understand the Problem

A queue naturally returns elements in the order they were inserted (FIFO), while a stack must return the MOST RECENTLY inserted element first (LIFO). The core challenge is making the newest element accessible from the queue's front, which only naturally exposes the OLDEST element.

> **Analogy: Turning a Line at a Buffet into a Stack of Plates**
> 
> Picture people queuing for food, always served in arrival order. To make the MOST RECENT arrival get served first instead (like a stack of plates, last one placed is first one taken), each new arrival could cut to the front by having everyone else briefly step behind them, one at a time.

![](../images/implement-stack-using-queues/1785417550779-876120406.png)

*After pushing, rotating the queue so all older elements move behind the new one makes it act like a stack push*

---

## 4. Understand with Examples

### Example: push(1), push(2), top(), pop(), empty()

Results: null, null, 2, 2, false. After pushing 1 then 2, top() returns 2 (the most recent), pop() removes and returns 2, and empty() is false since 1 remains.

---

## 5. How Should We Think?

Before using two queues to shuffle elements around on every operation, notice that a SINGLE queue suffices if, immediately after pushing a new element to its back, the queue is rotated so that new element moves all the way to the front, at the cost of making push O(n) instead of O(1).

> 💡 **Building the Intuition**
> 
> Observation 1: A queue naturally exposes its OLDEST element at the front, but a stack needs its NEWEST element accessible instead.  
>   
> Observation 2: If, right after pushing a new element to the back of the queue, every OTHER element (all the ones pushed before it) is individually dequeued from the front and immediately re-enqueued to the back, the new element ends up at the very front after exactly (queue size - 1) such rotations.  
>   
> Observation 3: Once this rotation is done after every push, the front of the queue ALWAYS holds the most recently pushed element, so pop() and top() become simple, direct queue-front operations.  
>   
> Observation 4: This trades an O(1) push (as a queue) for an O(n) push (as a stack), but keeps pop and top at O(1), a valid and common trade-off depending on which operation is more frequent.

This leads to maintaining a single queue, and after every push, rotating it by (current size - 1) positions so the newly pushed element ends up at the front, making pop and top simple front-of-queue operations.

---

## 6. Brute Force Solution

Use TWO queues: push new elements into a fresh, empty queue, then move all existing elements from the old queue into the new one, making the new one's front hold the just-pushed element. Swap the two queues afterward.

### Step by step algorithm

- To push x: enqueue x into an initially empty second queue.
- Move every element from the original queue into the second queue, one at a time (dequeue from queue1, enqueue into queue2).
- Swap the names/roles of queue1 and queue2, so queue1 (the "active" one) now has x at its front.

**python**

```python
from collections import deque

class MyStackBrute:
    def __init__(self):
        self.q1 = deque()

    def push(self, x):
        q2 = deque()
        q2.append(x)
        while self.q1:
            q2.append(self.q1.popleft())            # move everything into q2, behind x
        self.q1 = q2                                  # x is now at the front

    def pop(self):
        return self.q1.popleft()

    def top(self):
        return self.q1[0]

    def empty(self):
        return len(self.q1) == 0
```

**java**

```java
import java.util.*;

class MyStackBrute {
    Queue<Integer> q1 = new LinkedList<>();

    void push(int x) {
        Queue<Integer> q2 = new LinkedList<>();
        q2.add(x);
        while (!q1.isEmpty()) q2.add(q1.poll());     // move everything into q2, behind x
        q1 = q2;                                        // x is now at the front
    }

    int pop() { return q1.poll(); }
    int top() { return q1.peek(); }
    boolean empty() { return q1.isEmpty(); }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyStackBrute {
public:
    queue<int> q1;

    void push(int x) {
        queue<int> q2;
        q2.push(x);
        while (!q1.empty()) { q2.push(q1.front()); q1.pop(); }  // move everything into q2, behind x
        q1 = q2;                                                  // x is now at the front
    }

    int pop() { int v = q1.front(); q1.pop(); return v; }
    int top() { return q1.front(); }
    bool empty() { return q1.empty(); }
};
```

### Why the code is written this way

- Using a second queue makes the "new element goes to the front" logic straightforward to reason about.
- It requires maintaining and swapping two queue objects, slightly more bookkeeping than necessary.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) per push (moving all existing elements), O(1) for pop, top, empty.  
> **Space:** O(n) for the queue(s).

**Limitation:** this is already an accepted, efficient approach; the single-queue version below achieves the identical time complexity with slightly less bookkeeping, using in-place rotation instead of a second queue.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why a second queue is not strictly necessary: the same "new element ends up at the front" effect can be achieved with just ONE queue, by rotating it in place immediately after the push.  
>   
> The single-queue rotation trick: after pushing x to the back of the (only) queue, dequeue and immediately re-enqueue every element that was in the queue BEFORE x (there are exactly size-1 of them), which cycles x around to the front.  
>   
> Why this is equivalent: rotating a queue by moving its front element to its back, repeated (size-1) times, has the same net effect as building a second queue with x first and then appending everyone else, just without the extra queue object.  
>   
> The core idea: maintain exactly one queue; after every push, rotate it so the new element becomes the front.

Maintain a single queue. On push, enqueue the new value, then dequeue-and-immediately-re-enqueue every one of the OTHER (size-1) elements, cycling the new value to the front. pop, top, and empty operate directly on the front of this single queue.

---

## 9. Optimized Solution

### Dry run for push(1), push(2)

| Operation | Queue state (front to back) |
|---|---|
| push(1) | [1] (nothing to rotate, only one element) |
| push(2) | enqueue 2: [1,2]; rotate 1 time (move 1 to the back): [2,1] |

![](../images/implement-stack-using-queues/1785417553795-552012288.png)

*A single queue, rotated after every push, keeps the newest element at the front*

**python**

```python
from collections import deque

class MyStack:
    def __init__(self):
        self.q = deque()

    def push(self, x):
        self.q.append(x)
        for _ in range(len(self.q) - 1):              # rotate size-1 times
            self.q.append(self.q.popleft())

    def pop(self):
        return self.q.popleft()

    def top(self):
        return self.q[0]

    def empty(self):
        return len(self.q) == 0
```

**java**

```java
import java.util.*;

class MyStack {
    Queue<Integer> q = new LinkedList<>();

    void push(int x) {
        q.add(x);
        for (int i = 0; i < q.size() - 1; i++) {         // rotate size-1 times
            q.add(q.poll());
        }
    }

    int pop() { return q.poll(); }
    int top() { return q.peek(); }
    boolean empty() { return q.isEmpty(); }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyStack {
public:
    queue<int> q;

    void push(int x) {
        q.push(x);
        for (int i = 0; i < (int)q.size() - 1; i++) {     // rotate size-1 times
            q.push(q.front());
            q.pop();
        }
    }

    int pop() { int v = q.front(); q.pop(); return v; }
    int top() { return q.front(); }
    bool empty() { return q.empty(); }
};
```

### Why This Works

Rotating the queue by exactly (size - 1) positions right after a push moves every element that existed before the push to the back, in their original relative order, while the just-pushed element ends up at the front. This guarantees the queue's front always holds the most recently pushed element, exactly matching stack (LIFO) semantics, while pop, top, and empty remain simple, direct, O(1) queue-front operations.

> **Time and Space Complexity**
> 
> **Time:** O(n) per push (the rotation), O(1) for pop, top, and empty.  
> **Space:** O(n) for the single queue.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Two queues, rebuild on push | O(n) push, O(1) pop/top/empty | O(n) | Correct and clear, but uses an extra queue object. |
| One queue, rotate on push | O(n) push, O(1) pop/top/empty | O(n) | The expected, slightly more elegant single-queue solution. |

---

## 11. Key Takeaways

Implement Stack using Queues is a foundational "simulate one structure's behavior using another's primitives" problem, showing how a rotation trick can convert FIFO order into LIFO order using a single queue.

### Common Mistakes

- Rotating the wrong number of times (should be exactly size-1, not size), which would leave the new element in the wrong position.
- Forgetting that this approach makes push expensive (O(n)) in exchange for cheap pop/top, an intentional and acceptable trade-off here.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Only one push before checking empty | empty() correctly returns false. |
| pop() called until the queue is empty | empty() correctly returns true afterward. |

### Interview Tips

Explicitly stating the push/pop cost trade-off (expensive push, cheap pop, versus the reverse if rotating on pop instead) shows awareness that both variants are valid design choices depending on the expected usage pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"implement X using only Y's operations"**, think: simulate the missing capability by strategically rearranging elements using only the allowed primitive operations.

### Interview Follow-up Questions

- How would you instead make push O(1) and pop/top O(n) (rotating on pop instead of push)?
- How would you implement a queue using only two stacks, the converse problem?

### Pattern Connections

- Implement Queue using Stacks, the converse problem using the opposite pair of structures.
- Any "simulate structure A using only structure B's primitives" design problem.

> **Complexity Summary**
> 
> Both the two-queue and single-queue approaches achieve the same O(n) push, O(1) pop/top/empty complexity; the single-queue version is simply a more compact implementation of the same rotation idea.

---

## 12. Final Summary

- **Pattern:** simulate a LIFO stack using only FIFO queue operations, via rotation.
- **Core Idea:** after every push, rotate the single queue by (size-1) positions so the new element ends up at the front, making pop/top trivial.
- **Time:** O(n) per push, O(1) for pop, top, and empty, for both approaches.
- **Space:** O(n) for both.
- **Most Important Observation:** rotating the queue right after each push is what converts FIFO order into LIFO order.
- **Interview Difficulty:** a classic, accessible "simulate one structure with another" design problem.
- **One line memory trick:** push, then rotate size-1 times so the new element leads.

---

# Practice in the code editor

## Problem

Implement a last in first out (LIFO) stack using only two queues. The implemented stack should support all the functions of a normal stack (push, top, pop and empty).

Implement the MyStack class:
- void push(int x) pushes element x to the top of the stack.
- int pop() removes the element on the top of the stack and returns it.
- int top() returns the element on the top of the stack without removing it.
- boolean empty() returns true if the stack is empty, false otherwise.

Notes:
- You must use only standard operations of a queue, which means that only push to back, peek/pop from front, size and is empty operations are valid.
- Depending on your language, the queue may not be supported natively. You may simulate a queue using a list or deque (double-ended queue) as long as you use only a queue's standard operations.
- All the calls to pop and top are valid, so they are never made on an empty stack.

Follow-up: can you implement the stack using only one queue?

Input format: the first line contains an integer q, the number of operations. Each of the next q lines contains one operation: push x, pop, top or empty.

Output format: print one line for every operation, in order. A push prints null, pop and top print the returned value, and empty prints true or false.

## Examples

**Example 1**

```
Input:  ["push 1","push 2","top","pop","empty"]
Output: [null,null,2,2,false]
```

push(1) and push(2) print null and leave the stack as [1, 2] with 2 on top.
top() returns 2.
pop() returns 2 and leaves [1].
empty() returns false.

## Constraints

- `1 <= x <= 9`
- `At most 100 calls will be made to push, pop, top and empty`
- `All the calls to pop and top are valid`

## Hints

<details><summary>Hint 1</summary>

Maintain a single queue.

</details>

<details><summary>Hint 2</summary>

After pushing, rotate the queue by (current size - 1) so the new element moves to the front.

</details>

<details><summary>Hint 3</summary>

pop, top, and empty then operate directly on the front of the queue.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;
    cin.ignore();

    // Write your solution here.
    // For each operation, print the result ("null" for push).

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int q = Integer.parseInt(sc.nextLine().trim());

        // Write your solution here.
        // For each operation, print the result ("null" for push).
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # For each operation, print the result ("null" for push).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// For each operation, print the result ("null" for push).

```

## Sample test cases

**Test 1**

Input:

```
5
push 1
push 2
top
pop
empty
```

Expected output:

```
null
null
2
2
false
```

