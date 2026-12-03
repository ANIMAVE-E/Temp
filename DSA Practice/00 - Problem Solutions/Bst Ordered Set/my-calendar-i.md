# My Calendar I

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: design, ordered-set, binary-search · Category: Bst Ordered Set

> Brute force to optimized: checking a new booking against every existing one versus a sorted structure that only needs to check the two nearest neighbors.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/my-calendar-i  
Code editor: https://algorithmxlr8.io/solve-dsa/my-calendar-i

## 1. Problem Statement

**Problem Summary:** Design a class representing a calendar that supports book(start, end), adding a new event covering [start, end). Return true if the event can be added without overlapping any existing event, and false otherwise (in which case it is not added).

![](../images/my-calendar-i/1785404709529-950192945.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | A sequence of book(start, end) calls |
| Output | true or false, whether each booking was accepted |
| Goal | Check for overlap quickly, even as the number of existing bookings grows |
| Constraints | 0 <= start < end <= 10^9; up to 1000 calls to book |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Two intervals overlap exactly when one starts before the other ends, on both sides | A direct overlap check between the new interval and existing ones |
| Bookings accumulate, and each new one must be checked against all previous ones | Keeping existing bookings sorted lets a binary search narrow down to only the few that could possibly overlap |

---

## 3. Understand the Problem

Maintain a growing set of non-overlapping booked intervals. For each new booking request, accept it (and keep it) only if it does not overlap any existing booking.

> **Analogy: A Single Meeting Room That Cannot Double-Book**
> 
> Picture a single meeting room booking system where no two meetings are allowed to overlap. Each new request is only approved if it does not conflict with any meeting already on the calendar.

![](../images/my-calendar-i/1785404711312-76300386.png)

*Keeping bookings sorted lets a search narrow to just the neighbors that could overlap*

---

## 4. Understand with Examples

### Example: bookings = [[10,20],[15,25],[20,30]]

book(10,20) is accepted (true); book(15,25) overlaps [10,20) and is rejected (false); book(20,30) starts exactly where [10,20) ends, no overlap, accepted (true). Results: [true, false, true].

---

## 5. How Should We Think?

Before checking a new booking against every existing one, notice that keeping bookings sorted by start time means only a couple of neighboring bookings could possibly overlap the new one.

> 💡 **Building the Intuition**
> 
> Observation 1: Two intervals [s1, e1) and [s2, e2) overlap exactly when s1 is less than e2 AND s2 is less than e1.  
>   
> Observation 2: If existing bookings are kept sorted by start time, the only bookings that could possibly overlap a new [start, end) are the one starting just before it, and the one starting just after it.  
>   
> Observation 3: A binary search (or a balanced search tree / sorted map) finds those neighboring bookings in O(log n), rather than scanning every existing booking.  
>   
> Observation 4: Checking overlap against just those 1 or 2 neighbors is enough to correctly decide whether the new booking can be added.

This leads to maintaining bookings in a sorted structure by start time, and using a search to check only the relevant neighbors for overlap, instead of every existing booking.

---

## 6. Brute Force Solution

Keep bookings in a plain list. For each new booking, check it directly against every existing booking for overlap.

### Step by step algorithm

- For every existing booking, check whether it overlaps the new [start, end).
- If any overlap is found, reject the new booking (return false).
- If no overlap is found with any existing booking, add the new booking to the list and return true.

![](../images/my-calendar-i/1785404713243-96180793.png)

*Brute force flow: check the new booking against every existing one directly*

**python**

```python
class MyCalendar:
    def __init__(self):
        self.bookings = []

    def book(self, start, end):
        for s, e in self.bookings:              # check against every existing booking
            if start < e and s < end:
                return False
        self.bookings.append((start, end))
        return True
```

**java**

```java
import java.util.*;

public class MyCalendar {
    List<int[]> bookings = new ArrayList<>();

    boolean book(int start, int end) {
        for (int[] b : bookings) {                 // check against every existing booking
            if (start < b[1] && b[0] < end) return false;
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

class MyCalendar {
public:
    vector<pair<int,int>> bookings;

    bool book(int start, int end) {
        for (auto& b : bookings) {                   // check against every existing booking
            if (start < b.second && b.first < end) return false;
        }
        bookings.push_back({start, end});
        return true;
    }
};
```

### Why the code is written this way

- Every existing booking is checked directly, in whatever order they happen to be stored.
- The overlap condition, start less than the other's end AND the other's start less than end, is applied identically for every comparison.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) per booking, checking every existing one; O(n squared) across n calls total.  
> **Space:** O(n) for the stored bookings.

