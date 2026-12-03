# Implement Queue using Stacks

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: queues · Category: Queues

> Brute force to optimized: a plain list versus two stacks with lazy transfer, achieving amortized O(1) FIFO behavior using only LIFO primitives.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/implement-queue-using-stacks  
Code editor: https://algorithmxlr8.io/solve-dsa/implement-queue-using-stacks

## 1. Problem Statement

Implement a first-in-first-out (FIFO) queue using only TWO stacks. The implemented queue should support push(x) (add to the back), pop() (remove and return the front), peek() (return the front without removing it), and empty() (check if the queue has no elements).

![](../images/implement-queue-using-stacks/1785054531895-879269233.png)

*Two stacks: one for incoming pushes, one for outgoing pops, with an occasional transfer between them that effectively reverses order twice back to FIFO*

| Aspect | Detail |
|---|---|
| Input | A sequence of push/pop/peek/empty calls |
| Output | For each pop or peek call, the corresponding value; for empty, a boolean |
| Goal | Correctly simulate FIFO (queue) behavior using ONLY stack (LIFO) operations, ideally with amortized O(1) per operation |
| Constraints | 1 <= x <= 9; at most 100 calls to push, pop, peek, and empty; all calls to pop and peek are valid (the queue is non-empty) |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A stack reverses order (LIFO); a queue preserves order (FIFO) | Reversing TWICE restores the original order, suggesting two stacks used in sequence |
| Both push AND pop need to remain efficient overall | Only transferring between the two stacks when strictly necessary (not on every operation) keeps the AMORTIZED cost low |

---

## 3. Understand the Problem

A single stack naturally reverses the order elements come out in; using TWO stacks in sequence (pushing everything from one into the other) reverses that order back again, which is exactly how FIFO behavior can be recovered using only LIFO primitives.

> **Analogy: Unloading a Stack of Plates, Then Restacking Them in Reverse**
> 
> Imagine plates stacked one on top of another as they arrive (newest always on top, like a stack). To serve them in the ORIGINAL arrival order (oldest first, like a queue), the entire stack can be picked up one plate at a time and restacked onto a SECOND pile; this naturally flips the order, putting the oldest plate on top of the new pile, ready to be served first.

![](../images/implement-queue-using-stacks/1785054533814-7800846.png)

*Pushes always go to the "in" stack; a transfer to the "out" stack (reversing order) only happens when "out" is completely empty, letting many pops share one transfer*

---

## 4. Understand with Examples

### Example: push(1), push(2), peek(), pop(), empty()

