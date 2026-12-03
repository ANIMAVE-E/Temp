# Find Right Interval

Difficulty: **Intermediate** · Level 4 · 9 min read · Tags: intervals, binary-search, sorting · Category: Intervals

> Brute force to optimized: scanning every interval per query versus pre-sorting starts once and binary searching each query.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-right-interval  
Code editor: https://algorithmxlr8.io/solve-dsa/find-right-interval

## 1. Problem Statement

**Problem Summary:** Given an array of intervals, where intervals[i] = [start_i, end_i], find, for each interval i, the SMALLEST index j (the "right interval") such that start_j is greater than or equal to end_i, and start_j is the minimum such start among all qualifying intervals. Return -1 for interval i if no such interval exists.

![](../images/find-right-interval/1785420463111-582795408.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | intervals, an array of [start, end] pairs with distinct start values |
| Output | For each interval, the index of its "right interval" (closest start at or after its end), or -1 |
| Goal | Answer all queries efficiently by pre-sorting the start values |
| Constraints | 1 <= intervals.length <= 2*10^4, all start values distinct |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Find the smallest start >= a given value," repeated for every interval | Pre-sort all starts once, then binary search each query against this sorted list |
| Need to recover the ORIGINAL index after sorting | Sort (start, original index) pairs together, not just the raw start values |

---

## 3. Understand the Problem

For each interval, the task is to find another interval (by original index) whose start is at least this interval's end, and among all such candidates, the one with the smallest start. This is exactly a "find the ceiling" binary search query, repeated once per interval.

> **Analogy: Finding the Next Available Appointment Slot**
> 
> Picture a set of appointment slots, each with its own start and end time, and for every slot, wanting to know the NEXT slot (by index) that starts at or after this one ends, specifically the one starting as early as possible among all valid candidates. Sorting all start times once lets each of these lookups be answered quickly.

![](../images/find-right-interval/1785420464988-580279138.png)

*Sorting (start, original index) pairs once enables a binary search "ceiling" query for every interval*

---

## 4. Understand with Examples

### Example: intervals = [[3,4],[2,3],[1,2]]

Result: [-1, 0, 1]. Interval 0 ([3,4]) has no interval starting at 4 or later (-1). Interval 1 ([2,3]) matches interval 0 ([3,4], start 3 >= 3). Interval 2 ([1,2]) matches interval 1 ([2,3], start 2 >= 2).

---

## 5. How Should We Think?

Before scanning all other intervals for every query, notice that the query itself ("smallest start >= end_i") is a classic binary search "ceiling" lookup, so pre-sorting all start values ONCE (paired with their original indices) lets every interval's query be answered in O(log n) instead of O(n).

> 💡 **Building the Intuition**
> 
> Observation 1: Since start values are guaranteed distinct, sorting (start, original index) pairs by start gives a clean, well-defined ordering to binary search against.  
>   
> Observation 2: For each interval i, the query "smallest start >= end_i" is a standard binary search for the leftmost position in the sorted starts array whose value is at least end_i.  
>   
> Observation 3: If such a position exists, the paired original index at that position is the answer for interval i; if the binary search exhausts the array without finding one, the answer is -1.  
>   
> Observation 4: Since sorting happens once (O(n log n)) and each of the n queries costs O(log n), the total cost is O(n log n), a significant improvement over checking every pair.

This leads to sorting (start, original index) pairs once, then for each interval, binary searching this sorted list for the smallest start >= that interval's end.

---

## 6. Brute Force Solution

For each interval, scan every other interval directly, tracking the smallest qualifying start and its index.

### Step by step algorithm

- For each interval i, scan every interval j.
- If intervals[j][0] is >= intervals[i][1], track it as a candidate, keeping the one with the smallest start.
- Record the best candidate's index (or -1 if none qualify) as the answer for interval i.

**python**

```python
def find_right_interval_brute(intervals):
    n = len(intervals)
    result = [-1] * n
    for i in range(n):
        best_start = float('inf')
        for j in range(n):                              # scan every OTHER interval
            if intervals[j][0] >= intervals[i][1] and intervals[j][0] < best_start:
                best_start = intervals[j][0]
                result[i] = j
    return result
```

**java**

```java
public class Main {
    static int[] findRightIntervalBrute(int[][] intervals) {
        int n = intervals.length;
        int[] result = new int[n];
        Arrays.fill(result, -1);
        for (int i = 0; i < n; i++) {
            int bestStart = Integer.MAX_VALUE;
            for (int j = 0; j < n; j++) {                     // scan every OTHER interval
                if (intervals[j][0] >= intervals[i][1] && intervals[j][0] < bestStart) {
                    bestStart = intervals[j][0];
                    result[i] = j;
                }
            }
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> findRightIntervalBrute(vector<vector<int>>& intervals) {
    int n = intervals.size();
    vector<int> result(n, -1);
    for (int i = 0; i < n; i++) {
        int bestStart = INT_MAX;
        for (int j = 0; j < n; j++) {                          // scan every OTHER interval
            if (intervals[j][0] >= intervals[i][1] && intervals[j][0] < bestStart) {
                bestStart = intervals[j][0];
                result[i] = j;
            }
        }
    }
    return result;
}
```

### Why the code is written this way

- Scanning every interval for every query directly implements the definition, guaranteed correct.
- This costs O(n squared), unnecessary once the starts are pre-sorted for binary search.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared).  
> **Space:** O(n) for the result array.

