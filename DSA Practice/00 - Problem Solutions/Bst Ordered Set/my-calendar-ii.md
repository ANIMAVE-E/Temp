# My Calendar II

Difficulty: **Advanced** · Level 2 · 9 min read · Tags: design, intervals, array · Category: Bst Ordered Set

> Brute force to optimized: per-time-unit counting versus tracking double-booked regions explicitly as intervals.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/my-calendar-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/my-calendar-ii

## 1. Problem Statement

**Problem Summary:** Implement a calendar that can add events, but prevents a TRIPLE booking (three events overlapping at any point in time). Implement book(start, end): return true and add the event if it does not cause a triple booking, otherwise return false and do not add it.

![](../images/my-calendar-ii/1785428012918-349767640.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of book(start, end) calls |
| Output | true if the event was added, false if it would cause a triple booking |
| Goal | Track double-booked regions explicitly to detect and prevent triple bookings efficiently |
| Constraints | Up to 1000 calls |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Prevent triple booking (double booking is OK)" | Explicitly track all currently double-booked regions; reject a new event only if it overlaps one of THOSE |
| Interval overlap detection | Two events overlap if one starts before the other ends, in both directions |

---

## 3. Understand the Problem

Double bookings (two overlapping events) are explicitly allowed; only a THIRD overlapping event at the same point in time is forbidden. This means tracking not just individual bookings, but also every region that is ALREADY double-booked, lets a new event be checked directly against those regions: if it overlaps any of them, adding it would create a triple booking.

> **Analogy: A Meeting Room That Allows Sharing But Not Overcrowding**
> 
> Picture a meeting room policy that allows two groups to share the room at once (double booking), but never a third group at the same time. Keeping a separate list of "currently double-booked time slots" lets you instantly check whether a new booking would push any of those slots into an overcrowded triple booking.

![](../images/my-calendar-ii/1785428014728-938470065.png)

*Track both all bookings and all currently double-booked regions; reject only if the new booking overlaps a double region*

---

## 4. Understand with Examples

### Example: book(10,20), book(50,60), book(10,40), book(5,15), book(5,10), book(25,55)

Results: true, true, true, false, true, true. book(5,15) is rejected since [10,15] would become a THIRD overlap with existing [10,20] and [10,40].

---

## 5. How Should We Think?

Before tracking every individual booked second, notice that maintaining a SEPARATE list of currently double-booked regions lets a new booking be checked in one pass: reject it if it overlaps ANY double region (would create a triple), otherwise accept it and record any NEW double-booked regions it creates with existing single bookings.

> 💡 **Building the Intuition**
> 
> Observation 1: A triple booking occurs exactly when a new event overlaps a region that is ALREADY double-booked.  
>   
> Observation 2: Maintaining a list of all currently double-booked regions (as intervals) lets a new event be checked against just this list first; if it overlaps any of them, reject it immediately.  
>   
> Observation 3: If accepted, the new event might create NEW double-booked regions by overlapping with any EXISTING single booking; these overlaps should be computed and added to the double-booked list.  
>   
> Observation 4: Finally, the new event itself is added to the list of all bookings, to be considered for future overlap checks.

This leads to maintaining two lists: all bookings, and all double-booked regions. A new event is rejected if it overlaps any double region; otherwise, its overlaps with existing bookings are recorded as new double regions, and it is added to the bookings list.

---

## 6. Brute Force Solution

Track every individual booked time unit in a map, counting how many events cover each unit, rejecting a new booking if it would push any unit's count to 3.

**python**

```python
def book_brute(calendar_counts, start, end):
    for t in range(start, end):                       # check every individual time unit
        if calendar_counts.get(t, 0) + 1 > 2:
            return False
    for t in range(start, end):
        calendar_counts[t] = calendar_counts.get(t, 0) + 1
    return True
```

**java**

```java
// Conceptually: maintain a count per individual time unit, checking if
// adding the new event would push any unit's count above 2. Correct, but
// costs time proportional to the EVENT DURATION, not just the number of
// events, which can be very slow for long events.
```

### Why the code is written this way

- Tracking individual time units directly and correctly detects triple bookings.
- This costs time proportional to event DURATION (which can be huge), not just the number of events, making it impractical for long events.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(duration) per booking.  
> **Space:** O(total time range) for the counts map.

**Limitation:** tracking double-booked REGIONS as intervals (rather than individual time units) makes each check cost O(number of existing bookings), independent of event duration.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Maintain two interval lists: all bookings, and all double-booked regions. For a new booking, first check it against the double-booked list; if it overlaps any of them, reject it (a third overlap would occur). Otherwise, compute its overlap with every EXISTING booking, adding each such overlap as a new double-booked region, then add the new booking itself to the bookings list.

Check against the double-booked list first (reject on overlap); otherwise compute and record new double-booked regions from overlaps with existing bookings; add the new event to the bookings list.

---

## 9. Optimized Solution

### Dry run for book(10,20), book(50,60), book(10,40)

| Call | Check vs double regions | New double regions created | Result |
|---|---|---|---|
| book(10,20) | none exist | none | true |
| book(50,60) | no overlap | none | true |
| book(10,40) | no overlap with (none) | overlaps [10,20] -> new double region [10,20] | true |

**python**

```python
class MyCalendarTwo:
    def __init__(self):
        self.bookings = []
        self.overlaps = []

    def book(self, start, end):
        for s, e in self.overlaps:
            if start < e and s < end:
                return False                             # would create a triple booking
        for s, e in self.bookings:
            if start < e and s < end:
                self.overlaps.append((max(start, s), min(end, e)))   # new double-booked region
        self.bookings.append((start, end))
        return True
```

**java**

```java
import java.util.*;

class MyCalendarTwo {
    List<int[]> bookings = new ArrayList<>();
    List<int[]> overlaps = new ArrayList<>();

    boolean book(int start, int end) {
        for (int[] o : overlaps) {
            if (start < o[1] && o[0] < end) return false;               // would create a triple booking
        }
        for (int[] b : bookings) {
            if (start < b[1] && b[0] < end) {
                overlaps.add(new int[]{Math.max(start, b[0]), Math.min(end, b[1])});  // new double region
            }
        }
        bookings.add(new int[]{start, end});
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyCalendarTwo {
public:
    vector<pair<int,int>> bookings, overlaps;

    bool book(int start, int end) {
        for (auto& [s, e] : overlaps) {
            if (start < e && s < end) return false;                       // would create a triple booking
        }
        for (auto& [s, e] : bookings) {
            if (start < e && s < end) {
                overlaps.push_back({max(start, s), min(end, e)});           // new double region
            }
        }
        bookings.push_back({start, end});
        return true;
    }
};
```

### Why This Works

Since only regions ALREADY double-booked can turn into a triple booking, checking a new event against just that list correctly identifies whether it should be rejected. If accepted, computing its overlap with every existing single booking correctly identifies every NEW region that becomes double-booked as a result, keeping the overlaps list accurate for future checks.

> **Time and Space Complexity**
> 
> **Time:** O(n) per booking, n being the number of existing bookings.  
> **Space:** O(n squared) worst case for the overlaps list.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Per-time-unit counting | O(duration) per call | O(total time range) | Correct, but impractical for long event durations. |
| Two interval lists (bookings, double regions) | O(n) per call | O(n squared) worst case | The expected, efficient solution. |

---

## 11. Key Takeaways

My Calendar II demonstrates explicitly tracking a DERIVED structure (double-booked regions), not just the raw bookings, to make the actual constraint check (avoiding triple booking) direct and efficient.

### Common Mistakes

- Forgetting to check against the double-booked regions FIRST, before computing new overlaps, which could incorrectly accept a triple-booking event.
- Using non-strict inequalities inconsistently, mishandling events that touch but do not truly overlap.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Events that touch exactly (one ends when another starts) | Not considered overlapping. |
| The very first booking | Always succeeds, since no overlaps or double regions exist yet. |

### Interview Tips

Explicitly explaining "we track double-booked regions SEPARATELY, so a triple-booking check is just an overlap check against that list" clarifies the key design insight.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"allow double booking but not triple"**, think: explicitly track double-booked regions, reject only if the new event overlaps one.

### Interview Follow-up Questions

- How would you extend this to My Calendar III, allowing any number of overlaps but tracking the MAXIMUM concurrent bookings?

### Pattern Connections

- My Calendar I (the simpler no-overlap-at-all version) and My Calendar III (tracking max overlap count), forming a natural progression of this technique.

> **Complexity Summary**
> 
> Per-time-unit counting costs O(duration) per call; the two-interval-list approach costs O(n) per call, both against the number of existing bookings, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** explicitly track a derived structure (double-booked regions) to make the actual constraint check direct.
- **Core Idea:** reject a new booking if it overlaps any double-booked region; otherwise, record new double regions from overlaps with existing single bookings.
- **Time:** O(duration) per call for the brute force, O(n) per call for the optimized approach.
- **Space:** O(total time range) versus O(n squared) worst case.
- **Most Important Observation:** only regions ALREADY double-booked can become triple-booked, so tracking them explicitly directly answers the actual question.
- **Interview Difficulty:** a well-known interval design problem, testing careful state tracking.
- **One line memory trick:** track double-booked regions separately; reject only if the new event overlaps one.

---

# Practice in the code editor

## Problem

You are implementing a program to use as your calendar. We can add a new event if adding the event will not cause a triple booking.

A triple booking happens when three events have some non-empty intersection (i.e., some moment is common to all the three events.).

The event can be represented as a pair of integers startTime and endTime that represents a booking on the half-open interval [startTime, endTime), the range of real numbers x such that startTime <= x < endTime.

Implement the MyCalendarTwo class:
- MyCalendarTwo() Initializes the calendar object.
- boolean book(int startTime, int endTime) Returns true if the event can be added to the calendar successfully without causing a triple booking. Otherwise, return false and do not add the event to the calendar.

Double bookings, where two events share some time, are allowed. A booking is rejected only if some moment of the new event is already covered by two stored events. Because the intervals are half-open, an event ending at time t and an event starting at time t share no moment. A rejected booking is not stored and has no effect on later calls.

Input format: The first line contains an integer q, the number of calls to book. Each of the next q lines contains two integers startTime and endTime for one call, in the order the calls are made on a single calendar.

Output format: Print q lines. The ith line is true or false (in lowercase), the value returned by the ith call to book.

## Examples

**Example 1**

```
Input:  book(10, 20), book(50, 60), book(10, 40), book(5, 15), book(5, 10), book(25, 55)
Output: [true, true, true, false, true, true]
```

The first two events can be booked. The third event can be double booked. The fourth event (5, 15) cannot be booked, because it would result in a triple booking during [10, 15). The fifth event (5, 10) can be booked, as it does not use time 10 which is already double booked. The sixth event (25, 55) can be booked, as the time in [25, 40) will be double booked with the third event, the time [40, 50) will be single booked, and the time [50, 55) will be double booked with the second event.

## Constraints

- `0 <= start < end <= 10^9`
- `At most 1000 calls will be made to book`

## Hints

<details><summary>Hint 1</summary>

Maintain two lists: all bookings, and all double-booked regions.

</details>

<details><summary>Hint 2</summary>

Reject a new booking if it overlaps any double-booked region.

</details>

<details><summary>Hint 3</summary>

Otherwise, record new double regions from overlaps with existing bookings.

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
true
true
true
false
true
true
```

