# Design a Stack With Increment Operation

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: eagerly updating up to k elements versus a lazy propagation trick that resolves the update incrementally as elements are popped.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-a-stack-with-increment-operation  
Code editor: https://algorithmxlr8.io/solve-dsa/design-a-stack-with-increment-operation

## 1. Problem Statement

Design a stack that supports the following operations: CustomStack(int maxSize) initializes with a maximum capacity; push(x) adds x if the stack has not reached maxSize; pop() removes and returns the top element (or -1 if empty); increment(k, val) increments the BOTTOM min(k, current size) elements of the stack by val.

![](../images/design-a-stack-with-increment-operation/1785051754737-925890811.png)

*increment only ever touches the bottom-most elements of the stack, which suggests a lazy, deferred-update trick rather than eagerly updating every affected element*

| Aspect | Detail |
|---|---|
| Input | A sequence of push/pop/increment operations, plus a maxSize |
| Output | For each pop call, the returned value |
| Goal | Support push and pop in O(1), and ideally increment in O(1) as well (rather than O(k)) |
| Constraints | 1 <= maxSize <= 1000; 1 <= x, val <= 1000; 0 <= k <= 1000; at most 1000 calls total to push, pop, and increment |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| increment always affects a CONTIGUOUS range starting from the BOTTOM | A "lazy propagation" trick: instead of updating every affected element immediately, record a single pending adjustment and only resolve it when an element is actually popped |
| Elements are always removed from the TOP (standard stack order) | A pending increment recorded near the top of the affected range can be "pushed down" to the next element below it as each pop happens, keeping every future pop still correct |

---

## 3. Understand the Problem

push and pop behave like a standard array-backed stack; increment(k, val) is the interesting operation, since naively applying it would require touching up to k elements individually, even though most of those elements might not be popped again for a long time (or ever, if more pushes happen first).

> **Analogy: A Stack of Trays With a "Pending Bonus" Sticky Note**
> 
> Imagine a cafeteria tray stack where, instead of physically re-labeling every tray in a range with a bonus point value (slow if there are many trays), a single sticky note is placed on the TOPMOST tray of that range, saying "+100 to me and everyone below me in this range." When a tray is actually taken (popped) from the top, its own sticky note bonus is applied immediately, and if there IS a sticky note still on it, that bonus is passed DOWN to the tray now newly exposed on top, so the pending bonus is never lost, just deferred.

![](../images/design-a-stack-with-increment-operation/1785051757085-556200502.png)

*A pending increment recorded at ONE position gets pushed down to the next position as each pop resolves it, deferring the O(k) cost until elements are actually popped*

---

## 4. Understand with Examples

### Example: maxSize=3; push(1), push(2), pop(), push(2), push(3), push(4) (rejected, full), increment(5,100), increment(2,100), pop(), pop(), pop(), pop()

| Operation | Stack state (conceptually) | Result |
|---|---|---|
| push(1), push(2) | [1,2] | - |
| pop() | [1] | 2 |
| push(2), push(3), push(4) | [1,2,3] (4 is rejected: already at maxSize) | - |
| increment(5,100) | Bottom min(5,3)=3 elements get +100: [101,102,103] | - |
| increment(2,100) | Bottom min(2,3)=2 elements get +100: [201,202,103] | - |
| pop(), pop(), pop(), pop() | Removed in LIFO order | 103, 202, 201, -1 (empty) |

---

## 5. How Should We Think?

Before eagerly updating every one of the k affected elements on each increment call (potentially O(k) per call, repeated many times), notice that increment ALWAYS affects a range starting from the bottom, which suggests deferring the actual update until an element is popped, using a single "pending adjustment" marker.

