# Design Front Middle Back Queue

Difficulty: **Intermediate** · Level 2 · 10 min read · Tags: Deque, Design, Array · Category: Deque

> Design a queue with O(1) push/pop at the front, middle, and back, using two balanced deques with a shared rebalance step.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-front-middle-back-queue  
Code editor: https://algorithmxlr8.io/solve-dsa/design-front-middle-back-queue

## 1. Problem Statement

Design a queue supporting pushFront(val), pushMiddle(val), pushBack(val), popFront(), popMiddle(), popBack() (each pop returning -1 if the queue is empty). When there are two possible middle positions (an even-length queue), pushMiddle inserts closer to the front, and popMiddle removes the one closer to the front.

![](../images/design-front-middle-back-queue/1785061181360-110615002.png)

*Two balanced deques keep the boundary between them exactly at the true middle.*

| Field | Details |
|---|---|
| pushFront / pushBack | Insert at the front / rear of the queue |
| pushMiddle | Insert at the middle; for even length, closer to the front |
| popFront / popBack | Remove and return the front / rear, or -1 if empty |
| popMiddle | Remove and return the middle; for even length, the one closer to the front |

---

## 2. Pattern Detection

Needing O(1) access to the front, back, AND middle simultaneously is solved by splitting the sequence into TWO deques, a left half and a right half, with the boundary between them always sitting at the true middle. Front and back operations touch the outer ends of left and right respectively, while middle operations touch the inner boundary, exactly where the two deques meet.

> 💡 **Connection**
> 
> The "two balanced halves" idea is the same one behind a median-tracking two-heap structure, just using deques (for O(1) end access) instead of heaps (for O(1) extremum access).

---

## 3. Understand the Problem

Picture two balanced stacks of cards side by side, like a seesaw kept level: the left pile never has more than one extra card compared to the right pile. Because they stay balanced this way, the boundary between the two piles IS always the middle of the combined sequence, so operating at that boundary is just as fast as operating at either outer end.

![](../images/design-front-middle-back-queue/1785061184202-489461174.png)

*Two balanced halves make the middle just as cheap to reach as either end.*

- Maintain the invariant: left.size() equals right.size(), or left.size() is exactly one more than right.size().
- pushFront/pushBack simply push to the appropriate outer end, then rebalance if the invariant broke.
- pushMiddle/popMiddle touch the inner boundary: if left is currently larger, the operation happens on left's back; otherwise on right's front, which correctly implements the "ties favor the front" rule.

---

## 4. Understand with Examples

pushFront(1), pushBack(2), pushMiddle(3), pushMiddle(4), then popFront(), popMiddle(), popMiddle(), popBack(), popFront().

| Call | left | right | Combined | Result |
|---|---|---|---|---|
| pushFront(1) | [1] | [] | [1] | - |
| pushBack(2) | [1] | [2] | [1, 2] | - |
| pushMiddle(3) | [1, 3] | [2] | [1, 3, 2] | - |
| pushMiddle(4) | [1, 4] | [3, 2] | [1, 4, 3, 2] | - |
| popFront() | [4, 3] | [2] | [4, 3, 2] | 1 |
| popMiddle() | [4] | [2] | [4, 2] | 3 |
| popMiddle() | [] | [2] | [2] | 4 |
| popBack() | [] | [] | [] | 2 |
| popFront() | [] | [] | [] | -1 |

> **Answer**
> 
> The results [1, 3, 4, 2, -1] exactly match the official LeetCode example. The second popMiddle() call, on the tied-size state left=[4], right=[2], correctly returns 4 (from the left side), demonstrating the "ties favor the front" rule.

---

## 5. How Should We Think?

A single array or list supports all six operations, but pushFront/popFront and pushMiddle/popMiddle require shifting O(n) elements, since inserting or removing anywhere except the very end of a plain array-backed list is linear.

Splitting into two balanced deques turns every operation into O(1): front/back operations are plain deque end operations, and middle operations become an end operation on whichever half is currently allowed to shrink (the larger one, or left in a tie), followed by a cheap rebalancing step that moves at most one element between the two deques.

---

## 6. Brute Force Solution

Use a single list, inserting and removing at the exact computed index for each operation, relying on the underlying structure to shift elements as needed.

**python**

```python
class FrontMiddleBackQueue:
    def __init__(self):
        self.data = []

    def push_front(self, val):
        self.data.insert(0, val)

    def push_middle(self, val):
        self.data.insert(len(self.data) // 2, val)

    def push_back(self, val):
        self.data.append(val)

    def pop_front(self):
        if not self.data:
            return -1
        return self.data.pop(0)

    def pop_middle(self):
        if not self.data:
            return -1
        return self.data.pop((len(self.data) - 1) // 2)

    def pop_back(self):
        if not self.data:
            return -1
        return self.data.pop()


if __name__ == "__main__":
    q = FrontMiddleBackQueue()
    q.push_front(1)
    q.push_back(2)
    q.push_middle(3)
    q.push_middle(4)
    print(q.pop_front())
    print(q.pop_middle())
    print(q.pop_middle())
    print(q.pop_back())
    print(q.pop_front())
```

