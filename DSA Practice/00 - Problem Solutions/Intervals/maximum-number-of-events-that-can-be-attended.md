# Maximum Number of Events That Can Be Attended

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: arrays, greedy, heap, sorting · Category: Intervals

> Brute force to optimized: scanning all events every day for the one ending soonest versus sorting by start and keeping open events in a min heap of end days.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-number-of-events-that-can-be-attended  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-number-of-events-that-can-be-attended

## 1. Problem Statement

**Problem Summary:** Each event can be attended on any single day inside its range, and only one event can be attended per day. Find the maximum number of events you can attend.

| Aspect | Detail |
|---|---|
| Input | events[i] = [startDay, endDay] |
| Output | The maximum number of events attended, one per day |
| Key Insight | Each day, attend the open event that ends earliest |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Intervals and one choice per time unit | Sweep over time with a greedy rule |
| "Which open item expires first" | Min heap keyed by end day |
| Up to 10^5 events and days | Need about O((n + D) log n) |

---

## 3. Understand the Problem

Think of each event as needing one day from its range, and each day can be given to at most one event. We want to give days to as many events as possible. Going forward in time, on each day we look at the events that are open (started and not yet ended) and not attended yet. If we attend one of them today, the safest choice is the one that ends first, because the others will still be open tomorrow or later, while it may not be.

> **Analogy: Milk in the Fridge**
> 
> You drink one carton of milk per day, and each carton has a date from which it is good and an expiry date. Each morning you take the open carton that expires soonest. Drinking a carton with a later date first would only risk throwing away the one about to expire, and it never helps.

---

## 4. Understand with Examples

### Example: events = [[1,2],[2,3],[3,4]]

Day 1: only [1,2] is open, attend it. Day 2: [2,3] is open, attend it. Day 3: [3,4], attend it. All 3 events.

### Example: events = [[1,2],[2,3],[3,4],[1,2]]

Day 1: both [1,2] events are open; attend one. Day 2: the other [1,2] ends today and [2,3] tomorrow, so attend [1,2]. Day 3: [2,3] ends today, attend it. Day 4: [3,4]. All 4 events.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The order in which we decide only matters day by day; each day gets at most one event.  
>   
> Observation 2: Among open events, attending the one with the earliest end day is never worse (an exchange argument swaps it with any other choice).  
>   
> Observation 3: Events whose end day has passed can never be attended again and can be thrown away.

So we sweep the days in order and need, at every day, the smallest end day among open, unattended events. A min heap of end days, filled as events start, provides exactly that.

---

## 6. Brute Force Solution

Apply the same greedy rule directly. For each day from 1 to the last end day, scan every event, and among those that are open today and not yet attended pick the one with the smallest end day. Attend it and mark it used.

**python**

```python
def max_events(events):
    last_day = max(end for _, end in events)
    used = [False] * len(events)
    attended = 0
    for day in range(1, last_day + 1):
        best = -1
        for i, (start, end) in enumerate(events):
            if not used[i] and start <= day <= end and (best == -1 or end < events[best][1]):
                best = i
        if best != -1:
            used[best] = True
            attended += 1
    return attended
```

**java**

```java
class Solution {
    public int maxEvents(int[][] events) {
        int n = events.length, lastDay = 0, attended = 0;
        for (int[] e : events) lastDay = Math.max(lastDay, e[1]);
        boolean[] used = new boolean[n];
        for (int day = 1; day <= lastDay; day++) {
            int best = -1;
            for (int i = 0; i < n; i++) {
                if (!used[i] && events[i][0] <= day && day <= events[i][1] && (best == -1 || events[i][1] < events[best][1])) best = i;
            }
            if (best != -1) {
                used[best] = true;
                attended++;
            }
        }
        return attended;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int maxEvents(vector<vector<int>>& events) {
        int n = events.size(), lastDay = 0, attended = 0;
        for (auto& e : events) lastDay = max(lastDay, e[1]);
        vector<bool> used(n, false);
        for (int day = 1; day <= lastDay; day++) {
            int best = -1;
            for (int i = 0; i < n; i++) {
                if (!used[i] && events[i][0] <= day && day <= events[i][1] && (best == -1 || events[i][1] < events[best][1])) best = i;
            }
            if (best != -1) {
                used[best] = true;
                attended++;
            }
        }
        return attended;
    }
};
```