> 💡 **Building the Intuition**
> 
> Observation 1: increment(k, val) always affects elements starting from INDEX 0 (the bottom) up to index min(k, size) - 1; the TOPMOST element within that range is index min(k, size) - 1.  
>   
> Observation 2: Instead of adding val to all min(k, size) elements immediately, a single "pending increment" can be recorded AT that topmost affected index, representing "this element, and everything below it, still owes +val."  
>   
> Observation 3: When pop() removes the current top element, that element's own pending increment (if any) is applied to it right then; crucially, that same pending amount must then be TRANSFERRED down to the element now newly exposed as the top (added to whatever pending increment IT already has), so the deferred amount is never lost for the remaining elements.  
>   
> Observation 4: This "push the pending amount down by exactly one position on every pop" trick ensures every element eventually receives its correctly accumulated total increment, exactly once, right when it is actually popped, never needing to eagerly touch elements that might not be popped again for a long time.

This is a lazy propagation technique: increment records a single pending adjustment at the top of the affected range, and each pop resolves (and forwards) that pending amount, achieving O(1) for every operation.

---

## 6. Brute Force Solution

Use a plain array-backed stack; for increment(k, val), directly walk and update each of the bottom min(k, size) elements.

### Step by step algorithm

- push and pop operate directly on a plain array/list, in O(1).
- increment(k, val) loops through the bottom min(k, size) elements, adding val to each one individually.

**python**

```python
class CustomStack:
    def __init__(self, max_size):
        self.max_size = max_size
        self.stack = []

    def push(self, x):
        if len(self.stack) < self.max_size:
            self.stack.append(x)

    def pop(self):
        return self.stack.pop() if self.stack else -1

    def increment(self, k, val):
        for i in range(min(k, len(self.stack))):                           # walk the bottom min(k, size) elements one at a time
            self.stack[i] += val


if __name__ == "__main__":
    cs = CustomStack(3)
    cs.push(1)
    cs.push(2)
    print(cs.pop())
    cs.push(2)
    cs.push(3)
    cs.push(4)
    cs.increment(5, 100)
    cs.increment(2, 100)
    print(cs.pop())
    print(cs.pop())
    print(cs.pop())
    print(cs.pop())
```

**java**

```java
import java.util.*;

public class Main {
    class CustomStack {
        int maxSize;
        List<Integer> stack = new ArrayList<>();

        CustomStack(int maxSize) { this.maxSize = maxSize; }

        void push(int x) {
            if (stack.size() < maxSize) stack.add(x);
        }

        int pop() {
            if (stack.isEmpty()) return -1;
            return stack.remove(stack.size() - 1);
        }

        void increment(int k, int val) {
            for (int i = 0; i < Math.min(k, stack.size()); i++) {                    // walk the bottom min(k, size) elements one at a time
                stack.set(i, stack.get(i) + val);
            }
        }
    }

    public static void main(String[] args) {
        CustomStack cs = new CustomStack(3);
        cs.push(1);
        cs.push(2);
        System.out.println(cs.pop());
        cs.push(2);
        cs.push(3);
        cs.push(4);
        cs.increment(5, 100);
        cs.increment(2, 100);
        System.out.println(cs.pop());
        System.out.println(cs.pop());
        System.out.println(cs.pop());
        System.out.println(cs.pop());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class CustomStack {
public:
    int maxSize;
    vector<int> stack;

    CustomStack(int maxSize) : maxSize(maxSize) {}

    void push(int x) {
        if ((int)stack.size() < maxSize) stack.push_back(x);
    }

    int pop() {
        if (stack.empty()) return -1;
        int top = stack.back();
        stack.pop_back();
        return top;
    }

    void increment(int k, int val) {
        for (int i = 0; i < min(k, (int)stack.size()); i++) {                       // walk the bottom min(k, size) elements one at a time
            stack[i] += val;
        }
    }
};

int main() {
    CustomStack cs(3);
    cs.push(1);
    cs.push(2);
    cout << cs.pop() << endl;
    cs.push(2);
    cs.push(3);
    cs.push(4);
    cs.increment(5, 100);
    cs.increment(2, 100);
    cout << cs.pop() << endl;
    cout << cs.pop() << endl;
    cout << cs.pop() << endl;
    cout << cs.pop() << endl;
    return 0;
}
```

### Why the code is written this way