**java**

```java
import java.util.*;

public class Main {
    static class FrontMiddleBackQueue {
        List<Integer> data = new ArrayList<>();

        void pushFront(int val) { data.add(0, val); }
        void pushMiddle(int val) { data.add(data.size() / 2, val); }
        void pushBack(int val) { data.add(val); }

        int popFront() {
            if (data.isEmpty()) return -1;
            return data.remove(0);
        }

        int popMiddle() {
            if (data.isEmpty()) return -1;
            return data.remove((data.size() - 1) / 2);
        }

        int popBack() {
            if (data.isEmpty()) return -1;
            return data.remove(data.size() - 1);
        }
    }

    public static void main(String[] args) {
        FrontMiddleBackQueue q = new FrontMiddleBackQueue();
        q.pushFront(1);
        q.pushBack(2);
        q.pushMiddle(3);
        q.pushMiddle(4);
        System.out.println(q.popFront());
        System.out.println(q.popMiddle());
        System.out.println(q.popMiddle());
        System.out.println(q.popBack());
        System.out.println(q.popFront());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class FrontMiddleBackQueue {
public:
    deque<int> data;

    void pushFront(int val) { data.push_front(val); }
    void pushMiddle(int val) {
        auto it = data.begin();
        advance(it, data.size() / 2);
        data.insert(it, val);
    }
    void pushBack(int val) { data.push_back(val); }

    int popFront() {
        if (data.empty()) return -1;
        int val = data.front();
        data.pop_front();
        return val;
    }

    int popMiddle() {
        if (data.empty()) return -1;
        auto it = data.begin();
        advance(it, (data.size() - 1) / 2);
        int val = *it;
        data.erase(it);
        return val;
    }

    int popBack() {
        if (data.empty()) return -1;
        int val = data.back();
        data.pop_back();
        return val;
    }
};

int main() {
    FrontMiddleBackQueue q;
    q.pushFront(1);
    q.pushBack(2);
    q.pushMiddle(3);
    q.pushMiddle(4);
    cout << q.popFront() << endl;
    cout << q.popMiddle() << endl;
    cout << q.popMiddle() << endl;
    cout << q.popBack() << endl;
    cout << q.popFront() << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| pushBack / popBack | O(1) amortized | Insertion/removal at the very end of a dynamic array |
| pushFront / pushMiddle / popFront / popMiddle | O(n) | Shifting all elements after the insertion/removal point |
| Space | O(n) | The single backing list |

> **Bottleneck**
> 
> Front and middle operations both require shifting a large fraction of the elements on every call, which is unacceptable for a queue meant to support frequent middle access.

---

## 8. Optimize the Solution

Split the queue into two deques, left and right, maintaining left.size() in {right.size(), right.size() + 1}. Front/back operations touch the appropriate outer end directly. Middle operations touch the boundary: pushMiddle moves one element from left to right first if left is currently strictly larger (making room), then pushes to left's back; popMiddle removes from left's back if left.size() >= right.size(), otherwise from right's front. A shared rebalance step, called after every operation, restores the invariant by moving at most one element between the deques.

- Invariant: 0 <= left.size() - right.size() <= 1.
- Front ops: left.addFirst / left/right.pollFirst. Back ops: right.addLast / right/left.pollLast.
- Middle ops: operate on left's back when left is the larger (or tied) half, otherwise on right's front, then rebalance.

---

## 9. Optimized Solution

**python**

```python
from collections import deque


class FrontMiddleBackQueue:
    def __init__(self):
        self.left = deque()
        self.right = deque()

    def _rebalance(self):
        if len(self.left) > len(self.right) + 1:
            self.right.appendleft(self.left.pop())
        elif len(self.right) > len(self.left):
            self.left.append(self.right.popleft())

    def push_front(self, val):
        self.left.appendleft(val)
        self._rebalance()

    def push_middle(self, val):
        if len(self.left) > len(self.right):
            self.right.appendleft(self.left.pop())
        self.left.append(val)
        self._rebalance()

    def push_back(self, val):
        self.right.append(val)
        self._rebalance()

    def pop_front(self):
        if not self.left and not self.right:
            return -1
        val = self.left.popleft() if self.left else self.right.popleft()
        self._rebalance()
        return val

    def pop_middle(self):
        if not self.left and not self.right:
            return -1
        val = self.left.pop() if len(self.left) >= len(self.right) else self.right.popleft()
        self._rebalance()
        return val

    def pop_back(self):
        if not self.left and not self.right:
            return -1
        val = self.right.pop() if self.right else self.left.pop()
        self._rebalance()
        return val