### Why the code is written this way

- Each day attends at most one event, and only an event that is open that day.
- Picking the smallest end day is the greedy rule that the exchange argument proves optimal.
- The used array prevents attending the same event twice.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(D * n), where D is the last end day.  
> **Space:** O(n) for the used flags.

**Limitation:** with 10^5 days and 10^5 events that is 10^10 checks.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rescans all events every day just to find the open event with the smallest end. Two things change slowly from day to day: events start opening, and events expire. Sort the events by start day and keep a pointer, so each event is added exactly once, on its start day. Store the end days of open events in a min heap. Each day, push the end days of events starting today, pop end days smaller than today because those events are over, and if the heap is not empty pop its top to attend that event. Every event is pushed and popped at most once.

Sort by start, sweep the days, keep open events' end days in a min heap and attend the smallest one each day.

---

## 9. Optimized Solution

### Dry run for events = [[1,2],[2,3],[3,4],[1,2]], sorted by start: [1,2],[1,2],[2,3],[3,4]

| Day | Pushed end days | Expired removed | Heap before attending | Attended (end day) | Count |
|---|---|---|---|---|---|
| 1 | 2, 2 | none | [2, 2] | 2 | 1 |
| 2 | 3 | none | [2, 3] | 2 | 2 |
| 3 | 4 | none | [3, 4] | 3 | 3 |
| 4 | none | none | [4] | 4 | 4 |

**python**

```python
import heapq


def max_events(events):
    events.sort()
    last_day = max(end for _, end in events)
    heap = []
    i = 0
    attended = 0
    for day in range(1, last_day + 1):
        while i < len(events) and events[i][0] <= day:
            heapq.heappush(heap, events[i][1])
            i += 1
        while heap and heap[0] < day:
            heapq.heappop(heap)
        if heap:
            heapq.heappop(heap)
            attended += 1
    return attended
```

**java**

```java
import java.util.*;

class Solution {
    public int maxEvents(int[][] events) {
        Arrays.sort(events, (a, b) -> Integer.compare(a[0], b[0]));
        int lastDay = 0;
        for (int[] e : events) lastDay = Math.max(lastDay, e[1]);
        PriorityQueue<Integer> heap = new PriorityQueue<>();
        int i = 0, n = events.length, attended = 0;
        for (int day = 1; day <= lastDay; day++) {
            while (i < n && events[i][0] <= day) heap.offer(events[i++][1]);
            while (!heap.isEmpty() && heap.peek() < day) heap.poll();
            if (!heap.isEmpty()) {
                heap.poll();
                attended++;
            }
        }
        return attended;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int maxEvents(vector<vector<int>>& events) {
        sort(events.begin(), events.end());
        int lastDay = 0;
        for (auto& e : events) lastDay = max(lastDay, e[1]);
        priority_queue<int, vector<int>, greater<int>> heap;
        int i = 0, n = events.size(), attended = 0;
        for (int day = 1; day <= lastDay; day++) {
            while (i < n && events[i][0] <= day) heap.push(events[i++][1]);
            while (!heap.empty() && heap.top() < day) heap.pop();
            if (!heap.empty()) {
                heap.pop();
                attended++;
            }
        }
        return attended;
    }
};
```

### Why This Works

After the pushes and removals, the heap holds the end days of exactly the events that have started, have not ended and have not been attended. Attending the smallest end day is safe by an exchange argument: if an optimal plan attends some other event today, swapping in the event that ends first keeps the plan valid, because the other event is still open on the day the first one would have used, or it simply frees a day. So the greedy never loses an event compared with an optimal plan.