- push and pop are already optimal using a plain array; no changes needed there.
- increment directly and simply applies the definition, touching every affected element immediately, correctly but at O(k) cost per call.

---

## 7. Analyze the Brute Force

Correctly applies every increment immediately, since it directly touches exactly the elements the definition specifies.

> **Time and Space Complexity**
> 
> **Time:** O(1) for push/pop, but O(k) for each increment call.  
> **Space:** O(maxSize).

**Limitation:** given up to 1000 increment calls each potentially touching up to 1000 elements, the total work can reach O(n^2) in the worst case; deferring the update via lazy propagation achieves O(1) for every single operation.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force eagerly touches up to k elements on every increment call. Instead, maintain a parallel "increments" array; increment(k, val) records val at ONLY the topmost affected index (min(k, size) - 1), representing a pending adjustment for that element AND everything below it. On pop(), apply the popped element's own pending increment to its returned value, then transfer that same pending amount down to the new top (adding it to whatever pending increment is already there), so it is never lost for the remaining elements.

Maintain a stack array and a parallel increments array (both same size, or growing together). push(x): append x and a 0 pending increment. pop(): remove the top value and its pending increment, add them together as the return value; if any elements remain, add this popped pending increment to the new top's own pending increment. increment(k, val): if the stack is non-empty, add val to increments[min(k, size) - 1] only.

---

## 9. Optimized Solution

Use a lazy propagation technique: increment records a single pending adjustment at the top of the affected range; each pop resolves and forwards that pending amount.

### Dry run for stack=[1,2,3] (after the setup push/pop cycle), increment(5,100), increment(2,100), then 4 pops

| Step | stack (raw) | increments array | Pop return value |
|---|---|---|---|
| Initial | [1,2,3] | [0,0,0] | - |
| increment(5,100) | [1,2,3] | [0,0,100] | min(5,3)-1=2: record +100 at index 2 (the top) |
| increment(2,100) | [1,2,3] | [0,100,100] | min(2,3)-1=1: record +100 at index 1 |
| pop() #1 | [1,2] | [0,200] | pending=100 (index 2); return 3+100=103; transfer 100 down to index 1 (100+100=200) |
| pop() #2 | [1] | [200] | pending=200 (index 1); return 2+200=202; transfer 200 down to index 0 (0+200=200) |
| pop() #3 | [] | [] | pending=200 (index 0); return 1+200=201; stack now empty, nothing to transfer to |
| pop() #4 | [] | [] | Stack is empty: return -1 |

> **Final answer**
> 
> The complete pop sequence returns 2 (from the setup cycle), then 103, 202, 201, -1, matching the expected result exactly.

**python**

```python
class CustomStack:
    def __init__(self, max_size):
        self.max_size = max_size
        self.stack = []
        self.increments = []                                               # increments[i] = a PENDING increment for the element at position i

    def push(self, x):
        if len(self.stack) < self.max_size:
            self.stack.append(x)
            self.increments.append(0)                                     # every new element starts with no pending increment

    def pop(self):
        if not self.stack:
            return -1
        pending = self.increments.pop()                                    # this element's own pending increment
        val = self.stack.pop() + pending                                   # apply it, right when the element is actually popped
        if self.increments:
            self.increments[-1] += pending                                 # push the pending increment DOWN to the new top, so it isn't lost
        return val

    def increment(self, k, val):
        if self.stack:
            idx = min(k, len(self.stack)) - 1                               # only record the increment at ONE position: the top of the affected range
            self.increments[idx] += val


if __name__ == "__main__":
    cs = CustomStack(3)
    cs.push(1)
    cs.push(2)
    print(cs.pop())
    cs.push(2)
    cs.push(3)
    cs.push(4)
    cs.increment(5, 100)
    cs.increment(2, 100)
    print(cs.pop())
    print(cs.pop())
    print(cs.pop())
    print(cs.pop())
```

**java**