if __name__ == "__main__":
    q = FrontMiddleBackQueue()
    q.push_front(1)
    q.push_back(2)
    q.push_middle(3)
    q.push_middle(4)
    print(q.pop_front())
    print(q.pop_middle())
    print(q.pop_middle())
    print(q.pop_back())
    print(q.pop_front())
```

**java**

```java
import java.util.*;

public class Main {
    static class FrontMiddleBackQueue {
        Deque<Integer> left = new ArrayDeque<>();
        Deque<Integer> right = new ArrayDeque<>();

        void rebalance() {
            if (left.size() > right.size() + 1) {
                right.addFirst(left.pollLast());
            } else if (right.size() > left.size()) {
                left.addLast(right.pollFirst());
            }
        }

        void pushFront(int val) {
            left.addFirst(val);
            rebalance();
        }

        void pushMiddle(int val) {
            if (left.size() > right.size()) {
                right.addFirst(left.pollLast());
            }
            left.addLast(val);
            rebalance();
        }

        void pushBack(int val) {
            right.addLast(val);
            rebalance();
        }

        int popFront() {
            if (left.isEmpty() && right.isEmpty()) return -1;
            int val = !left.isEmpty() ? left.pollFirst() : right.pollFirst();
            rebalance();
            return val;
        }

        int popMiddle() {
            if (left.isEmpty() && right.isEmpty()) return -1;
            int val = left.size() >= right.size() ? left.pollLast() : right.pollFirst();
            rebalance();
            return val;
        }

        int popBack() {
            if (left.isEmpty() && right.isEmpty()) return -1;
            int val = !right.isEmpty() ? right.pollLast() : left.pollLast();
            rebalance();
            return val;
        }
    }

