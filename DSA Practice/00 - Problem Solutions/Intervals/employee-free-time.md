# Employee Free Time

Difficulty: **Advanced** · Level 2 · 9 min read · Tags: intervals, sorting, array · Category: Intervals

> Brute force to optimized: marking every individual time unit versus flattening all schedules and applying standard Merge Intervals to find the gaps.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/employee-free-time  
Code editor: https://algorithmxlr8.io/solve-dsa/employee-free-time

## 1. Problem Statement

**Problem Summary:** Given the working schedule for a company's employees, where schedule[i] is a sorted list of non-overlapping intervals representing employee i's working time, return a sorted list of finite intervals representing the COMMON, positive-length free time shared by ALL employees, ignoring the open ends of the overall timeline (before the first interval and after the last).

![](../images/employee-free-time/1785421179406-854557997.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | schedule, a list of employees, each a sorted list of non-overlapping [start, end] intervals |
| Output | Sorted, finite intervals of time when EVERY employee is simultaneously free |
| Goal | Find the common free time efficiently by treating the whole company's combined schedule as one interval-merging problem |
| Constraints | 1 <= schedule.length, schedule[i].length <= 50 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Common free time across MULTIPLE independent schedules" | Combine all intervals from every employee into ONE list, then apply standard Merge Intervals |
| "Gaps between busy periods" | Once merged, the answer is simply the gaps between consecutive merged intervals |

---

## 3. Understand the Problem

The company is collectively busy during any time covered by AT LEAST ONE employee's schedule. This means combining every employee's intervals into a single list and merging overlaps gives the exact busy periods for the WHOLE company; any gap between these merged busy periods is, by definition, free time for every employee simultaneously.

> **Analogy: Finding a Meeting Time That Works for an Entire Team**
> 
> Picture wanting to find a time slot when NOBODY on a team is busy, given each person's individual meeting schedule. Combining every person's busy times into one big list, merging any that overlap, reveals the entire team's collective busy periods; whatever time is left between them is when everyone is simultaneously free.

![](../images/employee-free-time/1785421181392-199646326.png)

*Flatten every employee's intervals into one list, merge overlaps, and the gaps are the shared free time*

---

## 4. Understand with Examples

### Example: schedule = [[[1,2],[5,6]],[[1,3]],[[4,10]]]

Result: [[3,4]]. Combined busy intervals merge into [1,3] and [4,10] (and [1,2],[5,6] merge in since they fall within these); the gap between them, [3,4], is the only common free time.

---

## 5. How Should We Think?

Before tracking each employee's schedule separately and cross-referencing them, notice that "free for everyone" is exactly the complement of "busy for at least one employee," which means combining ALL employees' intervals into one list and applying standard interval merging directly gives the company-wide busy periods, whose gaps are the answer.

> 💡 **Building the Intuition**
> 
> Observation 1: The company as a whole is busy at any moment covered by ANY employee's working interval, regardless of which employee.  
>   
> Observation 2: This means the distinction between employees can be discarded entirely once the goal shifts to finding company-wide busy periods; combining every interval from every employee into one flat list is valid.  
>   
> Observation 3: Sorting this combined list by start time and merging overlapping intervals (the standard Merge Intervals technique) produces the exact set of company-wide busy periods.  
>   
> Observation 4: The GAPS between these consecutive merged busy periods are, by definition, moments when NO employee is working, i.e., common free time for everyone.

This leads to flattening every employee's intervals into one combined list, sorting and merging them via standard Merge Intervals, then reporting the gaps between consecutive merged intervals as the answer.

---

## 6. Brute Force Solution

Check every possible unit of time within the overall range, determining whether it falls within any employee's working interval, and collecting the maximal stretches where none do.

### Step by step algorithm

- Determine the overall time range spanning all schedules.
- For each unit of time in this range, check whether it falls within ANY employee's working interval.
- Collect maximal stretches where no employee is working as free time intervals.

**python**

```python
def employee_free_time_brute(schedule):
    all_intervals = [iv for emp in schedule for iv in emp]
    lo = min(iv[0] for iv in all_intervals)
    hi = max(iv[1] for iv in all_intervals)
    busy = [False] * (hi - lo + 1)
    for start, end in all_intervals:
        for t in range(start, end):                       # mark every busy unit directly
            busy[t - lo] = True
    result = []
    i = 0
    while i < len(busy):
        if not busy[i]:
            j = i
            while j < len(busy) and not busy[j]:
                j += 1
            if i > 0 and j < len(busy):                       # only interior gaps count
                result.append([lo + i, lo + j])
            i = j
        else:
            i += 1
    return result
```

**java**

```java
// Conceptually: mark every individual time unit as busy or free by scanning
// all employees' intervals directly, then collect maximal free stretches.
// Correct, but costs time proportional to the total TIME RANGE, not just
// the number of intervals, which can be far larger.
```

### Why the code is written this way

- Marking every individual time unit directly and correctly identifies busy versus free time.
- This costs time proportional to the TOTAL TIME RANGE spanned, which can be vastly larger than the actual number of intervals involved.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(total time range spanned), potentially far larger than the interval count.  
> **Space:** O(total time range spanned).

**Limitation:** working directly with intervals (via sort and merge) rather than individual time units reduces the cost to O(N log N), N being the total number of intervals across all employees, independent of the time range's magnitude.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why working at the level of individual time units is wasteful: the actual number of INTERVALS is what matters, not the magnitude of the time values themselves, which could span a huge range with relatively few actual intervals.  
>   
> The flatten-and-merge approach: combine all N intervals across every employee into one list; sort by start time; merge overlapping intervals exactly as in standard Merge Intervals, in O(N log N).  
>   
> Extracting the answer: after merging, walk through the merged list once, and for every pair of CONSECUTIVE merged intervals, the gap between the first one's end and the second one's start is a valid piece of common free time.  
>   
> The core idea: treat "company-wide free time" as literally the Merge Intervals problem applied to the union of all employees' schedules, then read off the gaps.

Flatten all employees' intervals into one list. Sort by start time and merge overlaps (standard Merge Intervals). Walk through the merged list once, recording the gap between each pair of consecutive merged intervals as a free time interval.

---

## 9. Optimized Solution

### Dry run for schedule = [[[1,2],[5,6]],[[1,3]],[[4,10]]]

| Step | Result |
|---|---|
| Flatten | [1,2],[5,6],[1,3],[4,10] |
| Sort by start | [1,2],[1,3],[4,10],[5,6] |
| Merge overlaps | [1,3] (from [1,2] and [1,3] merging), [4,10] (absorbs [5,6]) |
| Gaps between merged intervals | [3,4] is the only gap |

![](../images/employee-free-time/1785421185092-102958925.png)

*Standard Merge Intervals on the flattened list, then read off the gaps between merged intervals*

**python**

```python
def employee_free_time(schedule):
    all_intervals = [iv for emp in schedule for iv in emp]
    all_intervals.sort(key=lambda x: x[0])                 # sort the flattened list
    merged = []
    for start, end in all_intervals:
        if merged and start <= merged[-1][1]:
            merged[-1][1] = max(merged[-1][1], end)              # extend, standard Merge Intervals
        else:
            merged.append([start, end])
    result = []
    for i in range(1, len(merged)):
        result.append([merged[i - 1][1], merged[i][0]])           # gap between consecutive merged intervals
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<int[]> employeeFreeTime(List<List<int[]>> schedule) {
        List<int[]> all = new ArrayList<>();
        for (List<int[]> emp : schedule) all.addAll(emp);
        all.sort((a, b) -> a[0] - b[0]);                           // sort the flattened list
        List<int[]> merged = new ArrayList<>();
        for (int[] iv : all) {
            if (!merged.isEmpty() && iv[0] <= merged.get(merged.size() - 1)[1]) {
                merged.get(merged.size() - 1)[1] = Math.max(merged.get(merged.size() - 1)[1], iv[1]);  // extend
            } else {
                merged.add(iv);
            }
        }
        List<int[]> result = new ArrayList<>();
        for (int i = 1; i < merged.size(); i++) {
            result.add(new int[]{merged.get(i - 1)[1], merged.get(i)[0]});      // gap between merged intervals
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> employeeFreeTime(vector<vector<vector<int>>>& schedule) {
    vector<vector<int>> all;
    for (auto& emp : schedule) for (auto& iv : emp) all.push_back(iv);
    sort(all.begin(), all.end());                                  // sort the flattened list
    vector<vector<int>> merged;
    for (auto& iv : all) {
        if (!merged.empty() && iv[0] <= merged.back()[1]) {
            merged.back()[1] = max(merged.back()[1], iv[1]);          // extend, standard Merge Intervals
        } else {
            merged.push_back(iv);
        }
    }
    vector<vector<int>> result;
    for (int i = 1; i < (int)merged.size(); i++) {
        result.push_back({merged[i-1][1], merged[i][0]});             // gap between merged intervals
    }
    return result;
}
```

### Why This Works

Since the company is busy at any moment covered by ANY employee's schedule, merging all intervals from every employee into one combined, non-overlapping set of busy periods exactly captures the company-wide busy times, regardless of who was busy when. Any gap between two consecutive merged busy periods is, by construction, a stretch of time no employee is working, which is exactly the definition of common free time.

> **Time and Space Complexity**
> 
> **Time:** O(N log N), N being the total number of intervals across all employees.  
> **Space:** O(N) for the flattened and merged lists.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Mark every individual time unit | O(total time range) | O(total time range) | Correct, but can be far slower than the interval count warrants. |
| Flatten, sort, merge, read gaps | O(N log N) | O(N) | The expected, efficient solution. |

---

## 11. Key Takeaways

Employee Free Time is an elegant demonstration that "common free time across multiple schedules" reduces directly to the standard Merge Intervals problem, once the distinction between individual employees is dropped in favor of company-wide busy periods.

### Common Mistakes

- Trying to track each employee's schedule separately and cross-reference them, missing the simpler flatten-and-merge reduction.
- Forgetting that the answer only includes INTERIOR gaps (between merged intervals), not the open-ended time before the first or after the last.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All employees are busy for the entire overall time range with no gaps | Returns an empty list, correctly indicating no common free time exists. |
| A single employee with a single interval | Trivially produces no free time gaps (only one merged interval, no pairs to compare). |

### Interview Tips

Explicitly stating "this reduces to Merge Intervals on the flattened, employee-agnostic list of all busy times" is the key insight that should be stated clearly before coding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find time free across MULTIPLE independent schedules"**, think: flatten all schedules into one list, merge overlaps, and read off the gaps.

### Interview Follow-up Questions

- How would you find free time for only a SUBSET of employees, not all of them?
- How would you handle schedules that update dynamically over time, without re-merging everything from scratch?

### Pattern Connections

- Merge Intervals, the exact core technique this problem reduces to after flattening.
- Any "find gaps in combined coverage from multiple independent sources" problem.

> **Complexity Summary**
> 
> Marking individual time units costs time proportional to the total time range, potentially far larger than needed; the flatten-sort-merge approach costs O(N log N) time and O(N) space, independent of the time range's magnitude.

---

## 12. Final Summary

- **Pattern:** reduce "common free time across multiple schedules" to standard Merge Intervals on the flattened, combined list.
- **Core Idea:** flatten all employees' intervals into one list, sort and merge overlaps, then report the gaps between consecutive merged intervals.
- **Time:** O(total time range) for the brute force, O(N log N) for the optimized flatten-and-merge approach.
- **Space:** O(total time range) versus O(N).
- **Most Important Observation:** "free for everyone" is exactly the gaps in the union of everyone's busy time, reducing this multi-schedule problem to a single Merge Intervals call.
- **Interview Difficulty:** an elegant reduction problem, testing recognition that employee identity is irrelevant once busy time is combined.
- **One line memory trick:** flatten all schedules, merge intervals, report the gaps.

---

# Practice in the code editor

## Problem

We are given a list schedule of employees, which represents the working time for each employee.

Each employee has a list of non-overlapping intervals, and these intervals are in sorted order. An interval [start, end] means the employee is busy from time start to time end.

Return the list of finite intervals representing common, positive-length free time for all employees, also in sorted order. Free time is time when no employee is working.

Intervals such as [-inf, 1] or [10, inf] are not finite and must not be returned. Intervals of zero length are not free time either: if one interval ends at 5 and another starts at 5, there is no gap. Busy intervals of different employees may overlap.

Input format: the first line is the number of employees e. Then for each employee there is a line with c, the number of intervals of that employee, followed by c lines with two integers start and end.

Output format: print each free interval as "start end" on its own line, in increasing order. If there is no common free time, print nothing.

## Examples

**Example 1**

```
Input:  schedule = [[[1,2],[5,6]],[[1,3]],[[4,10]]]
Output: 3 4
```

All busy intervals together are [1,2], [5,6], [1,3] and [4,10]. Merged they cover [1,3] and [4,10]. The only finite gap between them is [3,4]; the infinite parts before 1 and after 10 are discarded.

## Constraints

- `1 <= schedule.length, schedule[i].length <= 50`
- `0 <= schedule[i][j].start < schedule[i][j].end <= 10^8`

## Hints

<details><summary>Hint 1</summary>

Flatten all employees' intervals into one combined list.

</details>

<details><summary>Hint 2</summary>

Sort and merge overlaps exactly as in standard Merge Intervals.

</details>

<details><summary>Hint 3</summary>

Report the gaps between consecutive merged intervals as the answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int e;
    cin >> e;
    vector<vector<int>> all;
    for (int k = 0; k < e; k++) {
        int c;
        cin >> c;
        for (int i = 0; i < c; i++) {
            int s, en;
            cin >> s >> en;
            all.push_back({s, en});
        }
    }

    // Write your solution here.
    // Print each free interval as "start end" on its own line.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int e = sc.nextInt();
        List<int[]> all = new ArrayList<>();
        for (int k = 0; k < e; k++) {
            int c = sc.nextInt();
            for (int i = 0; i < c; i++) all.add(new int[]{sc.nextInt(), sc.nextInt()});
        }

        // Write your solution here.
        // Print each free interval as "start end" on its own line.
    }
}

```

**python**

```python
def main():
    e = int(input())
    all_intervals = []
    for _ in range(e):
        c = int(input())
        for _ in range(c):
            all_intervals.append(list(map(int, input().split())))

    # Write your solution here.
    # Print each free interval as "start end" on its own line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let ptr = 0;
const e = parseInt(data[ptr++]);
const all = [];
for (let k = 0; k < e; k++) {
  const c = parseInt(data[ptr++]);
  for (let i = 0; i < c; i++) all.push(data[ptr++].split(/\s+/).map(Number));
}

// Write your solution here.
// Print each free interval as "start end" on its own line.

```

## Sample test cases

**Test 1**

Input:

```
3
2
1 2
5 6
1
1 3
1
4 10
```

Expected output:

```
3 4
```

