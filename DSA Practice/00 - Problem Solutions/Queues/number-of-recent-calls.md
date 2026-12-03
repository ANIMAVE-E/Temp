# Number of Recent Calls

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: queues · Category: Queues

> Brute force to optimized: rescanning all history every call versus a sliding-window queue that actively evicts stale entries.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-recent-calls  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-recent-calls

## 1. Problem Statement

Implement the RecentCounter class, which counts the number of recent requests within a certain time frame: ping(t) adds a new request at time t (milliseconds) and returns the number of requests that have happened in the inclusive range [t - 3000, t] (including this new request itself). It is guaranteed that every call to ping uses a STRICTLY LARGER value of t than the previous call.

![](../images/number-of-recent-calls/1785054368001-651863876.png)

*A queue of timestamps directly models "recent requests": new pings enqueue at the back, and stale ones (older than the 3000ms window) are evicted from the front*

| Aspect | Detail |
|---|---|
| Input | A sequence of calls to ping(t), with strictly increasing t values |
| Output | For each ping, the count of requests within the last 3000 milliseconds |
| Goal | Answer each ping in efficient (amortized O(1)) time, rather than rescanning all history each time |
| Constraints | 1 <= t <= 10^9; each call to ping uses a t value strictly greater than the previous call's; at most 10^4 calls to ping |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Requests must be evicted once they fall OUTSIDE a sliding time window | A queue (FIFO), since the OLDEST requests are always the ones that expire first, exactly matching first-in-first-out order |
| Timestamps arrive in STRICTLY INCREASING order | This guarantees the queue naturally stays sorted, so evicting from the front (oldest first) is always correct without needing to search |

---

## 3. Understand the Problem

Every ping needs to know how many OTHER pings (including itself) fall within the last 3000 milliseconds; since pings arrive in increasing time order, the oldest pings are always the first ones to become too old and need removing.

> **Analogy: A Line at a Ticket Counter With a 3000ms "Recently Served" Window**
> 
> Imagine tracking how many customers have been served in just the last few minutes at a busy counter, where customers are served strictly in the order they arrive. The OLDEST customer still being counted is always the first one to eventually fall outside the tracked window; removing them from the FRONT of a waiting line (a queue) as time passes is exactly the right structure for this.

![](../images/number-of-recent-calls/1785054369992-407539470.png)

*Each ping enqueues its timestamp, then the front of the queue is repeatedly dequeued while too old; the remaining queue size is the answer*

---

## 4. Understand with Examples

### Example: ping(1), ping(100), ping(3001), ping(3002)

| Call | Queue after | Answer | Why |
|---|---|---|---|
| ping(1) | [1] | 1 | The only ping so far, and 1 >= 1-3000 |
| ping(100) | [1,100] | 2 | Both 1 and 100 are >= 100-3000=-2900 |
| ping(3001) | [1,100,3001] | 3 | All three are >= 3001-3000=1 (1 is exactly at the boundary, inclusive) |
| ping(3002) | [100,3001,3002] | 3 | 1 is now < 3002-3000=2, so it is evicted; the remaining 3 are all within range |

---

## 5. How Should We Think?

Before rescanning the ENTIRE history of pings on every single call (wasteful, since most of that history was already confirmed to be recent or already evicted), notice that a queue directly and efficiently maintains "only the currently-recent pings" at all times.

> 💡 **Building the Intuition**
> 
> Observation 1: Since pings arrive in STRICTLY INCREASING time order, the queue (if maintained correctly) is always naturally sorted, with the OLDEST ping always at the front.  
>   
> Observation 2: When a new ping arrives, only pings older than (t - 3000) need to be removed; since the queue is sorted, these are EXACTLY the ones sitting at the front, removable one at a time until the front is no longer too old.  
>   
> Observation 3: After evicting every stale ping from the front, whatever REMAINS in the queue is, by definition, exactly the set of pings within the last 3000ms, so the queue's current SIZE directly answers the question.  
>   
> Observation 4: Each ping is added to the queue exactly once, and removed from the queue at most once (whenever it eventually becomes stale), meaning the TOTAL work across all calls is bounded, even though a single call MIGHT evict many old pings at once.

This is a sliding-window queue technique: enqueue each new ping, then evict stale pings from the front until only recent ones remain; the queue's size directly answers each call.

---

## 6. Brute Force Solution

Remember every ping timestamp ever seen, and for each new ping, rescan the ENTIRE history, counting how many fall within the last 3000ms.