> **Time and Space Complexity**
> 
> **Time:** O(n log n + D), where D is the last end day (at most 10^5).  
> **Space:** O(n) for the heap.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Scan all events every day | O(D * n) | O(n) | Correct greedy, too slow. |
| Sort by start plus min heap of end days | O(n log n + D) | O(n) | Recommended. |
| Sort by end and take the earliest free day with a union find | O(n log n) | O(D) | Also optimal; good follow up. |

---

## 11. Key Takeaways

When each item needs one time slot inside its window, sweep time forward and serve the waiting item with the earliest deadline. A min heap of deadlines makes each step O(log n).

### Common Mistakes

- Sorting by end day and greedily attending each event on its start day, which wastes days.
- Forgetting to remove expired events before attending, so an event is counted on a day after it ended.
- Looping over days but only pushing events whose start equals the day when start days were skipped by a jump.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Many identical one day events | Only one of them can be attended. |
| One very long event and short ones inside it | The short ones go first; the long one fits on a free day. |
| Days far apart | The loop still runs through empty days, which is cheap since D <= 10^5. |

### Interview Tips

State the exchange argument in one sentence: attending the event that ends first never blocks anything the alternative would allow. Then the heap is just a data structure detail.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"days go up to 10^9"**, think: do not loop over every day; when the heap is empty, jump the day to the next event's start, so the work is O(n log n).

### Interview Follow-up Questions

- How would you handle days up to 10^9?
- What if each event had a value and you wanted the maximum total value (Maximum Number of Events That Can Be Attended II)?
- Can you solve it by sorting by end day and assigning the earliest free day with a union find?

### Pattern Connections

- Maximum Number of Events That Can Be Attended II (weighted version with DP).
- Course Schedule III (deadlines with a max heap).
- Meeting Rooms II (sweep over intervals with a heap).

> **Complexity Summary**
> 
> Scanning every event each day is O(D * n); sorting plus a min heap of end days is O(n log n + D) time and O(n) space.

---

## 12. Final Summary

- **Pattern:** sweep line with earliest deadline first.
- **Open events:** push their end days into a min heap on the start day.
- **Each day:** drop ended events, attend the smallest end day.
- **Time:** O(n log n + D); **Space:** O(n).

---

# Practice in the code editor

## Problem

You are given an array of events where events[i] = [startDayi, endDayi]. Every event i starts at startDayi and ends at endDayi.

You can attend an event i at any day d where startDayi <= d <= endDayi. You can only attend one event at any time d.

Return the maximum number of events you can attend.

Attending an event takes only one day, and on any single day you can attend at most one event.

Input format: the first line is n. Each of the next n lines has two integers startDayi and endDayi.

Output format: a single integer, the maximum number of events you can attend.

## Examples

**Example 1**

```
Input:  events = [[1,2],[2,3],[3,4]]
Output: 3
```

You can attend all the three events. One way to attend them all is: attend the first event on day 1, attend the second event on day 2, attend the third event on day 3.
**Example 2**

```
Input:  events = [[1,2],[2,3],[3,4],[1,2]]
Output: 4
```

Attend one [1,2] event on day 1, the other [1,2] event on day 2, [2,3] on day 3 and [3,4] on day 4.

## Constraints

- `1 <= events.length <= 10^5`
- `events[i].length == 2`
- `1 <= startDayi <= endDayi <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Go day by day. On each day, which of the events that are open is the best one to attend?

</details>

<details><summary>Hint 2</summary>

Attend the open event that ends soonest; the others have more days left to be attended later.

</details>

<details><summary>Hint 3</summary>

Sort events by start day, push the end day of each event into a min heap when it opens, drop ended events, and pop one per day.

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
3
1 2
2 3
3 4
```

Expected output:

```
3
```
**Test 2**

Input:

```
4
1 2
2 3
3 4
1 2
```

Expected output:

```
4
```