**Limitation:** most of the existing bookings could not possibly overlap a given new one, only the ones with nearby start times are actually relevant; checking every single one wastes effort as the calendar grows.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every booking is wasteful: if bookings are kept sorted by start time, only the booking immediately before and immediately after the new one's start time could possibly overlap it.  
>   
> What structure supports fast neighbor lookup: a sorted map or balanced search tree keyed by start time, supporting O(log n) insertion and O(log n) "find the neighbor" queries.  
>   
> The core idea: find the booking with the largest start time that is still less than or equal to the new booking's start (the "floor"), and the booking with the smallest start time greater than it (the "ceiling"), and check overlap against only those two.

Maintain bookings in a sorted map keyed by start time. For a new [start, end), find the floor entry (the closest existing booking starting at or before start) and check whether its end exceeds start; find the ceiling entry (the closest existing booking starting after start) and check whether its start is less than end. If neither overlaps, insert the new booking and return true.

---

## 9. Optimized Solution

![](../images/my-calendar-i/1785404715151-852762558.png)

*Optimized flow: binary search for the two possible neighbors, check only those*

**python**

```python
from sortedcontainers import SortedDict

class MyCalendar:
    def __init__(self):
        self.bookings = SortedDict()          # start time -> end time, kept sorted

    def book(self, start, end):
        idx = self.bookings.bisect_right(start)
        # check the booking just before (floor)
        if idx > 0:
            prev_start = self.bookings.keys()[idx - 1]
            if self.bookings[prev_start] > start:
                return False
        # check the booking just after (ceiling)
        if idx < len(self.bookings):
            next_start = self.bookings.keys()[idx]
            if next_start < end:
                return False
        self.bookings[start] = end
        return True
```

**java**

```java
import java.util.*;

public class MyCalendar {
    TreeMap<Integer, Integer> bookings = new TreeMap<>();   // start -> end, kept sorted

    boolean book(int start, int end) {
        Map.Entry<Integer, Integer> prev = bookings.floorEntry(start);
        if (prev != null && prev.getValue() > start) return false;      // floor neighbor overlaps
        Map.Entry<Integer, Integer> next = bookings.ceilingEntry(start);
        if (next != null && next.getKey() < end) return false;           // ceiling neighbor overlaps
        bookings.put(start, end);
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyCalendar {
public:
    map<int,int> bookings;   // start -> end, kept sorted automatically

    bool book(int start, int end) {
        auto next = bookings.lower_bound(start);
        if (next != bookings.end() && next->first < end) return false;   // ceiling neighbor overlaps
        if (next != bookings.begin()) {
            auto prev = prev_iterator(next);
            if (prev->second > start) return false;                        // floor neighbor overlaps
        }
        bookings[start] = end;
        return true;
    }

private:
    map<int,int>::iterator prev_iterator(map<int,int>::iterator it) {
        return --it;
    }
};
```

### Why This Works

Since bookings are kept sorted by start time, any booking that could possibly overlap a new [start, end) must be either the one immediately before it (whose end might extend past start) or the one immediately after it (whose start might be before end). No booking further away in either direction can overlap, since sorted order guarantees everything else is either entirely before or entirely after those two neighbors. Checking just those two is therefore sufficient, and finding them takes only O(log n) in a sorted map.

> **Time and Space Complexity**
> 
> **Time:** O(log n) per booking.  
> **Space:** O(n) for the sorted map of bookings.

---

## 10. Complexity Comparison

| Solution | Time per call | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every booking) | O(n) | O(n) | Correct, but slows down as the calendar fills up. |
| Optimized (sorted map, check only neighbors) | O(log n) | O(n) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

My Calendar I shows how keeping data sorted turns an "overlap check against everything" problem into an "overlap check against just the nearest neighbors" problem, answerable with a fast search instead of a full scan.

### Common Mistakes