### Step by step algorithm

- Store every ping timestamp in a list, in order.
- For each new ping, scan the entire list, counting timestamps that are >= (t - 3000).

**python**

```python
class RecentCounter:
    def __init__(self):
        self.times = []                                                    # remember every ping's timestamp, in order

    def ping(self, t):
        self.times.append(t)
        count = 0
        for time in self.times:                                           # rescan ALL pings every time, counting the recent ones
            if time >= t - 3000:
                count += 1
        return count


if __name__ == "__main__":
    rc = RecentCounter()
    print([rc.ping(t) for t in [1, 100, 3001, 3002]])
```

**java**

```java
import java.util.*;

public class Main {
    class RecentCounter {
        List<Integer> times = new ArrayList<>();                                    // remember every ping's timestamp, in order

        int ping(int t) {
            times.add(t);
            int count = 0;
            for (int time : times) {                                                    // rescan ALL pings every time, counting the recent ones
                if (time >= t - 3000) count++;
            }
            return count;
        }
    }

    public static void main(String[] args) {
        RecentCounter rc = new RecentCounter();
        for (int t : new int[]{1, 100, 3001, 3002}) System.out.println(rc.ping(t));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class RecentCounter {
public:
    vector<int> times;                                                                // remember every ping's timestamp, in order

    int ping(int t) {
        times.push_back(t);
        int count = 0;
        for (int time : times) {                                                          // rescan ALL pings every time, counting the recent ones
            if (time >= t - 3000) count++;
        }
        return count;
    }
};

int main() {
    RecentCounter rc;
    for (int t : {1, 100, 3001, 3002}) cout << rc.ping(t) << endl;
    return 0;
}
```

### Why the code is written this way

- Storing every timestamp directly reflects "remember the full history," making the counting logic straightforward, if repetitive.
- Rescanning the entire list every call directly implements the definition, but revisits already-confirmed-recent (or already-known-stale) entries unnecessarily.

---

## 7. Analyze the Brute Force

Correctly counts recent requests, since a full rescan always finds every timestamp within the required range.

> **Time and Space Complexity**
> 
> **Time:** O(n) per call in the worst case, O(n^2) total across n calls.  
> **Space:** O(n), for the growing list of all timestamps.

**Limitation:** rescanning ALL history on every call is wasteful, especially as old, already-stale timestamps accumulate; a queue that actively evicts stale entries keeps only what is actually needed.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force keeps EVERY timestamp forever, rescanning all of them each call. Instead, use a queue: enqueue each new ping, then repeatedly dequeue from the FRONT while it is older than (t - 3000). Since the queue naturally stays sorted (timestamps arrive in increasing order), this always correctly evicts exactly the stale entries, and the resulting queue size directly answers the question.

Maintain a queue (deque). On ping(t): enqueue t at the back; while the front of the queue is < t - 3000, dequeue it; return the queue's current size.

---

## 9. Optimized Solution

Enqueue each new ping, evict stale entries from the front, and return the queue's size directly.

### Dry run for ping(1), ping(100), ping(3001), ping(3002)

| Call | Enqueue | Evict from front | Queue after | Answer |
|---|---|---|---|---|
| ping(1) | 1 | none (1 >= 1-3000) | [1] | 1 |
| ping(100) | 100 | none (1 >= 100-3000) | [1,100] | 2 |
| ping(3001) | 3001 | none (1 >= 3001-3000=1) | [1,100,3001] | 3 |
| ping(3002) | 3002 | 1 (1 < 3002-3000=2) | [100,3001,3002] | 3 |

> **Final answer**
> 
> The sequence of answers is [1,2,3,3], matching the expected result.

**python**

```python
from collections import deque

class RecentCounter:
    def __init__(self):
        self.queue = deque()                                                # a FIFO queue: oldest ping always at the front

    def ping(self, t):
        self.queue.append(t)                                                # enqueue the new ping
        while self.queue[0] < t - 3000:                                    # evict anything too old from the FRONT
            self.queue.popleft()
        return len(self.queue)                                              # everything remaining is within the last 3000ms


if __name__ == "__main__":
    rc = RecentCounter()
    print([rc.ping(t) for t in [1, 100, 3001, 3002]])
```

**java**

