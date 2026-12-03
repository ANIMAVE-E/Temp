# My Calendar III

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: intervals, sweep-line, design · Category: Intervals

> Brute force to optimized: re-collecting and re-sorting every mark on every call versus a persistent sorted map, inserting only the two new marks per booking.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/my-calendar-iii  
Code editor: https://algorithmxlr8.io/solve-dsa/my-calendar-iii

## 1. Problem Statement

**Problem Summary:** Design a class representing a calendar that supports a book(start, end) operation, adding a new event covering [start, end). Return the maximum number of events that are ever concurrently overlapping at any single point in time, after this booking is added (a "k-booking" being k events all overlapping at once).

![](../images/my-calendar-iii/1785401881389-936298770.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of book(start, end) calls |
| Output | The maximum concurrent overlap count, returned after every call |
| Goal | Track the running maximum overlap efficiently as bookings accumulate |
| Constraints | 0 <= start < end <= 10^9; up to 400 calls to book |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every booking is a RANGE [start, end) | A sweep line: +1 at every start, -1 at every end, running total gives overlap count |
| The maximum overlap must be reported after EVERY new booking | A structure that supports fast incremental insertion, not a full re-sort each time |

---

## 3. Understand the Problem

Every call to book(start, end) adds a new event. After each addition, report the largest number of events that overlap at any single instant, considering every booking made so far.

> **Analogy: Tracking the Busiest Moment in a Room Booking System**
> 
> Picture a meeting room booking system where overlapping bookings are allowed (unlike a normal calendar), and after every new booking, the system needs to report the busiest moment ever, how many meetings were happening at once, at their peak overlap.

![](../images/my-calendar-iii/1785401883308-99117410.png)

*A sweep line: +1 at every start, -1 at every end, running total gives the overlap*

---

## 4. Understand with Examples

### Example: bookings = [[10,20],[50,60],[10,40],[5,15],[5,10],[25,55]]

After each booking in order, the maximum overlap reported is [1, 1, 2, 3, 3, 3]. The third booking, [10,40], overlaps both [10,20] and [50,60] is unrelated, but [10,40] and [10,20] together give an overlap of 2; by the fourth booking, [5,15] overlapping both [5,10] (added later) and [10,40], the overlap reaches 3.

---

## 5. How Should We Think?

Before re-checking every pair of bookings after each addition, notice that overlap counting is a classic sweep-line problem: only the START and END points of each event actually change the "currently active" count.

> 💡 **Building the Intuition**
> 
> Observation 1: Marking +1 at every event's start and -1 at every event's end, then sweeping left to right while keeping a running total, gives the number of currently active events at any point.  
>   
> Observation 2: The maximum value that running total ever reaches, across the whole sweep, is exactly the maximum concurrent overlap.  
>   
> Observation 3: After each new booking, the ANSWER may need to be recomputed, but the events from all previous bookings do not need to change position, only the two new marks need to be added to the existing sorted structure.  
>   
> Observation 4: Using a structure that stays sorted as new marks are inserted, rather than re-sorting everything each time, avoids repeating the sorting work for every previous booking on every single new call.

This leads to maintaining a sorted map of time to delta, inserting just two new marks per booking, then sweeping the whole (already sorted) map to find the current maximum overlap.

---

## 6. Brute Force Solution

Keep a list of every booking made so far. On each new booking, add it to the list, then collect start/end marks from EVERY booking (old and new), sort them from scratch, and sweep to find the maximum overlap.

### Step by step algorithm

- Append the new booking to a list of all bookings made so far.
- Collect a +1 mark at every booking's start and a -1 mark at every booking's end, across the ENTIRE list.
- Sort all of these marks by time.
- Sweep through them, maintaining a running total, and track the maximum value reached.

![](../images/my-calendar-iii/1785401884823-376078557.png)

*Brute force flow: re-collect and re-sort every mark, old and new, on every single call*

**python**

```python
class MyCalendarThree:
    def __init__(self):
        self.bookings = []

    def book(self, start, end):
        self.bookings.append((start, end))
        events = []
        for s, e in self.bookings:                # re-collect marks from EVERY booking
            events.append((s, 1))
            events.append((e, -1))
        events.sort()                                # re-sort from scratch every call

        cur = best = 0
        for _, delta in events:
            cur += delta
            best = max(best, cur)
        return best
```

**java**

```java
import java.util.*;

public class MyCalendarThree {
    List<int[]> bookings = new ArrayList<>();

    int book(int start, int end) {
        bookings.add(new int[]{start, end});
        List<int[]> events = new ArrayList<>();
        for (int[] b : bookings) {                     // re-collect marks from EVERY booking
            events.add(new int[]{b[0], 1});
            events.add(new int[]{b[1], -1});
        }
        events.sort((a, c) -> a[0] != c[0] ? a[0] - c[0] : a[1] - c[1]);  // re-sort every call

        int cur = 0, best = 0;
        for (int[] e : events) {
            cur += e[1];
            best = Math.max(best, cur);
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyCalendarThree {
public:
    vector<pair<int,int>> bookings;

    int book(int start, int end) {
        bookings.push_back({start, end});
        vector<pair<int,int>> events;
        for (auto& b : bookings) {                       // re-collect marks from EVERY booking
            events.push_back({b.first, 1});
            events.push_back({b.second, -1});
        }
        sort(events.begin(), events.end());                // re-sort every call

        int cur = 0, best = 0;
        for (auto& e : events) {
            cur += e.second;
            best = max(best, cur);
        }
        return best;
    }
};
```

### Why the code is written this way

- Every booking ever made is stored, and its two marks are re-derived and re-sorted alongside every other booking's marks, on every single call.
- This guarantees correctness, since the sweep always reflects the true, complete set of bookings, but repeats the same sorting work again and again.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared log n) across n calls, since each call re-sorts O(n) marks.  
> **Space:** O(n) for the stored bookings.