    public static void main(String[] args) {
        FrontMiddleBackQueue q = new FrontMiddleBackQueue();
        q.pushFront(1);
        q.pushBack(2);
        q.pushMiddle(3);
        q.pushMiddle(4);
        System.out.println(q.popFront());
        System.out.println(q.popMiddle());
        System.out.println(q.popMiddle());
        System.out.println(q.popBack());
        System.out.println(q.popFront());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class FrontMiddleBackQueue {
public:
    deque<int> left, right;

    void rebalance() {
        if (left.size() > right.size() + 1) {
            right.push_front(left.back());
            left.pop_back();
        } else if (right.size() > left.size()) {
            left.push_back(right.front());
            right.pop_front();
        }
    }

    void pushFront(int val) {
        left.push_front(val);
        rebalance();
    }

    void pushMiddle(int val) {
        if (left.size() > right.size()) {
            right.push_front(left.back());
            left.pop_back();
        }
        left.push_back(val);
        rebalance();
    }

    void pushBack(int val) {
        right.push_back(val);
        rebalance();
    }

    int popFront() {
        if (left.empty() && right.empty()) return -1;
        int val;
        if (!left.empty()) { val = left.front(); left.pop_front(); }
        else { val = right.front(); right.pop_front(); }
        rebalance();
        return val;
    }

    int popMiddle() {
        if (left.empty() && right.empty()) return -1;
        int val;
        if (left.size() >= right.size()) { val = left.back(); left.pop_back(); }
        else { val = right.front(); right.pop_front(); }
        rebalance();
        return val;
    }

    int popBack() {
        if (left.empty() && right.empty()) return -1;
        int val;
        if (!right.empty()) { val = right.back(); right.pop_back(); }
        else { val = left.back(); left.pop_back(); }
        rebalance();
        return val;
    }
};

int main() {
    FrontMiddleBackQueue q;
    q.pushFront(1);
    q.pushBack(2);
    q.pushMiddle(3);
    q.pushMiddle(4);
    cout << q.popFront() << endl;
    cout << q.popMiddle() << endl;
    cout << q.popMiddle() << endl;
    cout << q.popBack() << endl;
    cout << q.popFront() << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Front/Middle ops | Back ops | Space |
|---|---|---|---|
| Brute Force, single list | O(n) | O(1) amortized | O(n) |
| Optimized, two balanced deques | O(1) | O(1) | O(n) |

---

## 11. Key Takeaways

- Splitting a sequence into two balanced halves gives O(1) access at three points (both outer ends plus the boundary) instead of just the ends.
- A shared rebalance step, run after every mutating operation, keeps the size invariant intact with at most one element moved per call.
- The "left is allowed one extra element" convention is what makes the front-favoring tie-break for middle operations fall out naturally, without any special-case code.

---

## 12. Final Summary

Design Front Middle Back Queue is solved with two balanced deques, left and right, kept within one element of each other in size. Front and back operations touch the outer ends directly, while middle operations touch the shared boundary, giving O(1) time for all six operations, with a lightweight rebalance step preserving the size invariant after every call.

---

# Practice in the code editor

## Problem

Design a queue that supports push and pop operations in the front, middle, and back.

Implement the FrontMiddleBack class:
- FrontMiddleBack() Initializes the queue.
- void pushFront(int val) Adds val to the front of the queue.
- void pushMiddle(int val) Adds val to the middle of the queue.
- void pushBack(int val) Adds val to the back of the queue.
- int popFront() Removes the front element of the queue and returns it. If the queue is empty, return -1.
- int popMiddle() Removes the middle element of the queue and returns it. If the queue is empty, return -1.
- int popBack() Removes the back element of the queue and returns it. If the queue is empty, return -1.

Notice that when there are two middle position choices, the operation is performed on the frontmost middle position choice. For example:
- Pushing 6 into the middle of [1, 2, 3, 4, 5] results in [1, 2, 6, 3, 4, 5].
- Popping the middle from [1, 2, 3, 4, 5, 6] returns 3 and results in [1, 2, 4, 5, 6].

With 0 based positions and len elements in the queue, pushMiddle inserts the new value at position floor(len / 2) and popMiddle removes the element at position floor((len - 1) / 2).

Input format: the first line contains q, the number of operations. Each of the next q lines is one operation: pushFront val, pushMiddle val, pushBack val, popFront, popMiddle, or popBack.

Output format: for every pop operation print the returned value on its own line, in order. Push operations print nothing.

## Examples

**Example 1**

```
Input:  operations = [pushFront(1), pushBack(2), pushMiddle(3), pushMiddle(4), popFront(), popMiddle(), popMiddle(), popBack(), popFront()]
Output: [1,3,4,2,-1]
```

pushFront(1) gives [1], pushBack(2) gives [1, 2], pushMiddle(3) gives [1, 3, 2], pushMiddle(4) gives [1, 4, 3, 2]. popFront() returns 1 leaving [4, 3, 2]. popMiddle() returns 3 leaving [4, 2]. popMiddle() returns 4 (the frontmost of the two middles) leaving [2]. popBack() returns 2 leaving []. popFront() returns -1 because the queue is empty.
**Example 2**

```
Input:  operations = [popFront(), pushMiddle(5), pushFront(6), pushBack(7), popMiddle()]
Output: [-1,5]
```

popFront() on the empty queue returns -1. pushMiddle(5) gives [5], pushFront(6) gives [6, 5], pushBack(7) gives [6, 5, 7], and popMiddle() returns the middle element 5.

## Constraints

- `1 <= val <= 10^9`
- `At most 1000 calls will be made to pushFront, pushMiddle, pushBack, popFront, popMiddle, and popBack.`

## Hints

<details><summary>Hint 1</summary>

Split the queue into two deques, left and right, keeping left.size() equal to or exactly one more than right.size().

</details>

<details><summary>Hint 2</summary>

Front and back operations touch the respective outer ends directly.

</details>

<details><summary>Hint 3</summary>

Middle operations touch the boundary: operate on left's back if left.size() >= right.size(), otherwise on right's front, then rebalance by moving at most one element.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;

    // Write your solution here.
    // Read q operations: pushFront/pushMiddle/pushBack take a value
    // arg; popFront/popMiddle/popBack take none. Use two deques, left
    // and right, keeping left.size() in {right.size(), right.size()+1}.
    // Print one line per pop* call's result, nothing for push* calls.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int q = sc.nextInt();

        // Write your solution here.
        // Read q operations: pushFront/pushMiddle/pushBack take a value
        // arg; popFront/popMiddle/popBack take none. Use two deques, left
        // and right, keeping left.size() in {right.size(), right.size()+1}.
        // Print one line per pop* call's result, nothing for push* calls.
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # Read q operations: pushFront/pushMiddle/pushBack take a value
    # arg; popFront/popMiddle/popBack take none. Use two deques, left
    # and right, keeping len(left) in {len(right), len(right)+1}.
    # Print one line per pop* call's result, nothing for push* calls.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// Read q operations: pushFront/pushMiddle/pushBack take a value
// arg; popFront/popMiddle/popBack take none. Use two deques, left
// and right, keeping left.length in {right.length, right.length+1}.
// Print one line per pop* call's result, nothing for push* calls.

```

## Sample test cases

**Test 1**

Input:

```
9
pushFront 1
pushBack 2
pushMiddle 3
pushMiddle 4
popFront
popMiddle
popMiddle
popBack
popFront
```

Expected output:

```
1
3
4
2
-1
```
**Test 2**

Input:

```
5
popFront
pushMiddle 5
pushFront 6
pushBack 7
popMiddle
```

Expected output:

```
-1
5
```

