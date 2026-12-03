# First Unique Number

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: Deque, Design, Hash Map · Category: Deque

> Design a data structure returning the first unique number in a growing stream, using a lazily-evicted queue of candidates.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/first-unique-number  
Code editor: https://algorithmxlr8.io/solve-dsa/first-unique-number

## 1. Problem Statement

Design a FirstUnique class, initialized with an array nums. Support showFirstUnique(), which returns the value of the first unique number in the stream seen so far (or -1 if none exists), and add(value), which appends a new number to the stream.

![](../images/first-unique-number/1785060738897-997403249.png)

*A queue of candidate unique values is lazily cleaned of entries that have since become duplicates.*

| Field | Details |
|---|---|
| Constructor | nums[] (the initial stream) |
| add(value) | Appends value to the stream |
| showFirstUnique() | Returns the first value in stream order that has appeared exactly once so far, or -1 |
| Goal | Both operations should run efficiently even with a long stream history |

---

## 2. Pattern Detection

"First X so far in a growing stream" is a classic queue pattern: maintain candidates in arrival order, and lazily discard the front whenever it no longer satisfies the property being tracked (here, uniqueness). This mirrors the lazy-deletion idea used for priority structures, but with a plain FIFO queue instead of a heap, since order of first appearance (not priority) is what matters.

> 💡 **Connection**
> 
> The exact same lazy-front-eviction pattern as Design Hit Counter, just evicting on "count exceeded 1" instead of "timestamp expired."

---

## 3. Understand the Problem

Picture a waiting line of values, each entering in the order first seen. If a value shows up again later, it loses its "unique" status, but rather than searching the line to remove it immediately, that cleanup is deferred until someone actually asks for the front of the line.

![](../images/first-unique-number/1785060743734-62520665.png)

*A value that repeats loses its unique status, cleaned up only when queried.*

- A value enters the candidate queue only the FIRST time it is seen (its count goes from 0 to 1).
- A count map tracks how many times each value has appeared in total.
- showFirstUnique lazily pops the front of the queue while its count exceeds 1, since such entries are permanently disqualified once a value repeats.

---

## 4. Understand with Examples

Initial stream [2,3,5]. Then add(5), add(2), add(3), interleaved with showFirstUnique calls.

| Call | Queue after cleanup | Result |
|---|---|---|
| showFirstUnique() | [2, 3, 5] (all unique) | 2 |
| add(5) | 5 now has count 2, queue unchanged (5 already in queue, not re-added) | - |
| showFirstUnique() | [2, 3, 5], but 5 is stale | 2 (front is still 2) |
| add(2) | 2 now has count 2 | - |
| showFirstUnique() | pop stale 2, pop stale 5, front is now 3 | 3 |
| add(3) | 3 now has count 2 | - |
| showFirstUnique() | pop stale 3, queue now empty | -1 |

> **Answer**
> 
> The sequence of showFirstUnique results is [2, 2, 3, -1], matching the expected LeetCode example exactly.

---

## 5. How Should We Think?

A direct approach keeps the full history in order and, on every showFirstUnique call, scans it from the start looking for the first value with count exactly 1. This is correct but rescans potentially the entire history on every single query.

Since a value that becomes non-unique STAYS non-unique forever (counts only increase), a queue holding only values that were unique when first seen can be lazily cleaned: pop stale (now-duplicated) entries from the front until either the queue empties or a genuinely still-unique value is found. Each value is pushed once and popped at most once across the whole run, giving amortized O(1) per operation.

---

## 6. Brute Force Solution

Keep the full stream history in a list and a count map. On showFirstUnique, scan the history from the start for the first value with count exactly 1.

**python**

```python
class FirstUnique:
    def __init__(self, nums):
        self.history = []
        self.count = {}
        for n in nums:
            self.add(n)

    def add(self, value):
        self.history.append(value)
        self.count[value] = self.count.get(value, 0) + 1

    def show_first_unique(self):
        for v in self.history:
            if self.count[v] == 1:
                return v
        return -1


if __name__ == "__main__":
    fu = FirstUnique([2, 3, 5])
    print(fu.show_first_unique())
    fu.add(5)
    print(fu.show_first_unique())
    fu.add(2)
    print(fu.show_first_unique())
    fu.add(3)
    print(fu.show_first_unique())
```

**java**