| Call | inStack | outStack | Result |
|---|---|---|---|
| push(1) | [1] | [] | - |
| push(2) | [1,2] | [] | - |
| peek() | [] | [2,1] (transferred, reversed) | 1 (outStack's top) |
| pop() | [] | [2] | 1 (removed from outStack's top) |
| empty() | [] | [2] | false (outStack still has 2) |

---

## 5. How Should We Think?

Before transferring elements between the two stacks on EVERY single operation (correct, but wasteful), notice that a transfer only needs to happen when the "out" stack is COMPLETELY empty, letting many pops share the cost of a single transfer.

> 💡 **Building the Intuition**
> 
> Observation 1: A single stack naturally serves elements in REVERSE order of insertion (LIFO); pouring an entire stack's contents into a SECOND stack reverses that order AGAIN, restoring the original (FIFO) order.  
>   
> Observation 2: All new pushes can simply go onto the "in" stack, without needing to touch the "out" stack at all.  
>   
> Observation 3: A transfer from "in" to "out" is only NEEDED when "out" is empty (nothing left to pop/peek from); if "out" still has elements, they are ALREADY in the correct order from a previous transfer, and popping directly from "out" is immediately correct.  
>   
> Observation 4: Delaying the transfer until it is strictly necessary means each individual element is moved from "in" to "out" AT MOST ONCE over its entire lifetime, even though a single transfer might move MANY elements at once.

This is the classic "two stacks simulate a queue" technique: pushes always go to "in"; pops/peeks come from "out," refilled via a full transfer from "in" only when "out" is empty.

---

## 6. Brute Force Solution

Use a single plain list, always kept in the correct FIFO order directly, removing from the front on pop (accepting the O(n) cost of shifting elements).

### Step by step algorithm

- push(x) appends to the end of the list.
- pop() and peek() operate on the FRONT of the list (index 0), with pop() requiring an O(n) shift to remove it.

**python**

```python
class MyQueue:
    def __init__(self):
        self.items = []                                                    # a plain list, always kept in FIFO order directly

    def push(self, x):
        self.items.append(x)

    def pop(self):
        return self.items.pop(0)                                          # remove from the FRONT: O(n) shift on a plain list

    def peek(self):
        return self.items[0]

    def empty(self):
        return len(self.items) == 0


if __name__ == "__main__":
    q = MyQueue()
    q.push(1)
    q.push(2)
    print(q.peek())
    print(q.pop())
    print(q.empty())
```

**java**

```java
import java.util.*;

public class Main {
    class MyQueue {
        List<Integer> items = new ArrayList<>();                                    // a plain list, always kept in FIFO order directly

        void push(int x) {
            items.add(x);
        }

        int pop() {
            return items.remove(0);                                                    // remove from the FRONT: O(n) shift on a plain list
        }

        int peek() {
            return items.get(0);
        }

        boolean empty() {
            return items.isEmpty();
        }
    }

    public static void main(String[] args) {
        MyQueue q = new MyQueue();
        q.push(1);
        q.push(2);
        System.out.println(q.peek());
        System.out.println(q.pop());
        System.out.println(q.empty());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyQueue {
public:
    vector<int> items;                                                              // a plain vector, always kept in FIFO order directly

    void push(int x) {
        items.push_back(x);
    }

    int pop() {
        int front = items.front();
        items.erase(items.begin());                                                   // remove from the FRONT: O(n) shift on a plain vector
        return front;
    }

    int peek() {
        return items.front();
    }

    bool empty() {
        return items.empty();
    }
};

int main() {
    MyQueue q;
    q.push(1);
    q.push(2);
    cout << q.peek() << endl;
    cout << q.pop() << endl;
    cout << boolalpha << q.empty() << endl;
    return 0;
}
```

### Why the code is written this way

- A plain list naturally preserves insertion order, making peek() and pop() from the front conceptually simple.
- This does not actually use "only two stacks" as the problem specifically asks; it is included here purely as a correctness baseline, since the problem's CONSTRAINT is really about which primitive operations are allowed, not about achieving a faster asymptotic complexity.

---

## 7. Analyze the Brute Force

Correctly implements FIFO behavior directly, since a plain list naturally preserves insertion order.

> **Time and Space Complexity**
> 
> **Time:** O(1) for push, O(n) for pop (shifting all remaining elements after removing the front).  
> **Space:** O(n), for the list.

**Limitation:** this does not satisfy the problem's specific constraint of using ONLY stack operations (push/pop/top on a LIFO structure); the two-stack technique achieves the same FIFO behavior using only stacks, with AMORTIZED O(1) per operation.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Since the problem specifically requires using only stacks, maintain two: "in" (for pushing) and "out" (for popping/peeking). Push always goes to "in." Before a pop or peek, if "out" is empty, transfer EVERYTHING from "in" to "out" (popping each from "in" and pushing it onto "out"), which reverses their order back to correct FIFO order. Then pop/peek directly from "out."

Maintain inStack and outStack. push(x): push onto inStack. A shared helper: if outStack is empty, pop everything from inStack, pushing each onto outStack (reversing order). pop(): run the helper, then pop from outStack. peek(): run the helper, then read outStack's top. empty(): both stacks are empty.

---

## 9. Optimized Solution

Use two stacks: "in" for pushes, "out" for pops/peeks, transferring only when "out" is empty.

### Dry run for push(1), push(2), push(3), pop(), push(4), pop()

| Call | inStack | outStack | Result |
|---|---|---|---|
| push(1) | [1] | [] | - |
| push(2) | [1,2] | [] | - |
| push(3) | [1,2,3] | [] | - |
| pop() | [] | [3,2] (transferred) | 1 |
| push(4) | [4] | [3,2] | - |
| pop() | [4] | [3] | 2 (outStack still had entries: NO new transfer needed) |

> **Final answer**
> 
> FIFO order is correctly maintained: 1, then 2, matching what a true queue would return, despite using only stack operations internally.

**python**

```python
class MyQueue:
    def __init__(self):
        self.in_stack = []                                                  # newly pushed elements land here, newest on top
        self.out_stack = []                                                 # reversed-order elements, oldest on top, ready to pop

    def _transfer_if_needed(self):
        if not self.out_stack:                                             # only refill out_stack once it is COMPLETELY empty
            while self.in_stack:
                self.out_stack.append(self.in_stack.pop())                 # reversing in_stack's order into out_stack

    def push(self, x):
        self.in_stack.append(x)

    def pop(self):
        self._transfer_if_needed()
        return self.out_stack.pop()

    def peek(self):
        self._transfer_if_needed()
        return self.out_stack[-1]

    def empty(self):
        return not self.in_stack and not self.out_stack


if __name__ == "__main__":
    q = MyQueue()
    q.push(1)
    q.push(2)
    print(q.peek())
    print(q.pop())
    print(q.empty())
```

**java**

```java
import java.util.*;

public class Main {
    class MyQueue {
        Deque<Integer> inStack = new ArrayDeque<>();                                  // newly pushed elements land here, newest on top
        Deque<Integer> outStack = new ArrayDeque<>();                                 // reversed-order elements, oldest on top, ready to pop

        void transferIfNeeded() {
            if (outStack.isEmpty()) {                                                    // only refill outStack once it is COMPLETELY empty
                while (!inStack.isEmpty()) {
                    outStack.push(inStack.pop());                                            // reversing inStack's order into outStack
                }
            }
        }

        void push(int x) {
            inStack.push(x);
        }

        int pop() {
            transferIfNeeded();
            return outStack.pop();
        }

        int peek() {
            transferIfNeeded();
            return outStack.peek();
        }

        boolean empty() {
            return inStack.isEmpty() && outStack.isEmpty();
        }
    }

    public static void main(String[] args) {
        MyQueue q = new MyQueue();
        q.push(1);
        q.push(2);
        System.out.println(q.peek());
        System.out.println(q.pop());
        System.out.println(q.empty());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyQueue {
public:
    stack<int> inStack;                                                                    // newly pushed elements land here, newest on top
    stack<int> outStack;                                                                    // reversed-order elements, oldest on top, ready to pop

    void transferIfNeeded() {
        if (outStack.empty()) {                                                                // only refill outStack once it is COMPLETELY empty
            while (!inStack.empty()) {
                outStack.push(inStack.top());
                inStack.pop();                                                                    // reversing inStack's order into outStack
            }
        }
    }

    void push(int x) {
        inStack.push(x);
    }

    int pop() {
        transferIfNeeded();
        int front = outStack.top();
        outStack.pop();
        return front;
    }

    int peek() {
        transferIfNeeded();
        return outStack.top();
    }

    bool empty() {
        return inStack.empty() && outStack.empty();
    }
};

int main() {
    MyQueue q;
    q.push(1);
    q.push(2);
    cout << q.peek() << endl;
    cout << q.pop() << endl;
    cout << boolalpha << q.empty() << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(1) for push; O(1) AMORTIZED for pop and peek, since each element is transferred from "in" to "out" at most once over its lifetime.  
> **Space:** O(n), across both stacks combined.

### Why This Works

Popping everything off "in" (which is in reverse-of-insertion, LIFO order) and pushing it onto "out" reverses that order a SECOND time, restoring the original FIFO insertion order on "out." As long as "out" is non-empty, its top is ALREADY the correct next element to serve, so no new transfer is needed; only once "out" is fully drained does a new transfer (of whatever has accumulated on "in" since) become necessary.

| Case | What happens |
|---|---|
| push(x) | Always simply pushed onto "in," regardless of "out"'s state |
| pop()/peek() when "out" is non-empty | Directly operates on "out"'s top, no transfer needed |
| pop()/peek() when "out" is empty | A full transfer from "in" to "out" happens first, then the operation proceeds |

### Code walkthrough

- The transfer check ("if out is empty") is the single key optimization: transferring on EVERY call would still be correct, but far less efficient, since it would repeatedly re-reverse elements that were already correctly ordered.
- empty() must check BOTH stacks, since elements could currently be sitting in either one.
- The amortized analysis relies on each element being pushed onto "in" once, then moved to "out" at most once, then popped from "out" once: three total O(1) operations per element, however many pop() calls happen to trigger the transfer.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (plain list, front removal) | O(1) push, O(n) pop | O(n) | Correct FIFO behavior, but does not use only stack primitives |
| Optimized (two stacks, lazy transfer) | O(1) push, O(1) amortized pop/peek | O(n) | Achieves FIFO behavior using ONLY stack operations, as the problem requires |

---

## 11. Key Takeaways

Simulating a queue with stacks relies on the fact that reversing order TWICE restores the original order; delaying the second reversal (transfer) until strictly necessary, rather than doing it on every operation, is what achieves amortized O(1) performance.

### Common mistakes

- Transferring between the two stacks on EVERY push or pop call, which is correct but loses the amortized efficiency benefit entirely.
- Transferring even when "out" still has elements remaining, which would incorrectly interleave newer and older elements out of FIFO order.
- Forgetting that empty() must check BOTH stacks, not just one.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Popping right after several pushes with no prior pops | A single transfer moves everything at once, correctly ordering them |
| Alternating pushes and pops | Transfers happen only when "out" empties, potentially multiple smaller transfers over time |
| peek() called multiple times in a row | Only the FIRST call (if "out" was empty) triggers a transfer; subsequent peeks reuse the same "out" top |

### Interview tips

- Explicitly stating the amortized analysis (each element moves through the system a bounded number of times total) demonstrates a complete understanding of WHY this achieves O(1) amortized time, not just that it happens to work.

> **If The Interviewer Says This, Think This**
> 
> "Implement a QUEUE using only STACKS" (or vice versa) points directly to the two-structure, lazy-transfer technique: reversing order twice restores the original order.

### Interview Follow-up Questions

- How would you implement a STACK using only two QUEUES (the mirror problem)? A similar two-structure technique applies, though it typically requires more work per push OR per pop (rather than an amortized split), since queues do not naturally reverse order the way stacks do.
- Why is the amortized complexity O(1), even though a single pop() call might trigger transferring MANY elements at once? Because each individual element is only EVER transferred once during its entire lifetime in the structure, so the TOTAL transfer work across all operations is bounded by the total number of elements, not by the number of pop() calls.
- How would you implement this using only ONE stack plus recursion (an alternative technique)? Recursively pop everything off the single stack down to the bottom element, insert the new element there, then push everything back, achieving the same FIFO order using function call stack space instead of an explicit second stack.

### Pattern Connections

- The foundational "two stacks reverse order twice to simulate a queue" technique, a specific application of stack manipulation directly relevant to understanding queue behavior at a deeper level.

> **Complexity Summary**
> 
> Brute force: O(1) push, O(n) pop; O(n) space.  
> Optimized (two stacks, lazy transfer): O(1) push, O(1) amortized pop/peek; O(n) space.

---

## 12. Final Summary

- **Pattern:** Two stacks with lazy transfer, simulating a queue
- **Core Idea:** Pushes always go to "in"; pops/peeks come from "out," refilled by a full transfer from "in" (reversing order back to FIFO) ONLY when "out" is empty
- **Time:** O(1) push, O(1) amortized pop/peek
- **Space:** O(n)
- **Most Important Observation:** Reversing order TWICE (once into "in," once transferring to "out") restores the original FIFO order; delaying the transfer until strictly necessary achieves amortized efficiency
- **Interview Difficulty:** Easy
- **One-line memory trick:** push -> "in"; pop/peek -> if "out" empty, dump all of "in" into "out"; then use "out"

---

# Practice in the code editor

## Problem

Implement a first in first out (FIFO) queue using only two stacks. The implemented queue should support all the functions of a normal queue (push, peek, pop and empty).

Implement the MyQueue class:
- void push(int x) pushes element x to the back of the queue.
- int pop() removes the element from the front of the queue and returns it.
- int peek() returns the element at the front of the queue without removing it.
- boolean empty() returns true if the queue is empty, false otherwise.

Notes:
- You must use only standard operations of a stack, which means only push to top, peek/pop from top, size and is empty operations are valid.
- Depending on your language, the stack may not be supported natively. You may simulate a stack using a list or deque (double-ended queue) as long as you use only a stack's standard operations.
- All the calls to pop and peek are valid, so they are never made on an empty queue.

Follow-up: can you implement the queue such that each operation is amortized O(1) time complexity? In other words, performing n operations will take overall O(n) time even if one of those operations may take longer.

Input format: the first line contains an integer q, the number of operations. Each of the next q lines contains one operation: push x, pop, peek or empty.

Output format: push prints nothing. For every pop and peek print the returned value on its own line, and for every empty print true or false on its own line, in the order of the operations.

## Examples

**Example 1**

```
Input:  ["push 1","push 2","peek","pop","empty"]
Output: 1
1
false
```

push(1): queue is [1].
push(2): queue is [1, 2] (leftmost is the front).
peek() returns 1.
pop() returns 1 and the queue becomes [2].
empty() returns false.
**Example 2**

```
Input:  ["push 1","push 2","push 3","pop","push 4","pop","pop","empty"]
Output: 1
2
3
false
```

After pushing 1, 2 and 3 the queue is [1, 2, 3]. pop() returns 1. push(4) gives [2, 3, 4]. The next two pops return 2 and 3, leaving [4], so empty() returns false.

## Constraints

- `1 <= x <= 9`
- `At most 100 calls will be made to push, pop, peek and empty`
- `All the calls to pop and peek are valid`

## Hints

<details><summary>Hint 1</summary>

Maintain two stacks: 'in' (for pushing) and 'out' (for popping/peeking).

</details>

<details><summary>Hint 2</summary>

push(x) always goes onto 'in'.

</details>

<details><summary>Hint 3</summary>

Before a pop() or peek(), if 'out' is empty, transfer everything from 'in' to 'out' (this reverses order back to correct FIFO order); then operate on 'out'.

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
    // Read q operation lines, each starting with one of: push <val>,
    // pop, peek, empty. Implement a FIFO queue using ONLY two stacks
    // (push always goes to "in"; pop/peek transfer everything from
    // "in" to "out" ONLY when "out" is empty, then operate on "out").
    // Print one line of output for each "pop", "peek", or "empty" call.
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
        int q = Integer.parseInt(sc.nextLine().trim());

        // Write your solution here.
        // Read q operation lines, each starting with one of: push <val>,
        // pop, peek, empty. Implement a FIFO queue using ONLY two stacks
        // (push always goes to "in"; pop/peek transfer everything from
        // "in" to "out" ONLY when "out" is empty, then operate on "out").
        // Print one line of output for each "pop", "peek", or "empty" call.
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
    q = int(input())

    # Write your solution here.
    # Read q operation lines, each starting with one of: push <val>,
    # pop, peek, empty. Implement a FIFO queue using ONLY two stacks
    # (push always goes to "in"; pop/peek transfer everything from
    # "in" to "out" ONLY when "out" is empty, then operate on "out").
    # Print one line of output for each "pop", "peek", or "empty" call.
    for _ in range(q):
        line = input().split()
        # parse "line" into an operation name and its arguments here


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// Read q operation lines, each starting with one of: push <val>,
// pop, peek, empty. Implement a FIFO queue using ONLY two stacks
// (push always goes to "in"; pop/peek transfer everything from
// "in" to "out" ONLY when "out" is empty, then operate on "out").
// Print one line of output for each "pop", "peek", or "empty" call.
for (let i = 0; i < q; i++) {
  const parts = data[1 + i].split(' ');
  // parse "parts" into an operation name and its arguments here
}

```

## Sample test cases

**Test 1**

Input:

```
5
push 1
push 2
peek
pop
empty
```

Expected output:

```
1
1
false
```
**Test 2**

Input:

```
8
push 1
push 2
push 3
pop
push 4
pop
pop
empty
```

Expected output:

```
1
2
3
false
```

