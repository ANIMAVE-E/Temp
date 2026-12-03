# Min Stack

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: an O(n) scan for getMin versus a parallel min stack that keeps the running minimum always immediately available.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/min-stack  
Code editor: https://algorithmxlr8.io/solve-dsa/min-stack

## 1. Problem Statement

Design a stack that supports push, pop, top, and retrieving the MINIMUM element, all in O(1) time. Implement the MinStack class: push(val) pushes a value; pop() removes the top element; top() gets the top element; getMin() retrieves the minimum element currently in the stack.

![](../images/min-stack/1785050612762-232243539.png)

*A second "min stack" runs alongside the main one, recording the minimum among everything pushed so far at each level*

| Aspect | Detail |
|---|---|
| Input | A sequence of push/pop/top/getMin operations |
| Output | For each top or getMin call, the corresponding value |
| Goal | Support ALL operations, including getMin, in O(1) time |
| Constraints | -2^31 <= val <= 2^31 - 1; pop, top, and getMin operations will always be called on a non-empty stack; at most 3*10^4 calls total |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| getMin() must run in O(1), not O(n) | The minimum needs to be tracked and updated INCREMENTALLY as values are pushed and popped, rather than recomputed from scratch each time |
| Both push AND pop must remain O(1) as well | A SECOND, parallel stack recording "the minimum so far at each level" keeps everything synchronized automatically, without any extra scanning |

---

## 3. Understand the Problem

A regular stack easily supports push, pop, and top in O(1), but naively finding the minimum requires scanning every element (O(n)); the challenge is maintaining constant-time access to the CURRENT minimum, even as elements are pushed and popped in any order.

> **Analogy: Keeping a Running "Lowest Score So Far" Sticky Note With Every New Entry**
> 
> Imagine stacking sheets of paper with numbers on them, and wanting to instantly know the lowest number among all the sheets currently in the stack, at any point. One trick: whenever a new sheet is added, also attach a small sticky note recording "the lowest number seen so far, INCLUDING this new sheet." When a sheet (and its sticky note) is removed, the sticky note now exposed on the NEW top sheet is automatically still correct, since it was computed at the time IT was added.

![](../images/min-stack/1785050615127-956031623.png)

*Popping both stacks together keeps the min stack perfectly synchronized: whatever is exposed after a pop is automatically the correct minimum for the remaining elements*

---

## 4. Understand with Examples

### Example: push(-2), push(0), push(-3), getMin(), pop(), top(), getMin()

