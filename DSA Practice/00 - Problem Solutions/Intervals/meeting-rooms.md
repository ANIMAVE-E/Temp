# Meeting Rooms

Difficulty: **Beginner** · Level 4 · 7 min read · Tags: intervals, sorting, array · Category: Intervals

> Brute force to optimized: checking every pair versus sorting by start time and checking only adjacent pairs.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/meeting-rooms  
Code editor: https://algorithmxlr8.io/solve-dsa/meeting-rooms

## 1. Problem Statement

**Problem Summary:** Given an array of meeting time intervals, where intervals[i] = [start, end], determine if a person could attend all the meetings, i.e., return true if no two meetings overlap, or false otherwise.

![](../images/meeting-rooms/1785420369020-406305048.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | intervals, an array of [start, end] meeting times |
| Output | true if no two meetings overlap, false otherwise |
| Goal | Detect any overlap efficiently by sorting first |
| Constraints | 0 <= intervals.length <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Detect ANY overlap among a set of intervals" | Sort by start time first, then only adjacent pairs need checking |
| A single person attending all meetings | Once sorted, overlap can only occur between a meeting and its immediate predecessor |

---

## 3. Understand the Problem

Two meetings overlap if one starts before the other ends. Checking every pair directly works but is wasteful; sorting meetings by start time first means any overlap must occur between a meeting and the one immediately before it in this sorted order, since anything ending before that would end even earlier relative to later meetings.

> **Analogy: Checking a Single Person's Day Planner for Double-Bookings**
> 
> Picture a day planner listed in the order meetings were scheduled, not necessarily by time. To check for any double-booking, sorting by start time first lets you scan through once, checking only whether each meeting starts before the previous one (in sorted order) has ended.

![](../images/meeting-rooms/1785420371115-147162723.png)

*After sorting by start time, only adjacent meetings can conflict*

---

## 4. Understand with Examples

### Example: intervals = [[0,30],[5,10],[15,20]]

Result: false. Meeting [0,30] overlaps with both [5,10] and [15,20], so not all meetings can be attended.

---

## 5. How Should We Think?

Before checking every pair of meetings, notice that sorting by start time first means any overlap must show up between CONSECUTIVE meetings in that sorted order, since a later-starting meeting could never overlap with an even earlier one without also overlapping its closer neighbor.

> 💡 **Building the Intuition**
> 
> Observation 1: Two meetings overlap exactly when one starts before the other ends.  
>   
> Observation 2: If meetings are sorted by start time, and meeting i does not overlap with meeting i-1 (the immediately preceding one), it cannot overlap with any meeting before i-1 either, since those all start even earlier and end no later than meeting i-1 in the relevant sense for this check.  
>   
> Observation 3: This means only checking each meeting against its IMMEDIATE predecessor in sorted order (rather than every earlier meeting) is sufficient to detect the FIRST overlap.  
>   
> Observation 4: A single pass after sorting, checking if the current meeting starts before the previous one's end, is both necessary and sufficient to detect any overlap.

This leads to sorting intervals by start time, then a single pass checking whether each meeting starts before the previous one ends.

---

## 6. Brute Force Solution

Check every pair of meetings directly for overlap.

### Step by step algorithm

- For every pair of meetings (i, j) with i < j, check whether they overlap.
- Two meetings overlap if one starts before the other ends.
- If any overlapping pair is found, return false; otherwise return true.

**python**

```python
def can_attend_meetings_brute(intervals):
    n = len(intervals)
    for i in range(n):
        for j in range(i + 1, n):                          # check every pair directly
            a, b = intervals[i], intervals[j]
            if a[0] < b[1] and b[0] < a[1]:
                return False
    return True
```

**java**

```java
public class Main {
    static boolean canAttendMeetingsBrute(int[][] intervals) {
        int n = intervals.length;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {                  // check every pair directly
                int[] a = intervals[i], b = intervals[j];
                if (a[0] < b[1] && b[0] < a[1]) return false;
            }
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool canAttendMeetingsBrute(vector<vector<int>>& intervals) {
    int n = intervals.size();
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {                      // check every pair directly
            auto& a = intervals[i]; auto& b = intervals[j];
            if (a[0] < b[1] && b[0] < a[1]) return false;
        }
    }
    return true;
}
```

### Why the code is written this way

- Checking every pair directly implements the overlap definition without needing to sort first.
- This costs O(n squared), unnecessary once sorting reduces the check to only adjacent pairs.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared).  
> **Space:** O(1) extra.

**Limitation:** sorting by start time first reduces the check to only adjacent pairs, achieving O(n log n) instead of O(n squared).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every pair is unnecessary: once meetings are sorted by start time, if meeting i does not overlap with its immediate predecessor, it cannot overlap with anything even earlier, since the predecessor already represents the "closest" competing end time.  
>   
> The single-pass check: after sorting, walk through the meetings once, checking if the current meeting's start is before the previous meeting's end; if so, an overlap is found immediately.  
>   
> Why this is sufficient: any overlap that exists must appear between some adjacent pair in the sorted order, since overlap is a "local" property once the meetings are ordered by start time.  
>   
> The core idea: sort by start time, then a single O(n) pass checking only adjacent pairs.

Sort intervals by start time. In a single pass, check if each meeting's start is before the previous meeting's end; if so, return false. If the pass completes without finding an overlap, return true.

---

## 9. Optimized Solution

### Dry run for intervals = [[0,30],[5,10],[15,20]]

| Sorted order | Check | Result |
|---|---|---|
| [0,30], [5,10], [15,20] | [5,10] starts (5) before [0,30] ends (30) | overlap found, return false |

![](../images/meeting-rooms/1785420374207-270645459.png)

