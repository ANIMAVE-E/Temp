# Design Hit Counter

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: Queue, Design, Sliding Window · Category: Queues

> Design a hit counter that counts hits received in the past 5 minutes using a sliding-window queue.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-hit-counter  
Code editor: https://algorithmxlr8.io/solve-dsa/design-hit-counter

## 1. Problem Statement

Design a hit counter that counts the number of hits received in the past 5 minutes (300 seconds). Implement the HitCounter class with two operations: hit(timestamp), which records a hit at the given timestamp, and getHits(timestamp), which returns the number of hits recorded in the inclusive time window (timestamp - 300, timestamp].

> **Constraint**
> 
> Timestamps passed to hit and getHits are strictly non-decreasing across all calls, and time is measured in seconds. Multiple hits can arrive at the same timestamp.

![](../images/design-hit-counter/1785057611973-761445236.png)

*Hits enter a queue; stale hits are evicted before every count query.*

| Field | Details |
|---|---|
| Operations | hit(timestamp), getHits(timestamp) |
| Window | Inclusive of (timestamp - 300, timestamp], i.e. the past 300 seconds |
| Constraint | timestamp is a positive, non-decreasing sequence across calls |
| Goal | Design each operation to run efficiently (amortized O(1) or better) |

---

## 2. Pattern Detection

Whenever a problem asks how many events happened in the last X time units, with new events always arriving in non-decreasing time order, that is a sliding time window over a stream. A queue is the natural structure: new hits are appended at the back, and hits that fall outside the window are removed from the front, since timestamps only increase.

> 💡 **Connection**
> 
> This is the same family as Number of Recent Calls (a fixed 3000ms window), but framed as a full class with hit and getHits as separate operations instead of one combined ping method.

---

## 3. Understand the Problem

Think of a turnstile counter at a subway station that only cares about entries from the last 5 minutes. Every time someone walks through, that entry is logged with its time. When asked how many people entered recently, the counter forgets any entry older than 5 minutes and reports what remains.

![](../images/design-hit-counter/1785057613912-996432836.png)

*Old entries expire out of the window; only recent ones count.*

- hit(timestamp) simply records that a hit happened at that exact time.
- getHits(timestamp) must count only the hits whose recorded time satisfies t > timestamp - 300.
- Since timestamps are non-decreasing, once a hit falls outside the window it can never re-enter it later, so it can be permanently discarded.

---

## 4. Understand with Examples

Trace: hit(1), hit(2), hit(3), getHits(4), hit(300), getHits(300), getHits(301).

| Call | Queue after | Window start (t-300) | Result |
|---|---|---|---|
| hit(1) | [1] | - | - |
| hit(2) | [1, 2] | - | - |
| hit(3) | [1, 2, 3] | - | - |
| getHits(4) | [1, 2, 3] | -296, nothing evicted | 3 |
| hit(300) | [1, 2, 3, 300] | - | - |
| getHits(300) | [1, 2, 3, 300] | 0, nothing evicted since 1 > 0 | 4 |
| getHits(301) | [2, 3, 300] | 1, evicts timestamp 1 since 1 <= 1 | 3 |

> **Answer**
> 
> At getHits(301), the window start is 1, and timestamp 1 satisfies 1  1, so they remain, giving a result of 3.

---

## 5. How Should We Think?

The direct approach is to store every hit and, on each getHits call, scan the entire history to count how many fall in the window. This works but repeats work on every query.

Since timestamps never decrease, hits leave the window in the same order they entered it, first in first out. A queue lets us evict expired hits from the front without ever having to look at hits still inside the window, so each hit is evicted at most once across the whole run.

---

## 6. Brute Force Solution

Store every hit timestamp in a list. On getHits, iterate through the entire list and count timestamps satisfying t > timestamp - 300.

**python**

```python
class HitCounter:
    def __init__(self):
        self.hits = []

    def hit(self, timestamp):
        self.hits.append(timestamp)

    def get_hits(self, timestamp):
        count = 0
        for t in self.hits:
            if t > timestamp - 300:
                count += 1
        return count


if __name__ == "__main__":
    counter = HitCounter()
    counter.hit(1)
    counter.hit(2)
    counter.hit(3)
    print(counter.get_hits(4))
    counter.hit(300)
    print(counter.get_hits(300))
    print(counter.get_hits(301))
```

**java**

