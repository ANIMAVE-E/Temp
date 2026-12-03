# Merge Intervals

Difficulty: **Intermediate** · Level 3 · 8 min read · Tags: intervals, sorting, array · Category: Intervals

> Brute force to optimized: repeated rescan-and-merge versus sorting by start time and merging in a single pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/merge-intervals  
Code editor: https://algorithmxlr8.io/solve-dsa/merge-intervals

## 1. Problem Statement

**Problem Summary:** Given an array of intervals where intervals[i] = [start_i, end_i], merge all overlapping intervals, and return an array of the non-overlapping intervals that cover all the intervals in the input.

![](../images/merge-intervals/1785420852552-693567126.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | intervals, an array of [start, end] pairs |
| Output | The merged, non-overlapping intervals covering the same total range |
| Goal | Merge efficiently by sorting first, avoiding repeated re-scanning |
| Constraints | 1 <= intervals.length <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Merge all overlapping intervals" | Sort by start time first; overlapping intervals become adjacent, so a single pass suffices |
| Combining ranges into their union | Extend the last merged interval's end whenever the next interval overlaps it |

---

## 3. Understand the Problem

Two intervals overlap if one starts before or when the other ends. Sorting by start time first ensures that if any interval overlaps another, it must overlap the interval immediately preceding it in this sorted order (or one already merged into a running interval), making a single left-to-right pass sufficient.

> **Analogy: Merging Overlapping Reservation Time Blocks**
> 
> Picture several reservation time blocks for the same resource, some of which overlap and should be combined into a single continuous block. Sorting the reservations by start time first, then merging each into the CURRENT combined block if it overlaps (otherwise starting a new combined block), produces the final set of non-overlapping combined reservations in one pass.

![](../images/merge-intervals/1785420854779-660296225.png)

*Sorting by start time makes overlapping intervals adjacent, enabling a single merging pass*

---

## 4. Understand with Examples

### Example: intervals = [[1,3],[2,6],[8,10],[15,18]]

Result: [[1,6],[8,10],[15,18]]. [1,3] and [2,6] overlap and merge into [1,6]; [8,10] and [15,18] are separate.

---

## 5. How Should We Think?

Before repeatedly re-scanning for overlapping pairs, notice that sorting by start time first guarantees any overlap must occur between an interval and the one immediately preceding it (or the running merged interval), so a single pass suffices to merge everything correctly.

> 💡 **Building the Intuition**
> 
> Observation 1: If intervals are sorted by start time, and the current interval's start is less than or equal to the end of the LAST merged interval, they overlap (or touch) and should be combined.  
>   
> Observation 2: Combining means extending the last merged interval's end to the maximum of its current end and the new interval's end, since the new interval might extend further right, or might be entirely contained within the existing merged range.  
>   
> Observation 3: If the current interval does NOT overlap the last merged interval, it starts a brand new merged interval in the result.  
>   
> Observation 4: A single left-to-right pass after sorting correctly produces every merged interval, since once sorted, no interval later in the sequence could possibly overlap an EARLIER merged interval without also overlapping the one immediately before it.

This leads to sorting intervals by start time, then a single pass: extend the last merged interval if the current one overlaps it, otherwise start a new merged interval.

---

## 6. Brute Force Solution

Repeatedly scan the list for any two overlapping intervals, merge them into one, and repeat until no more overlaps are found.

### Step by step algorithm

- Scan all pairs of intervals for any overlap.
- If an overlapping pair is found, merge them into one combined interval and restart the scan.
- Repeat until a full scan finds no more overlapping pairs.

**python**

```python
def merge_intervals_brute(intervals):
    intervals = [list(iv) for iv in intervals]
    merged_something = True
    while merged_something:                              # repeat until no more merges happen
        merged_something = False
        for i in range(len(intervals)):
            for j in range(i + 1, len(intervals)):
                a, b = intervals[i], intervals[j]
                if a[0] <= b[1] and b[0] <= a[1]:            # check overlap directly
                    a[0], a[1] = min(a[0], b[0]), max(a[1], b[1])
                    intervals.pop(j)
                    merged_something = True
                    break
            if merged_something:
                break
    return intervals
```

**java**

```java
// Conceptually: repeatedly scan all pairs for any overlap, merging them
// and restarting the scan, until a full pass finds no more overlaps.
// Correct, but potentially O(n^3) in the worst case due to repeated rescans.
```

### Why the code is written this way

- Repeatedly scanning and merging directly implements the "keep merging until nothing overlaps" definition.
- Restarting the scan after every single merge is wasteful, potentially costing O(n cubed) in the worst case.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** up to O(n cubed) in the worst case, due to repeated full rescans after each merge.  
> **Space:** O(n) for the result.

**Limitation:** sorting by start time first means overlaps can only occur between adjacent (or running-merged) intervals, letting a SINGLE pass replace repeated rescanning, achieving O(n log n) instead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why repeated rescanning is unnecessary: once sorted by start time, any overlap involving a given interval can ONLY be with the interval immediately before it (or the currently accumulating merged interval), never with something further back that has already been finalized.  
>   
> The single-pass merge: maintain a result list; for each interval in sorted order, if it overlaps the LAST interval in the result (its start is <= that interval's end), extend that last interval's end; otherwise, append the current interval as a new entry.  
>   
> Why this is correct: sorting guarantees that once an interval in the result list is "closed" (a later interval did not overlap it), no even-later interval could overlap it either, since starts only increase.  
>   
> The core idea: sort once, then a single O(n) pass merging into the result list directly.

Sort intervals by start time. In a single pass, extend the last interval in the result if the current one overlaps it (start <= last end); otherwise append it as a new interval.

---

## 9. Optimized Solution

### Dry run for intervals = [[1,3],[2,6],[8,10],[15,18]] (already sorted by start)

| Interval | Result before | Overlaps last? | Action |
|---|---|---|---|
| [1,3] | [] | - | append: [[1,3]] |
| [2,6] | [[1,3]] | yes (2<=3) | extend: [[1,6]] |
| [8,10] | [[1,6]] | no (8>6) | append: [[1,6],[8,10]] |
| [15,18] | [[1,6],[8,10]] | no (15>10) | append: [[1,6],[8,10],[15,18]] |

![](../images/merge-intervals/1785420858588-11235473.png)

*A single pass after sorting merges each interval into the result directly*

**python**

```python
def merge_intervals(intervals):
    intervals = sorted(intervals, key=lambda x: x[0])       # sort by start time
    result = []
    for start, end in intervals:
        if result and start <= result[-1][1]:                  # overlaps the last merged interval
            result[-1][1] = max(result[-1][1], end)
        else:
            result.append([start, end])                          # starts a new merged interval
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static int[][] mergeIntervals(int[][] intervals) {
        Arrays.sort(intervals, (a, b) -> a[0] - b[0]);               // sort by start time
        List<int[]> result = new ArrayList<>();
        for (int[] iv : intervals) {
            if (!result.isEmpty() && iv[0] <= result.get(result.size() - 1)[1]) {
                result.get(result.size() - 1)[1] = Math.max(result.get(result.size() - 1)[1], iv[1]);  // extend
            } else {
                result.add(iv);                                                                          // new interval
            }
        }
        return result.toArray(new int[0][]);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> mergeIntervals(vector<vector<int>>& intervals) {
    sort(intervals.begin(), intervals.end());                        // sort by start time
    vector<vector<int>> result;
    for (auto& iv : intervals) {
        if (!result.empty() && iv[0] <= result.back()[1]) {
            result.back()[1] = max(result.back()[1], iv[1]);            // extend
        } else {
            result.push_back(iv);                                          // new interval
        }
    }
    return result;
}
```

### Why This Works

Sorting by start time guarantees that any interval overlapping a previously merged interval must overlap the LATEST such interval currently in the result, since all intervals between them (if any) have starts that fall in between and were already accounted for. This means checking only against the result's last entry, in a single forward pass, correctly and completely merges every overlapping group without ever needing to rescan.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by the sort.  
> **Space:** O(n) for the result.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Repeated rescan-and-merge | up to O(n cubed) | O(n) | Correct, but far too slow. |
| Sort, then single pass | O(n log n) | O(n) | The expected, efficient, standard solution. |

---

## 11. Key Takeaways

Merge Intervals is the foundational "sort by start, single pass merge" technique, reused throughout nearly every interval-related problem.

### Common Mistakes

- Forgetting to sort first, attempting to merge in the original (arbitrary) input order.
- Using "<" instead of "<=" when checking overlap, incorrectly treating touching intervals (like [1,3] and [3,5]) as non-overlapping when the problem intends them to merge.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All intervals overlap into one giant interval | Returns a single merged interval covering everything. |
| No intervals overlap at all | Returns the original intervals unchanged (after sorting). |

### Interview Tips

Explicitly stating "sort by start time, then a single pass since overlaps can only be with the most recent merged interval" demonstrates the key insight clearly before coding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"merge all overlapping intervals"**, think: sort by start time, then a single pass extending or starting new merged intervals.

### Interview Follow-up Questions

- How would you adapt this for Insert Interval, where a single new interval is added to an already-sorted, already-merged list?
- How would you handle streaming intervals that arrive over time, without re-sorting from scratch each time?

### Pattern Connections

- Insert Interval, Meeting Rooms, and Interval List Intersections, all building on this same sort-then-scan interval technique.
- Any "combine overlapping ranges into their union" problem.

> **Complexity Summary**
> 
> Repeated rescan-and-merge costs up to O(n cubed) time; sorting then a single pass costs O(n log n) time, both using O(n) space.

---

## 12. Final Summary

- **Pattern:** sort by start time, then a single pass merging each interval into the result.
- **Core Idea:** extend the last merged interval's end if the current interval overlaps it; otherwise, start a new merged interval.
- **Time:** up to O(n cubed) for repeated rescanning, O(n log n) for sort-then-scan.
- **Space:** O(n) for both.
- **Most Important Observation:** sorting by start time confines every possible overlap to be with the most recently merged interval, enabling a single pass.
- **Interview Difficulty:** a foundational, extremely frequently reused interval technique.
- **One line memory trick:** sort by start; extend the last merged interval if it overlaps, else start fresh.

---

# Practice in the code editor

## Problem

Given an array of intervals where intervals[i] = [start_i, end_i], merge all overlapping intervals, and return an array of the non-overlapping intervals that cover all the intervals in the input.

Two intervals overlap when they share at least one point. Intervals that only touch at an endpoint, such as [1,4] and [4,5], are considered overlapping and are merged into [1,5]. Merging can chain: if A overlaps B and B overlaps C, all three become one interval.

The input intervals are not necessarily sorted. The merged intervals are reported sorted by their start.

Input format: the first line contains an integer n, the number of intervals. Each of the next n lines contains two integers start_i and end_i.

Output format: print each merged interval on its own line as two integers start and end separated by a space, in increasing order of start.

## Examples

**Example 1**

```
Input:  intervals = [[1,3],[2,6],[8,10],[15,18]]
Output: 1 6
8 10
15 18
```

Since intervals [1,3] and [2,6] overlap, merge them into [1,6]. [8,10] and [15,18] do not overlap with anything, so they stay as they are.
**Example 2**

```
Input:  intervals = [[1,4],[4,5]]
Output: 1 5
```

Intervals [1,4] and [4,5] are considered overlapping because they share the point 4, so they merge into [1,5].

## Constraints

- `1 <= intervals.length <= 10^4`
- `intervals[i].length == 2`
- `0 <= start_i <= end_i <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Sort intervals by start time.

</details>

<details><summary>Hint 2</summary>

In a single pass, extend the last merged interval if the current one overlaps it.

</details>

<details><summary>Hint 3</summary>

Otherwise, start a new merged interval.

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
    // Print each merged interval as "start end" on its own line.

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
        // Print each merged interval as "start end" on its own line.
    }
}

```

**python**

```python
def main():
    n = int(input())
    intervals = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print each merged interval as "start end" on its own line.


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
// Print each merged interval as "start end" on its own line.

```

## Sample test cases

**Test 1**

Input:

```
4
1 3
2 6
8 10
15 18
```

Expected output:

```
1 6
8 10
15 18
```