```java
import java.util.*;

public class Main {
    class RecentCounter {
        Deque<Integer> queue = new ArrayDeque<>();                                     // a FIFO queue: oldest ping always at the front

        int ping(int t) {
            queue.addLast(t);                                                             // enqueue the new ping
            while (queue.peekFirst() < t - 3000) {                                          // evict anything too old from the FRONT
                queue.pollFirst();
            }
            return queue.size();                                                            // everything remaining is within the last 3000ms
        }
    }

    public static void main(String[] args) {
        RecentCounter rc = new RecentCounter();
        for (int t : new int[]{1, 100, 3001, 3002}) System.out.println(rc.ping(t));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class RecentCounter {
public:
    deque<int> q;                                                                          // a FIFO queue: oldest ping always at the front

    int ping(int t) {
        q.push_back(t);                                                                       // enqueue the new ping
        while (q.front() < t - 3000) {                                                           // evict anything too old from the FRONT
            q.pop_front();
        }
        return q.size();                                                                          // everything remaining is within the last 3000ms
    }
};

int main() {
    RecentCounter rc;
    for (int t : {1, 100, 3001, 3002}) cout << rc.ping(t) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(1) amortized per call: each timestamp is enqueued exactly once and dequeued at most once across the entire sequence of calls.  
> **Space:** O(n), for the queue in the worst case (if the 3000ms window never evicts much).

### Why This Works

Since timestamps arrive in strictly increasing order, the queue is ALWAYS sorted from oldest (front) to newest (back). This guarantees that the FIRST entries to become stale are always exactly the ones at the front, so a simple "evict from the front while too old" loop always removes exactly the right entries, never leaving a stale one behind or removing a still-valid one.

| Case | What happens |
|---|---|
| A new ping arrives | Enqueued at the back, becoming the newest entry |
| The front of the queue is older than t - 3000 | Dequeued (evicted), repeating until the front is recent enough |
| The queue's final state after eviction | Contains exactly the pings within the last 3000ms; its size is the direct answer |

### Code walkthrough

- A deque (double-ended queue) is used specifically because it supports O(1) removal from the FRONT, unlike a plain array/list which would need O(n) shifting.
- The while loop (not a single if) correctly handles evicting MULTIPLE stale entries at once, if a large time gap has passed since the last ping.
- Returning the queue's size directly, with no separate counting loop, is what achieves the O(1) amortized answer time.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (rescan all history every call) | O(n) per call, O(n^2) total | O(n) | Keeps every timestamp forever, rescanning unnecessarily |
| Optimized (sliding-window queue) | O(1) amortized per call, O(n) total | O(n) | Actively evicts stale entries, keeping only what is currently needed |

---

## 11. Key Takeaways

A "count/track items within a sliding time (or value) window" problem, where items arrive in sorted order, is a natural fit for a queue: the oldest items are always the first to expire, and a queue's FIFO structure directly and efficiently manages this.

### Common mistakes

- Using a plain array/list instead of a proper queue/deque, incurring O(n) cost for removing from the front instead of O(1).
- Using a single if instead of a while loop for eviction, which would fail to remove MULTIPLE stale entries when a large time gap occurs.
- Miscounting the boundary condition: the window is INCLUSIVE, so a timestamp exactly equal to (t - 3000) should still count.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| The very first ping | The queue starts empty, so after enqueuing, the answer is simply 1 |
| Pings spaced far more than 3000ms apart | Each ping evicts ALL previous entries, so the answer resets to 1 each time |
| Many pings arriving within a very short time span | None get evicted, so the answer grows steadily with each call |

### Interview tips

- Explicitly stating "the guarantee that t is strictly increasing is what makes the queue ALWAYS sorted, and thus evicting from the front always correct" demonstrates understanding of exactly why a queue (not some other structure) is the right fit here.

> **If The Interviewer Says This, Think This**
> 
> "Count/track items within a SLIDING time window," with items arriving in order, points directly to a queue: oldest items are evicted from the front as they expire.

### Interview Follow-up Questions

- What if timestamps could arrive OUT of order (not strictly increasing)? A queue alone would no longer suffice, since eviction could not simply happen from the front; a different structure (like a balanced BST or sorted structure) would be needed to efficiently find and remove arbitrary stale entries.
- How would you adapt this to a DIFFERENT window size, configurable at runtime? The exact same technique applies directly; only the fixed "3000" constant would become a parameter.
- What is the worst-case space usage, and when does it occur? O(n), occurring when pings arrive frequently enough that few (or none) ever get evicted before the next one arrives.

### Pattern Connections

- The foundational "sliding window via a queue" pattern, related to Moving Average from Data Stream and Design Hit Counter elsewhere in this category, all relying on the same FIFO-eviction idea for time- or size-bounded windows.

> **Complexity Summary**
> 
> Brute force: O(n) per call, O(n^2) total; O(n) space.  
> Optimized (sliding-window queue): O(1) amortized per call; O(n) space.

---

## 12. Final Summary

- **Pattern:** Sliding-window queue (FIFO eviction)
- **Core Idea:** Enqueue each new ping; since timestamps arrive sorted, evicting stale entries from the FRONT (via a while loop) always correctly maintains exactly the recent window; the queue's size is the direct answer
- **Time:** O(1) amortized per call
- **Space:** O(n)
- **Most Important Observation:** The guarantee of strictly increasing timestamps is what makes front-eviction always correct, without ever needing to search the queue
- **Interview Difficulty:** Easy
- **One-line memory trick:** Enqueue t; while front < t-3000, dequeue; return queue size

---

# Practice in the code editor

## Problem

You have a RecentCounter class which counts the number of recent requests within a certain time frame.

Implement the RecentCounter class:
- RecentCounter() initializes the counter with zero recent requests.
- int ping(int t) adds a new request at time t, where t represents some time in milliseconds, and returns the number of requests that have happened in the past 3000 milliseconds (including the new request). Specifically, return the number of requests that have happened in the inclusive range [t - 3000, t].

It is guaranteed that every call to ping uses a strictly larger value of t than the previous call. A request made at exactly t - 3000 still counts. A request made earlier than that no longer counts, and it never counts again for any later ping because t only grows.

Input format: The first line contains an integer n, the number of calls to ping. The second line contains n space-separated integers, the values of t passed to ping in call order. A new counter is created before the first call.

Output format: Print n lines. Line i contains the value returned by the i-th call to ping.

## Examples

**Example 1**

```
Input:  pings = [1,100,3001,3002]
Output: [1,2,3,3]
```

ping(1): requests = [1], range is [-2999,1], return 1. ping(100): requests = [1,100], range is [-2900,100], return 2. ping(3001): requests = [1,100,3001], range is [1,3001], return 3. ping(3002): requests = [1,100,3001,3002], range is [2,3002], so the request at time 1 falls out and the answer is 3.
**Example 2**

```
Input:  pings = [1,2,3,4]
Output: [1,2,3,4]
```

All four requests are within 3000 milliseconds of each other, so every ping counts all requests made so far: 1, 2, 3 and 4.

## Constraints

- `1 <= t <= 10^9`
- `Each test case will call ping with strictly increasing values of t`
- `At most 10^4 calls will be made to ping`

## Hints

<details><summary>Hint 1</summary>

Use a queue (FIFO) of timestamps, since pings arrive in increasing order.

</details>

<details><summary>Hint 2</summary>

On each ping(t), enqueue t, then evict from the FRONT while it is less than t-3000.

</details>

<details><summary>Hint 3</summary>

The queue's size after eviction is the direct answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> pings(n);
    for (int i = 0; i < n; i++) cin >> pings[i];

    // Write your solution here.
    // For each ping(t) call (in order), return the number of pings
    // within the inclusive range [t-3000, t]. Use a queue of
    // timestamps: enqueue the new ping, then evict stale entries from
    // the front while they are < t-3000. Print one count per line.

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
        int[] pings = new int[n];
        for (int i = 0; i < n; i++) pings[i] = sc.nextInt();

        // Write your solution here.
        // For each ping(t) call (in order), return the number of pings
        // within the inclusive range [t-3000, t]. Use a queue of
        // timestamps: enqueue the new ping, then evict stale entries from
        // the front while they are < t-3000. Print one count per line.
    }
}

```

**python**

```python
def main():
    n = int(input())
    pings = list(map(int, input().split()))

    # Write your solution here.
    # For each ping(t) call (in order), return the number of pings
    # within the inclusive range [t-3000, t]. Use a queue of
    # timestamps: enqueue the new ping, then evict stale entries from
    # the front while they are < t-3000. Print one count per line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const pings = data[1].split(' ').map(Number);

// Write your solution here.
// For each ping(t) call (in order), return the number of pings
// within the inclusive range [t-3000, t]. Use a queue of
// timestamps: enqueue the new ping, then evict stale entries from
// the front while they are < t-3000. Print one count per line.

```

## Sample test cases

**Test 1**

Input:

```
4
1 100 3001 3002
```

Expected output:

```
1
2
3
3
```
**Test 2**

Input:

```
4
1 2 3 4
```

Expected output:

```
1
2
3
4
```