```java
import java.util.*;

public class Main {
    class CustomStack {
        int maxSize;
        int[] stack;
        int[] increments;                                                             // increments[i] = a PENDING increment for the element at position i
        int size = 0;

        CustomStack(int maxSize) {
            this.maxSize = maxSize;
            stack = new int[maxSize];
            increments = new int[maxSize];
        }

        void push(int x) {
            if (size < maxSize) stack[size++] = x;
        }

        int pop() {
            if (size == 0) return -1;
            size--;
            int val = stack[size] + increments[size];                                    // apply this element's own pending increment, right when it's popped
            if (size > 0) increments[size - 1] += increments[size];                         // push the pending increment DOWN to the new top, so it isn't lost
            increments[size] = 0;
            return val;
        }

        void increment(int k, int val) {
            if (size > 0) {
                int idx = Math.min(k, size) - 1;                                            // only record the increment at ONE position: the top of the affected range
                increments[idx] += val;
            }
        }
    }

    public static void main(String[] args) {
        CustomStack cs = new CustomStack(3);
        cs.push(1);
        cs.push(2);
        System.out.println(cs.pop());
        cs.push(2);
        cs.push(3);
        cs.push(4);
        cs.increment(5, 100);
        cs.increment(2, 100);
        System.out.println(cs.pop());
        System.out.println(cs.pop());
        System.out.println(cs.pop());
        System.out.println(cs.pop());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class CustomStack {
public:
    int maxSize, size = 0;
    vector<int> stack, increments;                                                          // increments[i] = a PENDING increment for the element at position i

    CustomStack(int maxSize) : maxSize(maxSize), stack(maxSize), increments(maxSize, 0) {}

    void push(int x) {
        if (size < maxSize) stack[size++] = x;
    }

    int pop() {
        if (size == 0) return -1;
        size--;
        int val = stack[size] + increments[size];                                              // apply this element's own pending increment, right when it's popped
        if (size > 0) increments[size - 1] += increments[size];                                   // push the pending increment DOWN to the new top, so it isn't lost
        increments[size] = 0;
        return val;
    }

    void increment(int k, int val) {
        if (size > 0) {
            int idx = min(k, size) - 1;                                                              // only record the increment at ONE position: the top of the affected range
            increments[idx] += val;
        }
    }
};

int main() {
    CustomStack cs(3);
    cs.push(1);
    cs.push(2);
    cout << cs.pop() << endl;
    cs.push(2);
    cs.push(3);
    cs.push(4);
    cs.increment(5, 100);
    cs.increment(2, 100);
    cout << cs.pop() << endl;
    cout << cs.pop() << endl;
    cout << cs.pop() << endl;
    cout << cs.pop() << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(1) for push, pop, AND increment.  
> **Space:** O(maxSize), for the stack and its parallel increments array.

### Why This Works

Recording a pending increment at ONLY the topmost affected index is sufficient, because that pending amount is guaranteed to be "passed down" to whatever becomes the new top on every subsequent pop, exactly propagating the intended effect to every element in the original range, one pop at a time, without ever needing to eagerly touch elements that might not be popped for a while.

| Case | What happens |
|---|---|
| increment(k, val) is called | Only ONE array position (the topmost affected index) is updated: O(1) |
| pop() removes an element with a pending increment | That amount is applied to the returned value, then transferred down to the new top's own pending increment |
| Multiple increment calls affect overlapping ranges | Their pending amounts simply accumulate (via addition) at whichever positions they each individually target |

### Code walkthrough

- The increments array is always the SAME size as the stack, growing and shrinking together with push and pop.
- On pop, the ORDER matters: first compute the return value using the popped element's OWN pending increment, THEN transfer that same pending amount down to the new top, before clearing the popped position's now-unused increment slot.
- increment only ever writes to ONE position (never loops), which is the key change from the brute force's O(k) loop.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (eager per-element increment) | O(1) push/pop, O(k) increment | O(maxSize) | Directly touches every affected element on each increment call |
| Optimized (lazy propagation via a single pending marker) | O(1) for every operation | O(maxSize) | Defers the update, resolving it incrementally as elements are actually popped |

---

## 11. Key Takeaways

When an operation needs to affect a RANGE that always starts from one fixed end (here, the stack's bottom), and elements are only ever removed from the OTHER end (the top), a lazy propagation trick, recording a single pending adjustment and resolving it incrementally as elements are removed, can turn an O(k)-per-call operation into O(1).

### Common mistakes

- Forgetting to TRANSFER the popped element's pending increment down to the new top, which would silently lose that pending amount for all remaining elements.
- Recording the pending increment at the WRONG index (not the topmost affected position, min(k, size) - 1).
- Applying the SAME pending increment twice (once when popped, and again when incorrectly not cleared afterward).

### Edge cases

| Edge case | Expected behavior |
|---|---|
| increment called on an empty stack | Does nothing, since there is nothing to increment |
| k larger than the current stack size | Correctly capped at min(k, size), affecting only the elements that actually exist |
| pop called on an empty stack | Returns -1, per the problem's specification |

### Interview tips

- Explicitly explaining the "defer the work, resolve it on pop, transfer the remainder down" mechanism (rather than just describing WHAT is stored) demonstrates a clear understanding of exactly why the lazy technique achieves O(1) amortized correctness.

> **If The Interviewer Says This, Think This**
> 
> "A range update ALWAYS starts from one fixed end, and removal happens from the OTHER end" points toward lazy propagation: defer the update, resolving and forwarding it incrementally as elements are removed.

### Interview Follow-up Questions

- How does this differ from a Fenwick tree's lazy range-update technique? Both defer work using a similar "record at one point, resolve incrementally" idea, though a Fenwick tree generalizes this to arbitrary range queries, not just a fixed bottom-to-variable-top pattern.
- What would change if increment could also affect a range NOT starting from the bottom? The single-marker trick relies specifically on the range always starting from a fixed end; a more general range-update structure (like a difference array or segment tree) would be needed otherwise.
- How would you verify the transfer-down logic is correct? Trace an example with MULTIPLE overlapping increment calls before any pops occur, confirming each element's final popped value correctly reflects the SUM of every increment call that should have affected it.

### Pattern Connections

- A lazy propagation / deferred-update technique conceptually related to difference arrays and segment tree lazy propagation, here specialized for a stack whose range updates always anchor to one fixed end.

> **Complexity Summary**
> 
> Brute force: O(1) push/pop, O(k) increment; O(maxSize) space.  
> Optimized (lazy propagation): O(1) for every operation; O(maxSize) space.

---

## 12. Final Summary

- **Pattern:** Lazy propagation via a single pending-adjustment marker
- **Core Idea:** increment records a pending amount at only the topmost affected index; each pop applies (and forwards down) that element's pending increment, resolving the deferred work incrementally
- **Time:** O(1) for every operation
- **Space:** O(maxSize)
- **Most Important Observation:** A pending increment must be TRANSFERRED down to the new top on every pop, or it would be permanently lost for the remaining elements
- **Interview Difficulty:** Medium
- **One-line memory trick:** increment: add val to increments[min(k,size)-1] only. pop: apply own increment, then push it down to the new top

---

# Practice in the code editor

## Problem

Design a stack that supports increment operations on its elements.

Implement the CustomStack class:
- CustomStack(int maxSize) Initializes the object with maxSize which is the maximum number of elements in the stack.
- void push(int x) Adds x to the top of the stack if the stack has not reached the maxSize.
- int pop() Pops and returns the top of the stack or -1 if the stack is empty.
- void increment(int k, int val) Increments the bottom k elements of the stack by val. If there are less than k elements in the stack, increment all the elements in the stack.

A push on a full stack is ignored and the stack does not change. The bottom elements are the ones pushed earliest.

Input format: the first line contains two integers maxSize and q, the capacity and the number of operations. Each of the next q lines is one operation: push x, pop, or increment k val.

Output format: for every pop operation print the returned value on its own line, in order. push and increment print nothing.

## Examples

**Example 1**

```
Input:  maxSize = 3, operations = [push(1), push(2), pop(), push(2), push(3), push(4), increment(5, 100), increment(2, 100), pop(), pop(), pop(), pop()]
Output: [2,103,202,201,-1]
```

push(1) gives [1] and push(2) gives [1, 2]. pop() returns 2, leaving [1]. push(2) gives [1, 2] and push(3) gives [1, 2, 3]. push(4) is ignored because the stack already holds maxSize = 3 elements. increment(5, 100) adds 100 to all elements (fewer than 5 exist): [101, 102, 103]. increment(2, 100) adds 100 to the bottom 2 elements: [201, 202, 103]. The pops return 103, 202, 201, and the last pop() on the empty stack returns -1.
**Example 2**

```
Input:  maxSize = 2, operations = [push(10), push(20), increment(1, 5), pop(), pop(), pop()]
Output: [20,15,-1]
```

The stack becomes [10, 20]. increment(1, 5) adds 5 only to the bottom element, giving [15, 20]. The pops return 20 and 15, and the third pop() finds the stack empty and returns -1.

## Constraints

- `1 <= maxSize, x, k <= 1000`
- `0 <= val <= 100`
- `At most 1000 calls will be made to each method of increment, push and pop each separately.`

## Hints

<details><summary>Hint 1</summary>

increment always affects a range starting from the BOTTOM of the stack, up to index min(k, size) - 1.

</details>

<details><summary>Hint 2</summary>

Instead of updating every affected element immediately, record a single pending increment at only that topmost affected index.

</details>

<details><summary>Hint 3</summary>

On pop, apply the popped element's own pending increment to its value, then transfer that same pending amount down to the new top, so it's never lost for the remaining elements.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int maxSize, q;
    cin >> maxSize >> q;
    cin.ignore();

    // Write your solution here.
    // Read q operation lines, each starting with one of: push <x>, pop,
    // increment <k> <val>. Implement a stack of capacity maxSize
    // supporting all three in O(1) each (a lazy propagation trick: record
    // a pending increment at only the topmost affected index, resolving
    // it when each element is actually popped). Print one line of
    // output for each "pop" call.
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
        int maxSize = sc.nextInt();
        int q = sc.nextInt();
        sc.nextLine();

        // Write your solution here.
        // Read q operation lines, each starting with one of: push <x>, pop,
        // increment <k> <val>. Implement a stack of capacity maxSize
        // supporting all three in O(1) each (a lazy propagation trick: record
        // a pending increment at only the topmost affected index, resolving
        // it when each element is actually popped). Print one line of
        // output for each "pop" call.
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
    max_size, q = map(int, input().split())

    # Write your solution here.
    # Read q operation lines, each starting with one of: push <x>, pop,
    # increment <k> <val>. Implement a stack of capacity max_size
    # supporting all three in O(1) each (a lazy propagation trick: record
    # a pending increment at only the topmost affected index, resolving
    # it when each element is actually popped). Print one line of
    # output for each "pop" call.
    for _ in range(q):
        line = input().split()
        # parse "line" into an operation name and its arguments here


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [maxSize, q] = data[0].split(' ').map(Number);

// Write your solution here.
// Read q operation lines, each starting with one of: push <x>, pop,
// increment <k> <val>. Implement a stack of capacity maxSize
// supporting all three in O(1) each (a lazy propagation trick: record
// a pending increment at only the topmost affected index, resolving
// it when each element is actually popped). Print one line of
// output for each "pop" call.
for (let i = 0; i < q; i++) {
  const parts = data[1 + i].split(' ');
  // parse "parts" into an operation name and its arguments here
}

```

## Sample test cases

**Test 1**

Input:

```
3 12
push 1
push 2
pop
push 2
push 3
push 4
increment 5 100
increment 2 100
pop
pop
pop
pop
```

Expected output:

```
2
103
202
201
-1
```
**Test 2**

Input:

```
2 6
push 10
push 20
increment 1 5
pop
pop
pop
```

Expected output:

```
20
15
-1
```