```java
import java.util.*;

public class Main {
    static class FirstUnique {
        List<Integer> history = new ArrayList<>();
        Map<Integer, Integer> count = new HashMap<>();

        FirstUnique(int[] nums) {
            for (int n : nums) add(n);
        }

        void add(int value) {
            history.add(value);
            count.merge(value, 1, Integer::sum);
        }

        int showFirstUnique() {
            for (int v : history) {
                if (count.get(v) == 1) return v;
            }
            return -1;
        }
    }

    public static void main(String[] args) {
        FirstUnique fu = new FirstUnique(new int[]{2, 3, 5});
        System.out.println(fu.showFirstUnique());
        fu.add(5);
        System.out.println(fu.showFirstUnique());
        fu.add(2);
        System.out.println(fu.showFirstUnique());
        fu.add(3);
        System.out.println(fu.showFirstUnique());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class FirstUnique {
public:
    vector<int> history;
    unordered_map<int, int> count;

    FirstUnique(vector<int>& nums) {
        for (int n : nums) add(n);
    }

    void add(int value) {
        history.push_back(value);
        count[value]++;
    }

    int showFirstUnique() {
        for (int v : history) {
            if (count[v] == 1) return v;
        }
        return -1;
    }
};

int main() {
    vector<int> nums = {2, 3, 5};
    FirstUnique fu(nums);
    cout << fu.showFirstUnique() << endl;
    fu.add(5);
    cout << fu.showFirstUnique() << endl;
    fu.add(2);
    cout << fu.showFirstUnique() << endl;
    fu.add(3);
    cout << fu.showFirstUnique() << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| add | O(1) | Appends to history and updates the count map |
| showFirstUnique | O(n) | n is the total stream length seen so far, rescanned every call |
| Space | O(n) | The full history list plus the count map |

> **Bottleneck**
> 
> A long stream with many showFirstUnique calls repeats the same linear scan over already-checked-and-rejected duplicate entries every time.

---

## 8. Optimize the Solution

Maintain a queue containing only values that were unique at the moment they were first added. On add, push a new value only when its count transitions from 0 to 1. On showFirstUnique, pop stale entries (count > 1) from the front until the front is genuinely unique or the queue is empty, then return that front value or -1.

- add(value): increment its count; push to the queue only if this is its first appearance (count becomes 1).
- showFirstUnique(): pop stale front entries (count > 1), then return the front value, or -1 if the queue is empty.
- Each value is pushed at most once and popped at most once across the entire run, giving amortized O(1) per operation.

---

## 9. Optimized Solution

**python**

```python
from collections import deque


class FirstUnique:
    def __init__(self, nums):
        self.queue = deque()
        self.count = {}
        for n in nums:
            self.add(n)

    def add(self, value):
        self.count[value] = self.count.get(value, 0) + 1
        if self.count[value] == 1:
            self.queue.append(value)

    def show_first_unique(self):
        while self.queue and self.count[self.queue[0]] > 1:
            self.queue.popleft()
        return self.queue[0] if self.queue else -1


if __name__ == "__main__":
    fu = FirstUnique([2, 3, 5])
    print(fu.show_first_unique())
    fu.add(5)
    print(fu.show_first_unique())
    fu.add(2)
    print(fu.show_first_unique())
    fu.add(3)
    print(fu.show_first_unique())
```

**java**

```java
import java.util.*;

public class Main {
    static class FirstUnique {
        Deque<Integer> queue = new ArrayDeque<>();
        Map<Integer, Integer> count = new HashMap<>();

        FirstUnique(int[] nums) {
            for (int n : nums) add(n);
        }

        void add(int value) {
            count.merge(value, 1, Integer::sum);
            if (count.get(value) == 1) {
                queue.addLast(value);
            }
        }

        int showFirstUnique() {
            while (!queue.isEmpty() && count.get(queue.peekFirst()) > 1) {
                queue.pollFirst();
            }
            return queue.isEmpty() ? -1 : queue.peekFirst();
        }
    }