**Limitation:** pre-sorting all start values once, then binary searching each query against this sorted list, reduces the total time to O(n log n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why scanning every interval per query is wasteful: the query "find the smallest start >= X" is answerable via binary search if the starts are sorted, avoiding the need to re-scan for every single query.  
>   
> The pre-sort trick: sort (start, original index) pairs by start ONCE, in O(n log n); this sorted list can then be binary searched for EVERY interval's query.  
>   
> Answering each query: for interval i, binary search this sorted list for the leftmost entry with start >= intervals[i][1] (a standard "ceiling" binary search); the paired original index there is the answer, or -1 if none exists.  
>   
> The core idea: sort once, then binary search per query, replacing n separate O(n) scans with n separate O(log n) lookups against one pre-sorted structure.

Sort (start, original index) pairs by start. For each interval, binary search this sorted list for the smallest start >= its end; the paired original index is the answer, or -1 if the search finds nothing.

---

## 9. Optimized Solution

### Dry run for intervals = [[3,4],[2,3],[1,2]]

| Sorted (start, orig index) pairs | Query for interval 0 (end=4) | Query for interval 1 (end=3) | Query for interval 2 (end=2) |
|---|---|---|---|
| (1,2), (2,1), (3,0) | no start >= 4, -1 | smallest start >= 3 is 3 (orig index 0) | smallest start >= 2 is 2 (orig index 1) |

![](../images/find-right-interval/1785420467822-125546568.png)

*Binary search the pre-sorted starts list for each interval's "ceiling" query*

**python**

```python
import bisect

def find_right_interval(intervals):
    n = len(intervals)
    starts = sorted((intervals[i][0], i) for i in range(n))    # sort once
    start_values = [s[0] for s in starts]
    result = [-1] * n
    for i in range(n):
        idx = bisect.bisect_left(start_values, intervals[i][1])   # binary search per query
        if idx < n:
            result[i] = starts[idx][1]
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static int[] findRightInterval(int[][] intervals) {
        int n = intervals.length;
        int[][] starts = new int[n][2];
        for (int i = 0; i < n; i++) starts[i] = new int[]{intervals[i][0], i};
        Arrays.sort(starts, (a, b) -> a[0] - b[0]);                   // sort once
        int[] result = new int[n];
        Arrays.fill(result, -1);
        for (int i = 0; i < n; i++) {
            int end = intervals[i][1];
            int lo = 0, hi = n - 1, ans = -1;
            while (lo <= hi) {                                            // binary search per query
                int mid = (lo + hi) / 2;
                if (starts[mid][0] >= end) { ans = mid; hi = mid - 1; }
                else lo = mid + 1;
            }
            if (ans != -1) result[i] = starts[ans][1];
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> findRightInterval(vector<vector<int>>& intervals) {
    int n = intervals.size();
    vector<pair<int,int>> starts(n);
    for (int i = 0; i < n; i++) starts[i] = {intervals[i][0], i};
    sort(starts.begin(), starts.end());                                // sort once
    vector<int> result(n, -1);
    for (int i = 0; i < n; i++) {
        int end = intervals[i][1];
        int lo = 0, hi = n - 1, ans = -1;
        while (lo <= hi) {                                                // binary search per query
            int mid = (lo + hi) / 2;
            if (starts[mid].first >= end) { ans = mid; hi = mid - 1; }
            else lo = mid + 1;
        }
        if (ans != -1) result[i] = starts[ans].second;
    }
    return result;
}
```

### Why This Works

Sorting (start, original index) pairs once creates a structure that directly supports the "smallest start >= X" query via binary search: the leftmost position where start is at least the queried end value is exactly the ceiling, and its paired original index correctly identifies which interval that corresponds to. Since this sorted structure is built only once and reused for all n queries, the total cost drops from O(n squared) to O(n log n).

> **Time and Space Complexity**
> 
> **Time:** O(n log n), for the sort plus n binary searches.  
> **Space:** O(n) for the sorted starts array and result.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Scan every interval per query | O(n squared) | O(n) | Correct, but too slow for n up to 2*10^4. |
| Pre-sort starts, binary search per query | O(n log n) | O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

Find Right Interval is a strong example of "pre-sort once, binary search many times," turning n independent O(n) lookups into n independent O(log n) lookups against one shared sorted structure.

### Common Mistakes

- Sorting only the raw start values without keeping track of their original indices, losing the ability to report the correct answer index.
- Using a strict ">" instead of ">=" in the binary search comparison, missing exact-match cases.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| An interval whose end exceeds every other interval's start | Correctly returns -1 for that interval. |
| A single interval | Returns -1, since there is no other interval to match against. |

### Interview Tips

Explicitly stating "sort once, binary search per query" and clarifying that indices must be carried along through the sort demonstrates precise understanding of the technique's implementation details.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find the smallest value >= X, repeated for many queries"**, think: sort the candidates once, binary search each query against that sorted structure.

### Interview Follow-up Questions

- How would you handle intervals with non-distinct start values?
- How would you extend this to also find the "left interval" (largest start <= this interval's start) for each interval?

### Pattern Connections

- Any "answer many range/ceiling queries against a fixed set" problem, solvable by sorting once and binary searching per query.
- Meeting Rooms and Merge Intervals, sharing the general theme of sorting intervals to enable efficient comparisons.

> **Complexity Summary**
> 
> Scanning every interval per query costs O(n squared) time; pre-sorting starts once and binary searching per query costs O(n log n) time, both using O(n) space.

---

## 12. Final Summary

- **Pattern:** pre-sort once, then binary search per query, a widely reusable technique for answering many similar range queries efficiently.
- **Core Idea:** sort (start, original index) pairs by start; for each interval, binary search this sorted list for the smallest start >= its end.
- **Time:** O(n squared) for the brute force, O(n log n) for the optimized approach.
- **Space:** O(n) for both.
- **Most Important Observation:** pre-sorting once amortizes the cost across all n queries, turning O(n) per-query scans into O(log n) per-query binary searches.
- **Interview Difficulty:** a clean, well-known application of "sort once, binary search many" beyond a single lookup.
- **One line memory trick:** sort (start, index) pairs once; binary search each interval's end against them.

---

# Practice in the code editor

## Problem

You are given an array of intervals, where intervals[i] = [start_i, end_i] and each start_i is unique.

The right interval for an interval i is an interval j such that start_j >= end_i and start_j is minimized. Note that i may equal j: an interval whose start equals its end is its own right interval if no other interval starts between them.

Return an array of right interval indices for each interval i. If no right interval exists for interval i, then put -1 at index i.

Indices are 0-based and refer to the position of each interval in the input order, not in any sorted order.

Input format: the first line contains n, the number of intervals. Each of the next n lines contains two integers start_i and end_i separated by a space.

Output format: print n integers on one line separated by single spaces. The i-th integer is the index of the right interval of interval i, or -1 if it has none.

## Examples

**Example 1**

```
Input:  intervals = [[3,4],[2,3],[1,2]]
Output: [-1,0,1]
```

There is no right interval for [3,4] because no interval starts at 4 or later. The right interval for [2,3] is [3,4] since start_0 = 3 is the minimum start that is >= end_1 = 3. The right interval for [1,2] is [2,3] since start_1 = 2 is the minimum start that is >= end_2 = 2.
**Example 2**

```
Input:  intervals = [[1,4],[2,3],[3,4]]
Output: [-1,2,-1]
```

There is no right interval for [1,4] and [3,4] because no interval starts at 4 or later. The right interval for [2,3] is [3,4] since start_2 = 3 is the minimum start that is >= end_1 = 3.

## Constraints

- `1 <= intervals.length <= 2 * 10^4`
- `intervals[i].length == 2`
- `-10^6 <= start_i <= end_i <= 10^6`
- `The start point of each interval is unique`

## Hints

<details><summary>Hint 1</summary>

Sort (start, original index) pairs by start value once.

</details>

<details><summary>Hint 2</summary>

For each interval, binary search this sorted list for the smallest start >= its end.

</details>

<details><summary>Hint 3</summary>

The paired original index at that position is the answer, or -1 if none found.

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
    // Print the results, space-separated.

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
        // Print the results, space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    intervals = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print the results, space-separated.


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
// Print the results, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
3
3 4
2 3
1 2
```

Expected output:

```
-1 0 1
```