**Limitation:** the marks from all previous bookings are already correctly ordered relative to each other from the last call, only the two new marks actually need to find their place; re-sorting everything from scratch repeats work that a persistently sorted structure would avoid.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why re-sorting every call is wasteful: the relative order of all previously inserted marks never changes, only the two new marks from the current booking need to be placed correctly.  
>   
> What structure keeps marks sorted incrementally: an ordered map (or a sorted structure supporting O(log n) insertion), where each key is a time point and its value is the net delta (start marks add, end marks subtract) at that point.  
>   
> How to answer each call: insert (or increment) the delta at the new start and end times, then sweep the whole ordered structure once, tracking the running total and its maximum.  
>   
> The core idea: maintain one persistent sorted map of time to delta across all calls, inserting only 2 new entries per booking, and sweep the whole structure once per call to find the current maximum overlap.

Maintain a sorted map from time to net delta. On each book(start, end) call, add 1 to the entry at start and subtract 1 from the entry at end (creating new entries if needed, which a sorted map places correctly automatically). Then sweep the entire map in sorted order, maintaining a running total, and return its maximum value.

---

## 9. Optimized Solution

![](../images/my-calendar-iii/1785401886309-57625707.png)

*Optimized flow: insert just 2 new marks into a persistent sorted structure, then sweep once*

**python**

```python
from sortedcontainers import SortedDict

class MyCalendarThree:
    def __init__(self):
        self.deltas = SortedDict()          # persists across calls; only 2 new keys per booking

    def book(self, start, end):
        self.deltas[start] = self.deltas.get(start, 0) + 1
        self.deltas[end] = self.deltas.get(end, 0) - 1

        cur = best = 0
        for delta in self.deltas.values():    # sweep the whole (already sorted) structure once
            cur += delta
            best = max(best, cur)
        return best
```

**java**

```java
import java.util.*;

public class MyCalendarThree {
    TreeMap<Integer, Integer> deltas = new TreeMap<>();  // persists across calls

    int book(int start, int end) {
        deltas.merge(start, 1, Integer::sum);
        deltas.merge(end, -1, Integer::sum);

        int cur = 0, best = 0;
        for (int delta : deltas.values()) {    // sweep the whole (already sorted) structure once
            cur += delta;
            best = Math.max(best, cur);
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyCalendarThree {
public:
    map<int,int> deltas;   // persists across calls, kept sorted automatically

    int book(int start, int end) {
        deltas[start]++;
        deltas[end]--;

        int cur = 0, best = 0;
        for (auto& [time, delta] : deltas) {    // sweep the whole (already sorted) structure once
            cur += delta;
            best = max(best, cur);
        }
        return best;
    }
};
```

### Why This Works

Because the sorted map persists across calls, every previously inserted mark is already exactly where it needs to be; each new booking only ever inserts 2 new entries, each an O(log n) operation, instead of re-deriving and re-sorting every mark from every previous booking. Sweeping the map afterward still visits every mark once, but none of that work is spent re-sorting.

> **Time and Space Complexity**
> 
> **Time:** O(log n) per insertion, plus O(n) to sweep the map, so O(n) per call, O(n squared) across n calls total, a real improvement since the O(log n) sorting cost per mark is no longer repeated for every older mark on every call.  
> **Space:** O(n) for the sorted map.

---

## 10. Complexity Comparison

| Solution | Time per call | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (re-collect and re-sort every mark, every call) | O(n log n) | O(n) | Correct, but repeats sorting work for every older booking on every call. |
| Optimized (persistent sorted map, insert only new marks) | O(n) (O(log n) insert plus O(n) sweep) | O(n) | The expected answer, avoids redundant re-sorting. |

---

## 11. Key Takeaways

My Calendar III is a sweep-line overlap-counting problem where the key optimization is persistence: keeping the marks from every previous call already sorted, and only ever inserting the two new marks for the current call, instead of rebuilding the whole sorted structure from scratch each time.

### Common Mistakes