```java
import java.util.*;

public class Main {
    static class HitCounter {
        List<Integer> hits = new ArrayList<>();

        void hit(int timestamp) {
            hits.add(timestamp);
        }

        int getHits(int timestamp) {
            int count = 0;
            for (int t : hits) {
                if (t > timestamp - 300) count++;
            }
            return count;
        }
    }

    public static void main(String[] args) {
        HitCounter counter = new HitCounter();
        counter.hit(1);
        counter.hit(2);
        counter.hit(3);
        System.out.println(counter.getHits(4));
        counter.hit(300);
        System.out.println(counter.getHits(300));
        System.out.println(counter.getHits(301));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class HitCounter {
public:
    vector<int> hits;

    void hit(int timestamp) {
        hits.push_back(timestamp);
    }

    int getHits(int timestamp) {
        int count = 0;
        for (int t : hits) {
            if (t > timestamp - 300) count++;
        }
        return count;
    }
};

int main() {
    HitCounter counter;
    counter.hit(1);
    counter.hit(2);
    counter.hit(3);
    cout << counter.getHits(4) << endl;
    counter.hit(300);
    cout << counter.getHits(300) << endl;
    cout << counter.getHits(301) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time (hit) | O(1) | Just append to the list |
| Time (getHits) | O(n) | Rescans every stored hit, including ones long expired |
| Space | O(n) | Every hit is kept forever, even expired ones |

> **Bottleneck**
> 
> The list only ever grows, and old hits that will never matter again are still scanned on every single getHits call. This wastes work that a queue-based eviction avoids.

---

## 8. Optimize the Solution

Use a queue (deque) to store hit timestamps in arrival order. On getHits, before counting, pop expired timestamps (those satisfying t <= timestamp - 300) off the front of the queue and discard them permanently, since they can never become valid again as timestamps only increase. The count is then simply the size of the remaining queue.

- hit(timestamp): push timestamp to the back of the queue, O(1).
- getHits(timestamp): pop from the front while the front value <= timestamp - 300, then return the queue size.
- Each hit is pushed once and popped at most once across the entire sequence of calls, giving amortized O(1) per operation.

---

## 9. Optimized Solution

**python**

```python
from collections import deque


class HitCounter:
    def __init__(self):
        self.q = deque()

    def hit(self, timestamp):
        self.q.append(timestamp)

    def get_hits(self, timestamp):
        while self.q and self.q[0] <= timestamp - 300:
            self.q.popleft()
        return len(self.q)


if __name__ == "__main__":
    counter = HitCounter()
    counter.hit(1)
    counter.hit(2)
    counter.hit(3)
    print(counter.get_hits(4))
    counter.hit(300)
    print(counter.get_hits(300))
    print(counter.get_hits(301))
```

**java**

```java
import java.util.*;

public class Main {
    static class HitCounter {
        Deque<Integer> queue = new ArrayDeque<>();

        void hit(int timestamp) {
            queue.addLast(timestamp);
        }

        int getHits(int timestamp) {
            while (!queue.isEmpty() && queue.peekFirst() <= timestamp - 300) {
                queue.pollFirst();
            }
            return queue.size();
        }
    }