| Operation | Main stack | Min stack | Result |
|---|---|---|---|
| push(-2) | [-2] | [-2] | - |
| push(0) | [-2,0] | [-2,-2] | - |
| push(-3) | [-2,0,-3] | [-2,-2,-3] | - |
| getMin() | - | - | -3 (min stack's top) |
| pop() | [-2,0] | [-2,-2] | - |
| top() | - | - | 0 (main stack's top) |
| getMin() | - | - | -2 (min stack's top, now correctly reflecting the remaining elements) |

---

## 5. How Should We Think?

Before recomputing the minimum from scratch on every getMin() call (an O(n) operation, too slow for the O(1) requirement), notice that a SECOND stack, updated in lockstep with the main one, can track the running minimum incrementally.

> 💡 **Building the Intuition**
> 
> Observation 1: Every time a value is pushed, the NEW minimum (considering everything currently in the stack) is either the new value itself, or whatever the minimum was just before this push, whichever is smaller.  
>   
> Observation 2: Recording this "minimum so far, at this level" alongside EVERY push (not just recomputing once) means the CURRENT minimum is always immediately available: it is simply whatever was recorded at the very top.  
>   
> Observation 3: When popping, removing BOTH the main stack's top AND the min stack's top together keeps them perfectly synchronized: whatever min-stack value is now exposed on top is EXACTLY the correct minimum for the remaining elements, since it was computed and recorded at exactly that point in history.  
>   
> Observation 4: This "parallel stack" trick avoids ever needing to rescan or search for the minimum, since it is always precomputed and immediately available at the top.

This is the parallel "min stack" technique: a second stack, updated in lockstep with the main one, always keeps the current minimum immediately available at its top.

---

## 6. Brute Force Solution

Use a single plain stack for all operations; for getMin(), scan the entire stack to find the smallest value each time it is called.

### Step by step algorithm

- push, pop, and top operate directly on a single plain stack, each in O(1).
- getMin() scans every element currently in the stack, returning the smallest one found.

**python**

```python
class MinStack:
    def __init__(self):
        self.stack = []

    def push(self, val):
        self.stack.append(val)

    def pop(self):
        self.stack.pop()

    def top(self):
        return self.stack[-1]

    def get_min(self):
        return min(self.stack)                                             # O(n) scan every time the minimum is asked for


if __name__ == "__main__":
    ms = MinStack()
    ms.push(-2)
    ms.push(0)
    ms.push(-3)
    print(ms.get_min())
    ms.pop()
    print(ms.top())
    print(ms.get_min())
```

**java**

```java
import java.util.*;

public class Main {
    class MinStack {
        List<Integer> stack = new ArrayList<>();

        void push(int val) { stack.add(val); }
        void pop() { stack.remove(stack.size() - 1); }
        int top() { return stack.get(stack.size() - 1); }

        int getMin() {
            int min = stack.get(0);
            for (int v : stack) min = Math.min(min, v);                            // O(n) scan every time the minimum is asked for
            return min;
        }
    }

    public static void main(String[] args) {
        MinStack ms = new MinStack();
        ms.push(-2);
        ms.push(0);
        ms.push(-3);
        System.out.println(ms.getMin());
        ms.pop();
        System.out.println(ms.top());
        System.out.println(ms.getMin());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MinStack {
public:
    vector<int> stack;

    void push(int val) { stack.push_back(val); }
    void pop() { stack.pop_back(); }
    int top() { return stack.back(); }

    int getMin() {
        int mn = stack[0];
        for (int v : stack) mn = min(mn, v);                                      // O(n) scan every time the minimum is asked for
        return mn;
    }
};

int main() {
    MinStack ms;
    ms.push(-2);
    ms.push(0);
    ms.push(-3);
    cout << ms.getMin() << endl;
    ms.pop();
    cout << ms.top() << endl;
    cout << ms.getMin() << endl;
    return 0;
}
```

### Why the code is written this way

- push, pop, and top are already optimal using a plain stack, requiring no changes.
- getMin() is implemented the most straightforward way: scan everything, which correctly finds the minimum but is far too slow to meet the O(1) requirement.

---

## 7. Analyze the Brute Force

Correctly finds the minimum every time, since a full scan always finds the true smallest value.

> **Time and Space Complexity**
> 
> **Time:** O(1) for push/pop/top, but O(n) for getMin() (a full scan).  
> **Space:** O(n), for the stack.

**Limitation:** getMin()'s O(n) scan directly violates the problem's O(1) requirement for EVERY operation; a parallel min-tracking stack achieves O(1) getMin() as well.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rescans the whole stack for every getMin() call. Instead, maintain a SECOND stack alongside the main one, where each push also records "the minimum among everything currently in the stack, INCLUDING this new value." Popping removes from BOTH stacks together, keeping them perfectly synchronized, so the min stack's top is always immediately correct.

Maintain two stacks: the main stack (for actual values) and a min stack (for running minimums). On push(val): push val onto the main stack; compute the new minimum (val, or the min stack's current top if smaller) and push it onto the min stack. On pop(): pop both stacks together. top() reads the main stack's top. getMin() reads the min stack's top.

---

## 9. Optimized Solution

Maintain a parallel min stack, updated in lockstep with the main stack, keeping the current minimum always immediately available.

### Dry run for push(-2), push(0), push(-3), getMin(), pop(), getMin()

| Operation | Main stack | Min stack | Explanation |
|---|---|---|---|
| push(-2) | [-2] | [-2] | First value: it is trivially its own minimum |
| push(0) | [-2,0] | [-2,-2] | min(-2, 0) = -2: the running minimum stays -2 |
| push(-3) | [-2,0,-3] | [-2,-2,-3] | min(-2, -3) = -3: a new lower minimum |
| getMin() | - | - | Returns min stack's top: -3 |
| pop() | [-2,0] | [-2,-2] | Both stacks lose their top together |
| getMin() | - | - | Returns min stack's new top: -2 (correctly reflecting the remaining elements) |

> **Final answer**
> 
> Every getMin() call returns the correct value in O(1), matching the expected sequence -3, -2.

**python**

```python
class MinStack:
    def __init__(self):
        self.stack = []
        self.min_stack = []                                                 # min_stack[i] = the minimum among stack[0..i]

    def push(self, val):
        self.stack.append(val)
        current_min = val if not self.min_stack else min(self.min_stack[-1], val)
        self.min_stack.append(current_min)                                  # every push also records the min "so far, up to here"

    def pop(self):
        self.stack.pop()
        self.min_stack.pop()                                                # popping BOTH together keeps them perfectly in sync

    def top(self):
        return self.stack[-1]

    def get_min(self):
        return self.min_stack[-1]                                           # O(1): always just the top of min_stack


if __name__ == "__main__":
    ms = MinStack()
    ms.push(-2)
    ms.push(0)
    ms.push(-3)
    print(ms.get_min())
    ms.pop()
    print(ms.top())
    print(ms.get_min())
```

**java**

```java
import java.util.*;

public class Main {
    class MinStack {
        Deque<Integer> stack = new ArrayDeque<>();
        Deque<Integer> minStack = new ArrayDeque<>();                                 // minStack's top = the minimum among everything currently in stack

        void push(int val) {
            stack.push(val);
            int currentMin = minStack.isEmpty() ? val : Math.min(minStack.peek(), val);
            minStack.push(currentMin);                                                    // every push also records the min "so far, up to here"
        }

        void pop() {
            stack.pop();
            minStack.pop();                                                               // popping BOTH together keeps them perfectly in sync
        }

        int top() { return stack.peek(); }

        int getMin() { return minStack.peek(); }                                          // O(1): always just the top of minStack
    }

    public static void main(String[] args) {
        MinStack ms = new MinStack();
        ms.push(-2);
        ms.push(0);
        ms.push(-3);
        System.out.println(ms.getMin());
        ms.pop();
        System.out.println(ms.top());
        System.out.println(ms.getMin());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MinStack {
public:
    vector<int> stack, minStack;                                                       // minStack's top = the minimum among everything currently in stack

    void push(int val) {
        stack.push_back(val);
        int currentMin = minStack.empty() ? val : min(minStack.back(), val);
        minStack.push_back(currentMin);                                                    // every push also records the min "so far, up to here"
    }

    void pop() {
        stack.pop_back();
        minStack.pop_back();                                                               // popping BOTH together keeps them perfectly in sync
    }

    int top() { return stack.back(); }

    int getMin() { return minStack.back(); }                                               // O(1): always just the top of minStack
};

int main() {
    MinStack ms;
    ms.push(-2);
    ms.push(0);
    ms.push(-3);
    cout << ms.getMin() << endl;
    ms.pop();
    cout << ms.top() << endl;
    cout << ms.getMin() << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(1) for every operation: push, pop, top, and getMin.  
> **Space:** O(n), for the two parallel stacks (the min stack duplicates one integer per main-stack entry).

### Why This Works

Each min-stack entry captures "the minimum among the main stack's contents AT THAT EXACT MOMENT," computed once and never needing recomputation. Because pop() removes from BOTH stacks together, the min stack's new top after a pop is EXACTLY the minimum that was correct at that earlier point in history, which is precisely the correct minimum for the elements still remaining, since nothing about those remaining elements has changed.

| Case | What happens |
|---|---|
| A pushed value is smaller than the current minimum | The new min-stack entry becomes this new, smaller value |
| A pushed value is NOT smaller than the current minimum | The new min-stack entry simply repeats the existing minimum (unchanged) |
| A pop occurs | Both stacks lose their top together, automatically exposing the correct minimum for whatever remains |

### Code walkthrough

- Every single push (not just ones that set a new minimum) also pushes onto the min stack, keeping the two stacks always the SAME size, which is what makes synchronized popping correct.
- The min stack repeating a value (rather than only storing NEW minimums) is essential: without it, popping past a "record-setting" minimum would lose track of what the minimum should revert to.
- getMin() and top() are both simple O(1) top-of-stack reads, with no computation needed at query time.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (single stack, scan for getMin) | O(1) push/pop/top, O(n) getMin | O(n) | getMin violates the required O(1) constraint |
| Optimized (parallel min stack) | O(1) for every operation | O(n) | Uses roughly double the memory of a single stack, trading space for guaranteed O(1) getMin |

---

## 11. Key Takeaways

When a data structure needs O(1) access to a running AGGREGATE (like a minimum, maximum, or sum) that changes as elements are added and removed in stack order, maintaining a PARALLEL stack that records that aggregate at each push (and popping both together) achieves O(1) for every operation.

### Common mistakes

- Only pushing onto the min stack when a NEW minimum is set (rather than on every push), which desynchronizes the two stacks' sizes and breaks correctness after a pop.
- Forgetting to pop from BOTH stacks together, leaving the min stack out of sync with the main stack's actual current contents.
- Recomputing the minimum from scratch on every getMin() call, missing the O(1) incremental-tracking opportunity entirely.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Pushing the SAME minimum value multiple times | The min stack correctly records that value repeatedly, and popping one occurrence still correctly leaves the minimum unchanged |
| All values pushed in strictly increasing order | The minimum never changes after the first push, so the min stack simply repeats the same first value throughout |
| All values pushed in strictly decreasing order | Every push sets a NEW minimum, so the min stack exactly mirrors the main stack |

### Interview tips

- Explicitly explaining WHY every push (not just record-setting ones) must also push onto the min stack demonstrates a clear understanding of exactly why the two stacks must stay perfectly synchronized in size.

> **If The Interviewer Says This, Think This**
> 
> "Design a stack with O(1) access to its MINIMUM (or maximum)" points directly toward a parallel stack recording that running aggregate at every push.

### Interview Follow-up Questions

- How would you reduce the min stack's extra memory usage? Only push a NEW entry onto the min stack when the minimum actually changes, storing (value, count) pairs to still support correct popping, trading a bit of complexity for less duplicated storage.
- How would you support getMax() as well as getMin()? Maintain a THIRD parallel stack, tracking the running maximum in exactly the same way.
- How would this generalize to a queue instead of a stack (a "min queue")? This is notably harder, since a queue's FIFO removal order does not align as neatly with a simple parallel-stack approach; it typically requires a more involved technique using two stacks internally.

### Pattern Connections

- The foundational "parallel auxiliary stack tracks a running aggregate" pattern, a technique that generalizes to tracking other running properties (max, sum) alongside a stack's primary contents.

> **Complexity Summary**
> 
> Brute force: O(1) push/pop/top, O(n) getMin; O(n) space.  
> Optimized (parallel min stack): O(1) for every operation; O(n) space.

---

## 12. Final Summary

- **Pattern:** Parallel auxiliary stack tracking a running aggregate (minimum)
- **Core Idea:** A second stack records the running minimum at every push, and is popped in lockstep with the main stack, keeping the current minimum always immediately available at O(1)
- **Time:** O(1) for every operation
- **Space:** O(n)
- **Most Important Observation:** EVERY push (not just new-minimum ones) must also push onto the min stack, keeping both stacks the same size so synchronized popping stays correct
- **Interview Difficulty:** Medium
- **One-line memory trick:** Two stacks, always pushed/popped together; min stack's top = min(new value, previous min stack top)

---

# Practice in the code editor

## Problem

Design a stack that supports push, pop, top, and retrieving the minimum element in constant time.

Implement the MinStack class:
- MinStack() initializes the stack object.
- void push(int val) pushes the element val onto the stack.
- void pop() removes the element on the top of the stack.
- int top() gets the top element of the stack.
- int getMin() retrieves the minimum element in the stack.

You must implement a solution with O(1) time complexity for each function.

The stack starts empty. After a pop, getMin must report the minimum of the elements that are still in the stack.

Input format: the first line contains q, the number of operations. Each of the next q lines contains one operation: push val, pop, top or getMin.

Output format: for every top and getMin operation, print its return value on its own line, in the order the operations are performed. push and pop print nothing.

## Examples

**Example 1**

```
Input:  operations = ["push -2","push 0","push -3","getMin","pop","top","getMin"]
Output: -3
0
-2
```

MinStack minStack = new MinStack();
minStack.push(-2);
minStack.push(0);
minStack.push(-3);
minStack.getMin(); returns -3
minStack.pop();
minStack.top(); returns 0
minStack.getMin(); returns -2
The three returned values are printed one per line.
**Example 2**

```
Input:  operations = ["push 5","push 3","push 7","getMin","pop","getMin"]
Output: 3
3
```

After pushing 5, 3 and 7 the minimum is 3. pop removes 7, and the minimum of the remaining [5,3] is still 3.

## Constraints

- `-2^31 <= val <= 2^31 - 1`
- `Methods pop, top and getMin operations will always be called on non-empty stacks`
- `At most 3 * 10^4 calls will be made to push, pop, top, and getMin`

## Hints

<details><summary>Hint 1</summary>

Maintain a second, parallel 'min stack' alongside the main stack.

</details>

<details><summary>Hint 2</summary>

On every push, also push the running minimum (the new value, or the min stack's current top, whichever is smaller) onto the min stack.

</details>

<details><summary>Hint 3</summary>

Pop from both stacks together; the min stack's top is always immediately the correct current minimum.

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
    // pop, top, getMin. Implement a stack supporting all four in O(1)
    // each (a parallel min stack, updated in lockstep, tracks the
    // running minimum). Print one line of output for each "top" or
    // "getMin" call.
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
        // pop, top, getMin. Implement a stack supporting all four in O(1)
        // each (a parallel min stack, updated in lockstep, tracks the
        // running minimum). Print one line of output for each "top" or
        // "getMin" call.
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
    # pop, top, getMin. Implement a stack supporting all four in O(1)
    # each (a parallel min stack, updated in lockstep, tracks the
    # running minimum). Print one line of output for each "top" or
    # "getMin" call.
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
// pop, top, getMin. Implement a stack supporting all four in O(1)
// each (a parallel min stack, updated in lockstep, tracks the
// running minimum). Print one line of output for each "top" or
// "getMin" call.
for (let i = 0; i < q; i++) {
  const parts = data[1 + i].split(' ');
  // parse "parts" into an operation name and its arguments here
}

```

## Sample test cases

**Test 1**

Input:

```
7
push -2
push 0
push -3
getMin
pop
top
getMin
```

Expected output:

```
-3
0
-2
```
**Test 2**

Input:

```
6
push 5
push 3
push 7
getMin
pop
getMin
```

Expected output:

```
3
3
```

