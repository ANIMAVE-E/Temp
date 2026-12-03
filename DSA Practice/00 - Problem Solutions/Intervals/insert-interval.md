# Insert Interval

Difficulty: **Intermediate** · Level 3 · 8 min read · Tags: intervals, array · Category: Intervals

> Brute force to optimized: appending and re-sorting/re-merging versus a single pass through three zones exploiting the already-sorted input.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/insert-interval  
Code editor: https://algorithmxlr8.io/solve-dsa/insert-interval

## 1. Problem Statement

**Problem Summary:** Given an array of non-overlapping intervals sorted by start time, and a new interval newInterval, insert newInterval into the array, merging any overlaps, so that intervals remain sorted by start time with no overlaps. Return the resulting array.

![](../images/insert-interval/1785420950936-935538917.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | intervals (already sorted, non-overlapping), newInterval |
| Output | intervals with newInterval inserted and merged as needed, still sorted and non-overlapping |
| Goal | Insert and merge in a single pass, exploiting that the input is already sorted |
| Constraints | 0 <= intervals.length <= 10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Intervals already sorted and merged" plus "insert one new interval" | A single pass splitting the array into three zones: before, overlapping, and after the new interval |
| Avoiding a full re-sort/re-merge | Since only ONE new interval is added, a targeted single pass suffices without needing to re-sort everything |

---

## 3. Understand the Problem

Since the existing intervals are already sorted and non-overlapping, inserting a new interval only requires finding where it fits: intervals entirely before it stay as they are, intervals overlapping it get merged into one combined interval, and intervals entirely after it stay as they are, all identifiable in a single pass without re-sorting.

> **Analogy: Inserting a New Reservation into an Already-Organized Schedule**
> 
> Picture an already neatly organized, non-overlapping reservation schedule, and needing to insert one new reservation that might overlap a few existing ones. Rather than rebuilding the entire schedule from scratch, you can walk through it once: keep everything before the new reservation as is, merge everything it overlaps into one combined block, then keep everything after as is.

![](../images/insert-interval/1785420953081-363834841.png)

*Three zones in a single pass: intervals before, intervals overlapping (merged), intervals after*

---

## 4. Understand with Examples

### Example: intervals = [[1,3],[6,9]], newInterval = [2,5]

Result: [[1,5],[6,9]]. [1,3] overlaps [2,5], merging into [1,5]; [6,9] does not overlap and stays separate.

---

## 5. How Should We Think?

Before treating this as a general "add one interval, then re-merge everything," notice that the existing intervals are ALREADY sorted and merged, so a single pass can directly identify the three zones (before, overlapping, after) without needing to re-sort anything.

> 💡 **Building the Intuition**
> 
> Observation 1: Since intervals are already sorted by start time, all intervals ending strictly BEFORE newInterval starts can simply be copied to the result as is (zone 1).  
>   
> Observation 2: Any interval whose start is at or before newInterval's (possibly already-extended) end OVERLAPS it and should be merged in, expanding newInterval's bounds to cover it (zone 2).  
>   
> Observation 3: Once no more intervals overlap the (possibly expanded) newInterval, that merged interval is added to the result, and every remaining interval is copied as is (zone 3), since they all start after it ends.  
>   
> Observation 4: This entire process is a single linear pass through intervals, since each interval is examined and classified into exactly one zone exactly once.

This leads to a single pass: copy intervals ending before newInterval starts; merge all intervals overlapping newInterval, expanding its bounds; append the merged interval; then copy the remaining intervals.

---

## 6. Brute Force Solution

Append newInterval to the existing list, then re-run a full Merge Intervals (sort plus single-pass merge) on the combined list from scratch.

### Step by step algorithm

- Append newInterval to the end of the existing intervals list.
- Sort the entire combined list by start time.
- Run the standard single-pass merge over this newly sorted list.

**python**

```python
def insert_interval_brute(intervals, new_interval):
    combined = intervals + [new_interval]
    combined.sort(key=lambda x: x[0])                # re-sort everything from scratch
    result = []
    for start, end in combined:
        if result and start <= result[-1][1]:
            result[-1][1] = max(result[-1][1], end)
        else:
            result.append([start, end])
    return result
```

**java**

```java
// Conceptually: append newInterval, re-sort the ENTIRE combined list from
// scratch (O(n log n)), then run the standard merge pass. Correct, but
// unnecessary since the original list was already sorted and merged.
```

### Why the code is written this way

- Re-sorting and re-merging the whole list directly reuses the Merge Intervals solution, correct but wasteful.
- This costs O(n log n) due to the full re-sort, ignoring that the original list was already sorted before adding just one new interval.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by the unnecessary re-sort.  
> **Space:** O(n).

**Limitation:** since the original intervals were already sorted, a single O(n) pass (without any sorting) can directly insert and merge the new interval, avoiding the O(n log n) re-sort entirely.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why re-sorting is unnecessary: the existing intervals are already in sorted, merged form; only ONE new interval is being added, so its correct position and overlaps can be found directly in a single linear scan.  
>   
> The three-zone single pass: copy every interval ending strictly before newInterval starts (zone 1, unaffected); then, while the current interval's start is at or before newInterval's (possibly expanding) end, merge it in by expanding newInterval's bounds (zone 2); once this stops, append the merged newInterval, then copy every remaining interval (zone 3, unaffected).  
>   
> Why this correctly reproduces the merged result: each interval is examined exactly once, and its correct treatment (copy or merge) is fully determined by its relationship to the single newInterval, without needing global re-sorting.  
>   
> The core idea: exploit the already-sorted structure with a targeted single pass, avoiding the unnecessary O(n log n) sort.

In a single pass: copy intervals ending before newInterval's start; merge all intervals overlapping newInterval (expanding its bounds); append the merged interval; copy the remaining intervals.

---

## 9. Optimized Solution

### Dry run for intervals = [[1,3],[6,9]], newInterval = [2,5]

| Zone | Action |
|---|---|
| Zone 1 (before) | [1,3] ends at 3, not < newInterval start 2, so does NOT qualify for zone 1 (moves to zone 2 instead) |
| Zone 2 (overlapping) | [1,3] overlaps [2,5] (1<=5), merge: newInterval becomes [1,5] |
| Zone 3 (after) | [6,9] starts after 5, copied as is |

![](../images/insert-interval/1785420957569-976641595.png)

*A single pass through the three zones correctly inserts and merges the new interval*

**python**

```python
def insert_interval(intervals, new_interval):
    result = []
    i, n = 0, len(intervals)
    while i < n and intervals[i][1] < new_interval[0]:      # zone 1: entirely before
        result.append(intervals[i])
        i += 1
    start, end = new_interval
    while i < n and intervals[i][0] <= end:                    # zone 2: overlapping, merge
        start = min(start, intervals[i][0])
        end = max(end, intervals[i][1])
        i += 1
    result.append([start, end])
    while i < n:                                                 # zone 3: entirely after
        result.append(intervals[i])
        i += 1
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static int[][] insertInterval(int[][] intervals, int[] newInterval) {
        List<int[]> result = new ArrayList<>();
        int i = 0, n = intervals.length;
        while (i < n && intervals[i][1] < newInterval[0]) {           // zone 1: entirely before
            result.add(intervals[i++]);
        }
        int start = newInterval[0], end = newInterval[1];
        while (i < n && intervals[i][0] <= end) {                       // zone 2: overlapping, merge
            start = Math.min(start, intervals[i][0]);
            end = Math.max(end, intervals[i][1]);
            i++;
        }
        result.add(new int[]{start, end});
        while (i < n) {                                                  // zone 3: entirely after
            result.add(intervals[i++]);
        }
        return result.toArray(new int[0][]);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> insertInterval(vector<vector<int>>& intervals, vector<int>& newInterval) {
    vector<vector<int>> result;
    int i = 0, n = intervals.size();
    while (i < n && intervals[i][1] < newInterval[0]) {               // zone 1: entirely before
        result.push_back(intervals[i++]);
    }
    int start = newInterval[0], end = newInterval[1];
    while (i < n && intervals[i][0] <= end) {                            // zone 2: overlapping, merge
        start = min(start, intervals[i][0]);
        end = max(end, intervals[i][1]);
        i++;
    }
    result.push_back({start, end});
    while (i < n) {                                                        // zone 3: entirely after
        result.push_back(intervals[i++]);
    }
    return result;
}
```

### Why This Works

Since the input is already sorted and non-overlapping, every interval falls cleanly into exactly one of three zones relative to newInterval: entirely before it (copied unchanged), overlapping it (merged into its expanding bounds), or entirely after it (copied unchanged). Because the intervals are processed strictly in order, this classification never needs to be revisited, so a single linear pass correctly produces the final sorted, merged result.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with no sorting needed.  
> **Space:** O(n) for the result.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Append and re-sort/re-merge | O(n log n) | O(n) | Correct, but wastes the fact that the input was already sorted. |
| Single pass, three zones | O(n) | O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

Insert Interval demonstrates that exploiting an ALREADY sorted input can turn an O(n log n) re-sort-and-merge into a direct O(n) single pass, by explicitly reasoning about the three zones relative to the newly inserted element.

### Common Mistakes

- Using strict "<" instead of "<=" (or vice versa) in the zone-boundary comparisons, mishandling touching intervals.
- Forgetting to keep expanding start and end across MULTIPLE overlapping intervals in zone 2, not just the first one encountered.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| intervals is empty | The result is simply [newInterval]. |
| newInterval does not overlap anything | It is inserted at the correct sorted position without merging with any existing interval. |

### Interview Tips

Explicitly stating "since the input is already sorted, no re-sort is needed, just a single pass through three zones" demonstrates recognizing and exploiting the given structure, a key efficiency insight.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"insert one new item into an already-sorted, already-merged structure"**, think: a single targeted pass exploiting the existing order, avoiding any unnecessary re-sort.

### Interview Follow-up Questions

- How would you support inserting multiple new intervals at once, still exploiting sortedness where possible?
- How would you adapt this to also support DELETING a range from the sorted intervals?

### Pattern Connections

- Merge Intervals, the general case this problem specializes by exploiting the already-sorted input.
- Any "insert one new element into an already-sorted structure" problem, avoiding a full re-sort.

> **Complexity Summary**
> 
> The append-and-re-sort approach costs O(n log n) time; the single-pass three-zone approach costs O(n) time, both using O(n) space.

---

## 12. Final Summary

- **Pattern:** a single targeted pass through three zones (before, overlapping, after), exploiting an already-sorted input.
- **Core Idea:** copy intervals before newInterval unchanged; merge all overlapping intervals into its expanding bounds; copy intervals after unchanged.
- **Time:** O(n log n) for append-and-re-sort, O(n) for the optimized single pass.
- **Space:** O(n) for both.
- **Most Important Observation:** exploiting that the input is already sorted avoids the need for any re-sort when inserting just one new interval.
- **Interview Difficulty:** a well-known interval problem testing whether "already sorted" is recognized and exploited.
- **One line memory trick:** copy before, merge overlapping, copy after, in one pass.

---

# Practice in the code editor

## Problem

You are given an array of non-overlapping intervals intervals where intervals[i] = [start_i, end_i] represent the start and the end of the ith interval and intervals is sorted in ascending order by start_i. You are also given an interval newInterval = [start, end] that represents the start and end of another interval.

Insert newInterval into intervals such that intervals is still sorted in ascending order by start_i and intervals still does not have any overlapping intervals (merge overlapping intervals if necessary).

Return intervals after the insertion.

Notes:
- Intervals are closed, so two intervals that share an endpoint, such as [1,3] and [3,5], overlap and are merged into [1,5].
- newInterval may overlap none, one or many of the existing intervals; all intervals it overlaps are merged with it into one interval.
- intervals may be empty, in which case the answer is just newInterval.
- You don't need to modify intervals in-place. You can make a new array and return it.

Input format: the first line contains an integer n, the number of intervals. Each of the next n lines contains two integers start_i and end_i. The last line contains two integers start and end, the new interval. When n is 0 the first line is followed directly by the new interval.

Output format: print the resulting intervals in ascending order, one per line, each as two integers start and end separated by a space.

## Examples

**Example 1**

```
Input:  intervals = [[1,3],[6,9]], newInterval = [2,5]
Output: [[1,5],[6,9]]
```

[2,5] overlaps [1,3], so they merge into [1,5]. [6,9] does not overlap and stays as it is.
**Example 2**

```
Input:  intervals = [[1,2],[3,5],[6,7],[8,10],[12,16]], newInterval = [4,8]
Output: [[1,2],[3,10],[12,16]]
```

The new interval [4,8] overlaps with [3,5], [6,7] and [8,10], so all four merge into [3,10]. [1,2] and [12,16] stay unchanged.

## Constraints

- `0 <= intervals.length <= 10^4`
- `intervals[i].length == 2`
- `0 <= start_i <= end_i <= 10^5`
- `intervals is sorted by start_i in ascending order`
- `newInterval.length == 2`
- `0 <= start <= end <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Copy intervals ending before newInterval starts unchanged.

</details>

<details><summary>Hint 2</summary>

Merge all intervals overlapping newInterval, expanding its bounds.

</details>

<details><summary>Hint 3</summary>

Append the merged interval, then copy the remaining intervals unchanged.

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
    vector<int> newInterval(2);
    cin >> newInterval[0] >> newInterval[1];

    // Write your solution here.
    // Print each resulting interval as "start end" on its own line.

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
        int[] newInterval = new int[]{sc.nextInt(), sc.nextInt()};

        // Write your solution here.
        // Print each resulting interval as "start end" on its own line.
    }
}

```

**python**

```python
def main():
    n = int(input())
    intervals = [list(map(int, input().split())) for _ in range(n)]
    new_interval = list(map(int, input().split()))

    # Write your solution here.
    # Print each resulting interval as "start end" on its own line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const intervals = [];
for (let i = 0; i < n; i++) intervals.push(data[1 + i].split(/\s+/).map(Number));
const newInterval = data[1 + n].split(/\s+/).map(Number);

// Write your solution here.
// Print each resulting interval as "start end" on its own line.

```

## Sample test cases

**Test 1**

Input:

```
2
1 3
6 9
2 5
```

Expected output:

```
1 5
6 9
```