    public static void main(String[] args) {
        HitCounter counter = new HitCounter();
        counter.hit(1);
        counter.hit(2);
        counter.hit(3);
        System.out.println(counter.getHits(4));
        counter.hit(300);
        System.out.println(counter.getHits(300));
        System.out.println(counter.getHits(301));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class HitCounter {
public:
    deque<int> q;

    void hit(int timestamp) {
        q.push_back(timestamp);
    }

    int getHits(int timestamp) {
        while (!q.empty() && q.front() <= timestamp - 300) {
            q.pop_front();
        }
        return q.size();
    }
};

int main() {
    HitCounter counter;
    counter.hit(1);
    counter.hit(2);
    counter.hit(3);
    cout << counter.getHits(4) << endl;
    counter.hit(300);
    cout << counter.getHits(300) << endl;
    cout << counter.getHits(301) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | hit | getHits | Space |
|---|---|---|---|
| Brute Force, list rescan | O(1) | O(n) | O(n) |
| Optimized, queue + eviction | O(1) | Amortized O(1) | O(n) worst case, bounded by hits within the last 300s |

---

## 11. Key Takeaways

- Non-decreasing timestamps plus a fixed time window is a strong signal for a queue-based sliding window.
- Evicted elements never need to be revisited, which is what makes the eviction loop amortized O(1) per operation overall.
- The same eviction-from-the-front pattern applies to any count events within the last X time units streaming design problem.

---

## 12. Final Summary

Design Hit Counter is solved by storing hits in a queue in arrival order and lazily evicting expired hits from the front whenever getHits is called. Because timestamps never decrease, this eviction is safe, permanent, and amortized O(1) per hit, turning an O(n) per-query brute force into an efficient streaming counter.

---

# Practice in the code editor

## Problem

Design a hit counter which counts the number of hits received in the past 5 minutes (i.e., the past 300 seconds).

Your system should accept a timestamp parameter (in seconds granularity), and you may assume that calls are being made to the system in chronological order (i.e., timestamp is monotonically increasing). Several hits may arrive roughly at the same time.

Implement the HitCounter class:
- HitCounter() Initializes the object of the hit counter system.
- void hit(int timestamp) Records a hit that happened at timestamp (in seconds). Several hits may happen at the same timestamp.
- int getHits(int timestamp) Returns the number of hits in the past 5 minutes from timestamp (i.e., the past 300 seconds).

Precisely, getHits(timestamp) counts the recorded hits whose time t satisfies timestamp - 300 < t <= timestamp. A hit exactly 300 seconds old is no longer counted.

Follow up: What if the number of hits per second could be huge? Does your design scale?

Input format: the first line contains q, the number of operations. Each of the next q lines is one operation: hit timestamp, or getHits timestamp.

Output format: for every getHits operation print the returned count on its own line, in order. hit prints nothing.

## Examples

**Example 1**

```
Input:  operations = [hit(1), hit(2), hit(3), getHits(4), hit(300), getHits(300), getHits(301)]
Output: [3,4,3]
```

hit(1), hit(2) and hit(3) record three hits. getHits(4) counts hits in (-296, 4], which is all 3. hit(300) records a hit at 300. getHits(300) counts hits in (0, 300], which is all 4. getHits(301) counts hits in (1, 301], so the hit at 1 is now too old and the answer is 3.
**Example 2**

```
Input:  operations = [hit(100), getHits(100), getHits(400), getHits(401)]
Output: [1,0,0]
```

hit(100) records one hit. getHits(100) returns 1. getHits(400) looks at (100, 400], and the hit at exactly 100 is excluded, so it returns 0. getHits(401) also returns 0.

## Constraints

- `1 <= timestamp <= 2 * 10^9`
- `All the calls are being made to the system in chronological order (i.e., timestamp is monotonically increasing).`
- `At most 300 calls will be made to hit and getHits.`

## Hints

<details><summary>Hint 1</summary>

Store hit timestamps in a queue in arrival order.

</details>

<details><summary>Hint 2</summary>

On getHits, pop timestamps from the front of the queue while they are <= timestamp - 300, since timestamps only increase and those hits can never be valid again.

</details>

<details><summary>Hint 3</summary>

After eviction, the queue's size is exactly the answer.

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
    // Read q operations, each either "hit timestamp" or "getHits timestamp".
    // Maintain a queue of hit timestamps; on getHits, evict timestamps
    // <= timestamp - 300 from the front, then report the queue size.
    // Print one line per getHits call, nothing for hit.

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
        // Read q operations, each either "hit timestamp" or "getHits timestamp".
        // Maintain a queue of hit timestamps; on getHits, evict timestamps
        // <= timestamp - 300 from the front, then report the queue size.
        // Print one line per getHits call, nothing for hit.
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # Read q operations, each either "hit timestamp" or "getHits timestamp".
    # Maintain a queue of hit timestamps; on getHits, evict timestamps
    # <= timestamp - 300 from the front, then report the queue size.
    # Print one line per getHits call, nothing for hit.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);
const ops = data.slice(1, 1 + q);

// Write your solution here.
// Each op line is either "hit timestamp" or "getHits timestamp".
// Maintain a queue of hit timestamps; on getHits, evict timestamps
// <= timestamp - 300 from the front, then report the queue size.
// Print one line per getHits call, nothing for hit.

```

## Sample test cases

**Test 1**

Input:

```
7
hit 1
hit 2
hit 3
getHits 4
hit 300
getHits 300
getHits 301
```

Expected output:

```
3
4
3
```
**Test 2**

Input:

```
4
hit 100
getHits 100
getHits 400
getHits 401
```

Expected output:

```
1
0
0
```