- Using a strict less-than-or-equal check for overlap instead of strict less-than, which would incorrectly reject bookings that only touch at their boundary.
- Checking only one neighbor (just before, or just after) instead of both.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A new booking that starts exactly when another ends | Not considered overlapping, since intervals are half-open [start, end). |
| The very first booking | Always accepted, no existing bookings to conflict with. |

### Interview Tips

Explicitly stating the overlap condition (start1 < end2 and start2 < end1) up front, and then explaining why sorted order limits the relevant comparisons to just two neighbors, demonstrates the full reasoning clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every existing booking"**, think: keep bookings sorted by start time, and only the immediate neighbors could possibly overlap.

### Interview Follow-up Questions

- How would this extend to My Calendar II, which allows double-booking but not triple-booking?
- How would you support removing a previously accepted booking?

### Pattern Connections

- My Calendar II and My Calendar III, progressively harder variants of the same overlap-tracking idea.
- Any "insert into a sorted structure, check only the neighbors" design problem.

> **Complexity Summary**
> 
> The brute force runs in O(n) time per call. The optimized sorted-map approach runs in O(log n) time per call. Both use O(n) space.

---

## 12. Final Summary

- **Pattern:** a sorted structure (by start time), reducing an overlap check to just the nearest neighbors.
- **Core Idea:** only the booking immediately before and immediately after a new booking's start time could possibly overlap it; check just those two.
- **Time:** O(n) per call for the brute force, O(log n) per call for the optimized approach.
- **Space:** O(n) for both.
- **Most Important Observation:** sorted order limits which existing bookings can possibly overlap a new one to just its immediate neighbors.
- **Interview Difficulty:** a clean introduction to sorted-structure-based interval management.
- **One line memory trick:** keep bookings sorted; only the neighbors can possibly overlap.

---

# Practice in the code editor

## Problem

You are implementing a program to use as your calendar. We can add a new event if adding the event will not cause a double booking.

A double booking happens when two events have some non-empty intersection (i.e., some moment is common to both events.).

The event can be represented as a pair of integers startTime and endTime that represents a booking on the half-open interval [startTime, endTime), the range of real numbers x such that startTime <= x < endTime.

Implement the MyCalendar class:
- MyCalendar() Initializes the calendar object.
- boolean book(int startTime, int endTime) Returns true if the event can be added to the calendar successfully without causing a double booking. Otherwise, return false and do not add the event to the calendar.

Because the intervals are half-open, an event that ends at time t does not conflict with an event that starts at time t. A rejected booking is not stored, so it never blocks any later booking.

Input format: The first line contains an integer q, the number of calls to book. Each of the next q lines contains two integers startTime and endTime for one call, in the order the calls are made on a single calendar.

Output format: Print q lines. The ith line is true or false (in lowercase), the value returned by the ith call to book.

## Examples

**Example 1**

```
Input:  book(10, 20), book(15, 25), book(20, 30)
Output: [true, false, true]
```

book(10, 20) returns true because the calendar is empty. book(15, 25) returns false because it overlaps [10, 20) during [15, 20), so it is rejected. book(20, 30) returns true because the first event ends exactly at 20, and [10, 20) and [20, 30) share no moment.

## Constraints

- `0 <= start < end <= 10^9`
- `At most 1000 calls will be made to book`

## Hints

<details><summary>Hint 1</summary>

Two intervals overlap exactly when start1 < end2 and start2 < end1.

</details>

<details><summary>Hint 2</summary>

Keep bookings sorted by start time; only the immediate neighbors could possibly overlap a new one.

</details>

<details><summary>Hint 3</summary>

A sorted map (or similar ordered structure) finds those neighbors in O(log n).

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
    // For each of q "start end" calls, print "true" if it can be booked
    // without overlapping any existing booking, otherwise "false".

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
        // For each of q "start end" calls, print "true" if it can be booked
        // without overlapping any existing booking, otherwise "false".
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # For each of q "start end" calls, print "true" if it can be booked
    # without overlapping any existing booking, otherwise "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// For each of q "start end" calls, print "true" if it can be booked
// without overlapping any existing booking, otherwise "false".

```

## Sample test cases

**Test 1**

Input:

```
3
10 20
15 25
20 30
```

Expected output:

```
true
false
true
```