*Sort by start time, then a single pass checks only adjacent pairs for overlap*

**python**

```python
def can_attend_meetings(intervals):
    intervals.sort(key=lambda x: x[0])                # sort by start time
    for i in range(1, len(intervals)):
        if intervals[i][0] < intervals[i - 1][1]:        # starts before previous ends
            return False
    return True
```

**java**

```java
import java.util.*;

public class Main {
    static boolean canAttendMeetings(int[][] intervals) {
        Arrays.sort(intervals, (a, b) -> a[0] - b[0]);       // sort by start time
        for (int i = 1; i < intervals.length; i++) {
            if (intervals[i][0] < intervals[i - 1][1]) return false;   // starts before previous ends
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool canAttendMeetings(vector<vector<int>>& intervals) {
    sort(intervals.begin(), intervals.end());                // sort by start time (then end)
    for (int i = 1; i < (int)intervals.size(); i++) {
        if (intervals[i][0] < intervals[i - 1][1]) return false;   // starts before previous ends
    }
    return true;
}
```

### Why This Works

Sorting by start time guarantees that if any overlap exists in the whole set, it must appear between some pair of meetings that are ADJACENT in this sorted order, since overlap is fundamentally about a start time falling before some end time, and the closest preceding end time (from the immediately previous meeting) is the tightest constraint to check. A single pass checking only this adjacent relationship is therefore both necessary and sufficient.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by the sort.  
> **Space:** O(1) extra (or O(n) if the sort is not in-place).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every pair | O(n squared) | O(1) | Correct, but slower than necessary. |
| Sort, then single pass | O(n log n) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Meeting Rooms is the foundational interval-overlap-detection problem: sort by start time, then only adjacent pairs need checking, a technique reused throughout interval problems.

### Common Mistakes

- Forgetting to sort first and instead directly comparing meetings in their original input order.
- Using "<=" instead of "<" when comparing start to the previous end, incorrectly treating back-to-back (touching but not overlapping) meetings as conflicting.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Meetings that touch exactly (one ends exactly when the next starts) | Not considered overlapping, correctly returns true if this is the only "conflict". |
| Empty intervals array | Trivially returns true. |

### Interview Tips

Explicitly stating "sort by start time, then adjacent-pair checking suffices" up front demonstrates the key insight clearly before coding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"detect any overlap among a set of intervals"**, think: sort by start time, then check only adjacent pairs.

### Interview Follow-up Questions

- How would you extend this to Meeting Rooms II, finding the MINIMUM number of rooms needed for possibly-overlapping meetings?
- How would you handle meetings given as [start, duration] instead of [start, end]?

### Pattern Connections

- Meeting Rooms II, extending this same sort-based technique with a min-heap to track room usage.
- Merge Intervals, using the identical "sort by start, then compare adjacent" foundation.

> **Complexity Summary**
> 
> Checking every pair costs O(n squared) time; sorting then a single pass costs O(n log n) time, both using O(1) extra space.

---

## 12. Final Summary

- **Pattern:** sort by start time, then check only adjacent pairs for overlap.
- **Core Idea:** after sorting, any overlap must appear between consecutive meetings, so a single pass suffices.
- **Time:** O(n squared) for checking every pair, O(n log n) for sort-then-scan.
- **Space:** O(1) extra for both.
- **Most Important Observation:** sorting by start time turns a global overlap check into a local, adjacent-pair check.
- **Interview Difficulty:** a foundational, frequently-reused interval technique.
- **One line memory trick:** sort by start; check if each meeting starts before the previous ends.

---

# Practice in the code editor

## Problem

Given an array of meeting time intervals where intervals[i] = [start_i, end_i], determine if a person could attend all meetings.

A person can attend all meetings only if no two meetings overlap. A meeting occupies the time from start_i up to end_i. If one meeting ends at the exact moment another one starts (end_i == start_j), they do not overlap and both can be attended.

The intervals are not given in any particular order. If there are no meetings at all, the answer is true.

Input format: the first line contains an integer n, the number of meetings. Each of the next n lines contains two integers start_i and end_i.

Output format: print true if the person can attend every meeting, otherwise print false.

## Examples

**Example 1**

```
Input:  intervals = [[0,30],[5,10],[15,20]]
Output: false
```

The meeting [0,30] overlaps with both [5,10] and [15,20], so the person cannot attend all of them.
**Example 2**

```
Input:  intervals = [[7,10],[2,4]]
Output: true
```

Sorted by start time the meetings are [2,4] and [7,10]. The first one ends at 4, before the second one starts at 7, so there is no overlap.

## Constraints

- `0 <= intervals.length <= 10^4`
- `intervals[i].length == 2`
- `0 <= start_i < end_i <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Sort intervals by start time.

</details>

<details><summary>Hint 2</summary>

Check if each meeting starts before the previous one ends.

</details>

<details><summary>Hint 3</summary>

If any such overlap is found, return false.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<vector<int>> intervals(n, vector<int>(2));
    for (int i = 0; i < n; i++) cin >> intervals[i][0] >> intervals[i][1];

    // Write your solution here.
    // Print "true" or "false".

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
        int[][] intervals = new int[n][2];
        for (int i = 0; i < n; i++) { intervals[i][0] = sc.nextInt(); intervals[i][1] = sc.nextInt(); }

        // Write your solution here.
        // Print "true" or "false".
    }
}

```

**python**

```python
def main():
    n = int(input())
    intervals = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print "true" or "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const intervals = [];
for (let i = 0; i < n; i++) intervals.push(data[1 + i].split(/\s+/).map(Number));

// Write your solution here.
// Print "true" or "false".

```

## Sample test cases

**Test 1**

Input:

```
3
0 30
5 10
15 20
```

Expected output:

```
false
```