- Rebuilding the list of events from scratch on every call instead of maintaining a persistent sorted structure across calls.
- Forgetting that start and end marks at the SAME time point must combine correctly (summed, not overwritten) when multiple bookings share a boundary.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The very first booking | Always returns 1, no overlap possible yet. |
| Many bookings sharing the exact same start or end time | Their deltas at that time point combine additively. |

### Interview Tips

Explaining the sweep-line "plus 1 at start, minus 1 at end" idea first, then noting that persistence (not re-sorting every call) is the actual optimization opportunity, shows the full reasoning clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid re-sorting every call"**, think: keep one persistent sorted map across calls, inserting only the 2 new marks each time.

### Interview Follow-up Questions

- How would you support removing a previously made booking?
- How does this compare to My Calendar I and II, which only need to check for ANY overlap or a TRIPLE overlap, respectively?

### Pattern Connections

- The sweep-line technique, "+1 at start, -1 at end," used broadly across interval-overlap counting problems.
- My Calendar I and My Calendar II, simpler variants of the same underlying overlap-tracking idea.

> **Complexity Summary**
> 
> The brute force runs in O(n log n) time per call (re-sorting every time). The optimized persistent sorted map runs in O(n) time per call (O(log n) insertion plus an O(n) sweep), avoiding redundant re-sorting.

---

## 12. Final Summary

- **Pattern:** sweep-line overlap counting with a persistent sorted structure across calls.
- **Core Idea:** maintain one sorted map of time to delta across all bookings, inserting only the 2 new marks per call, then sweep it once to find the current maximum overlap.
- **Time:** O(n log n) per call for the brute force, O(n) per call for the optimized approach.
- **Space:** O(n) for both.
- **Most Important Observation:** previously inserted marks never need to be re-sorted; only the two new marks per booking need to find their place.
- **Interview Difficulty:** the sweep-line idea is standard; recognizing the persistence optimization is the detail that separates a working solution from an efficient one.
- **One line memory trick:** plus 1 at start, minus 1 at end, kept in a persistent sorted map, swept once per call.

---

# Practice in the code editor

## Problem

A k-booking happens when k events have some non-empty intersection (i.e., there is some time that is common to all k events.)

You are given some events [startTime, endTime), after each given event, return an integer k representing the maximum k-booking between all the previous events.

Implement the MyCalendarThree class:
- MyCalendarThree() Initializes the object.
- int book(int startTime, int endTime) Returns an integer k representing the largest integer such that there exists a k-booking in the calendar.

Every event is added to the calendar; no booking is ever rejected. Events are half-open intervals [startTime, endTime), so an event ending at time t and an event starting at time t do not overlap. The value returned by book is the largest number of booked events (including the new one) that all contain some common moment. Since events are never removed, this value can never decrease from one call to the next.

Input format: The first line contains an integer q, the number of calls to book. Each of the next q lines contains two integers startTime and endTime for one call, in the order the calls are made on a single calendar.

Output format: Print q lines. The ith line is the integer k returned by the ith call to book.

## Examples

**Example 1**

```
Input:  book(10, 20), book(50, 60), book(10, 40), book(5, 15), book(5, 10), book(25, 55)
Output: [1, 1, 2, 3, 3, 3]
```

book(10, 20) returns 1: the first event is alone. book(50, 60) returns 1: it is disjoint from the first event. book(10, 40) returns 2: it intersects [10, 20). book(5, 15) returns 3: the moment 10 is covered by [10, 20), [10, 40) and [5, 15). book(5, 10) returns 3: it overlaps only [5, 15), so the maximum stays 3. book(25, 55) returns 3: it creates new double bookings but no point covered by four events.

## Constraints

- `0 <= startTime < endTime <= 10^9`
- `At most 400 calls will be made to book`

## Hints

<details><summary>Hint 1</summary>

Use a sweep line: +1 at every event's start, -1 at every event's end.

</details>

<details><summary>Hint 2</summary>

Keep a persistent sorted map of time to delta across all calls, not a fresh list rebuilt each time.

</details>

<details><summary>Hint 3</summary>

On each call, insert only the 2 new marks, then sweep the whole map for the current maximum running total.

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
    // Maintain a persistent sorted map of time -> delta across all q
    // "start end" bookings. For each one, insert the 2 new marks, sweep
    // the map, and print the maximum running total.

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
        // Maintain a persistent sorted map of time -> delta across all q
        // "start end" bookings. For each one, insert the 2 new marks, sweep
        // the map, and print the maximum running total.
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # Maintain a persistent sorted map of time -> delta across all q
    # "start end" bookings. For each one, insert the 2 new marks, sweep
    # the map, and print the maximum running total.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// Maintain a persistent sorted map of time -> delta across all q
// "start end" bookings. For each one, insert the 2 new marks, sweep
// the map, and print the maximum running total.

```

## Sample test cases

**Test 1**

Input:

```
6
10 20
50 60
10 40
5 15
5 10
25 55
```

Expected output:

```
1
1
2
3
3
3
```