    public static void main(String[] args) {
        FirstUnique fu = new FirstUnique(new int[]{2, 3, 5});
        System.out.println(fu.showFirstUnique());
        fu.add(5);
        System.out.println(fu.showFirstUnique());
        fu.add(2);
        System.out.println(fu.showFirstUnique());
        fu.add(3);
        System.out.println(fu.showFirstUnique());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class FirstUnique {
public:
    deque<int> q;
    unordered_map<int, int> count;

    FirstUnique(vector<int>& nums) {
        for (int n : nums) add(n);
    }

    void add(int value) {
        count[value]++;
        if (count[value] == 1) {
            q.push_back(value);
        }
    }

    int showFirstUnique() {
        while (!q.empty() && count[q.front()] > 1) {
            q.pop_front();
        }
        return q.empty() ? -1 : q.front();
    }
};

int main() {
    vector<int> nums = {2, 3, 5};
    FirstUnique fu(nums);
    cout << fu.showFirstUnique() << endl;
    fu.add(5);
    cout << fu.showFirstUnique() << endl;
    fu.add(2);
    cout << fu.showFirstUnique() << endl;
    fu.add(3);
    cout << fu.showFirstUnique() << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | add | showFirstUnique | Space |
|---|---|---|---|
| Brute Force, full history rescan | O(1) | O(n) | O(n) |
| Optimized, lazy-eviction queue | O(1) | Amortized O(1) | O(n) |

---

## 11. Key Takeaways

- "First X so far" in a stream is a queue-of-candidates pattern with lazy eviction, whenever the disqualifying condition is one-directional (a value can lose eligibility but never regain it).
- Only push a value to the candidate queue on its first appearance, avoiding duplicate queue entries entirely.
- This same lazy-front-eviction idea (queue plus a source-of-truth count/state map) reapplies to any streaming "first valid item" query.

---

## 12. Final Summary

First Unique Number is solved with a queue of candidate values (pushed only on first appearance) paired with a count map as the source of truth. showFirstUnique lazily discards front entries that have since become duplicates, giving amortized O(1) time per operation since each value is pushed and popped at most once across the whole stream.

---

# Practice in the code editor

## Problem

You have a queue of integers, you need to retrieve the first unique integer in the queue.

Implement the FirstUnique class:
- FirstUnique(int[] nums) Initializes the object with the numbers in the queue.
- int showFirstUnique() returns the value of the first unique integer of the queue, and returns -1 if there is no such integer.
- void add(int value) insert value to the queue.

A value is unique when it has appeared exactly once among all numbers in the queue so far (the initial numbers plus every added value). The first unique integer is the earliest one in queue order. Once a value has appeared twice it can never be unique again.

Input format: the first line contains n, the number of initial values. The second line contains the n initial values separated by spaces (this line would be blank if n were 0). The third line contains q, the number of operations. Each of the next q lines is one operation: either "add value" or "showFirstUnique".

Output format: for every showFirstUnique operation print its result on its own line, in the order the operations are given. add operations print nothing.

## Examples

**Example 1**

```
Input:  nums = [2,3,5], operations = ["showFirstUnique","add 5","showFirstUnique","add 2","showFirstUnique","add 3","showFirstUnique"]
Output: [2,2,3,-1]
```

The queue starts as [2,3,5] and the first unique is 2. After add 5 the queue is [2,3,5,5]; 5 is no longer unique but 2 still is, so 2. After add 2 the queue is [2,3,5,5,2]; 2 is no longer unique, so the first unique is 3. After add 3 every value appears twice, so -1.
**Example 2**

```
Input:  nums = [7,7,7,7,7,7], operations = ["showFirstUnique"]
Output: [-1]
```

7 appears six times, so there is no unique value and showFirstUnique returns -1.

## Constraints

- `1 <= nums.length <= 10^5`
- `1 <= nums[i] <= 10^8`
- `1 <= value <= 10^8`
- `At most 50000 calls will be made to showFirstUnique and add`

## Hints

<details><summary>Hint 1</summary>

Maintain a queue of candidate values, pushing a value only the first time it is seen.

</details>

<details><summary>Hint 2</summary>

Track a count map recording how many times each value has appeared in total.

</details>

<details><summary>Hint 3</summary>

On showFirstUnique, pop entries from the front of the queue whose count now exceeds 1, since a value can never regain uniqueness once it repeats.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];
    int q;
    cin >> q;

    // Write your solution here.
    // Read q operations, each "add value" or "showFirstUnique". Keep a
    // queue of values that were unique when first seen, plus a count
    // map. On showFirstUnique, pop stale (count > 1) entries from the
    // front, then print the front value or -1 if empty.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();
        int q = sc.nextInt();

        // Write your solution here.
        // Read q operations, each "add value" or "showFirstUnique". Keep a
        // queue of values that were unique when first seen, plus a count
        // map. On showFirstUnique, pop stale (count > 1) entries from the
        // front, then print the front value or -1 if empty.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))
    q = int(input())

    # Write your solution here.
    # Read q operations, each "add value" or "showFirstUnique". Keep a
    # queue of values that were unique when first seen, plus a count
    # map. On showFirstUnique, pop stale (count > 1) entries from the
    # front, then print the front value or -1 if empty.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(data[idx++]);
const nums = data[idx++].split(' ').map(Number).filter((x) => !Number.isNaN(x));
const q = parseInt(data[idx++]);

// Write your solution here.
// Read q operations, each "add value" or "showFirstUnique". Keep a
// queue of values that were unique when first seen, plus a count
// map. On showFirstUnique, pop stale (count > 1) entries from the
// front, then print the front value or -1 if empty.

```

## Sample test cases

**Test 1**

Input:

```
3
2 3 5
7
showFirstUnique
add 5
showFirstUnique
add 2
showFirstUnique
add 3
showFirstUnique
```

Expected output:

```
2
2
3
-1
```
**Test 2**

Input:

```
6
7 7 7 7 7 7
1
showFirstUnique
```

Expected output:

```
-1
```

