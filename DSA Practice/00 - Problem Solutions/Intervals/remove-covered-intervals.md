# Remove Covered Intervals

Difficulty: **Intermediate** · Level 4 · 8 min read · Tags: intervals, sorting, array · Category: Intervals

> Brute force to optimized: checking every pair versus sorting by start (end descending for ties) and tracking a running maximum end in one pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/remove-covered-intervals  
Code editor: https://algorithmxlr8.io/solve-dsa/remove-covered-intervals

## 1. Problem Statement

**Problem Summary:** Given an array of intervals, remove all intervals that are covered by another interval in the list. Interval [a,b] is covered by [c,d] if c <= a and b <= d. Return the number of remaining intervals after removing all covered ones.

![](../images/remove-covered-intervals/1785420567600-544473553.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | intervals, an array of [start, end] pairs |
| Output | The count of intervals remaining after removing all covered ones |
| Goal | Detect coverage efficiently by sorting first, avoiding an O(n squared) pairwise check |
| Constraints | 1 <= intervals.length <= 1000, all intervals distinct |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "One interval fully contains another" | Sort by start ascending (ties broken by end descending), then a single pass tracking the running maximum end |
| Sorting with a specific tie-break rule | The tie-break (end descending) ensures a covering interval is always processed BEFORE the interval(s) it covers, sharing the same start |

---

## 3. Understand the Problem

An interval is covered if some other interval starts no later and ends no earlier. Sorting by start ascending, with ties broken by end DESCENDING, ensures that whenever two intervals share a start, the longer one (which would cover the shorter one) is processed first, letting a running "maximum end seen so far" directly detect coverage.

> **Analogy: Removing Redundant Overlapping Warranty Periods**
> 
> Picture several warranty periods for the same item, some of which are entirely subsumed by longer ones covering the exact same or a wider range. Sorting by start date, and for same-start warranties keeping the longer one processed first, lets a single pass identify and discard every warranty that adds no new coverage beyond what has already been seen.

![](../images/remove-covered-intervals/1785420569441-857986974.png)

*Sorting by start ascending (end descending for ties) lets a running max-end track coverage in one pass*

---

## 4. Understand with Examples

### Example: intervals = [[1,4],[3,6],[2,8]]

Result: 2. [3,6] is covered by [2,8]... wait, sorted: [1,4],[2,8],[3,6]; [1,4] counts (max end 4), [2,8] counts (end 8 > 4, max end 8), [3,6] is covered (end 6 <= 8). Remaining: 2.

---

## 5. How Should We Think?

Before checking every pair of intervals for containment, notice that sorting by start ascending (with a specific tie-break) lets a single running "maximum end" value directly reveal whether each subsequent interval is covered, since anything covered must end no later than something already fully processed.

> 💡 **Building the Intuition**
> 
> Observation 1: If interval B's start is greater than or equal to interval A's start, and B's end is less than or equal to A's end, B is covered by A.  
>   
> Observation 2: Sorting by start ascending groups intervals with the SAME or later start together in a way that a running "maximum end seen so far" (from a previous interval with an equal or smaller start) directly reveals coverage: if the current interval's end is <= this running max, it is covered.  
>   
> Observation 3: For intervals sharing the exact same start, breaking ties by end DESCENDING ensures the LONGER (covering) one is processed first, so the shorter one correctly registers as covered by it.  
>   
> Observation 4: Counting only the intervals whose end STRICTLY EXCEEDS the running maximum end (updating that maximum whenever it does) gives exactly the count of intervals that are NOT covered by anything processed so far.

This leads to sorting by start ascending (end descending for ties), then a single pass counting an interval only if its end exceeds the running maximum end seen so far, updating that maximum as it goes.

---

## 6. Brute Force Solution

Check every pair of intervals directly, marking one as covered if another interval's range fully contains it.

### Step by step algorithm

- For each interval i, check every other interval j.
- If interval j covers interval i (j starts no later and ends no earlier), mark i as covered.
- Count the intervals that are never marked as covered by any other.

**python**

```python
def remove_covered_intervals_brute(intervals):
    n = len(intervals)
    covered = [False] * n
    for i in range(n):
        for j in range(n):                                  # check every OTHER interval
            if i != j and intervals[j][0] <= intervals[i][0] and intervals[i][1] <= intervals[j][1]:
                if intervals[j] != intervals[i]:
                    covered[i] = True
                    break
    return sum(1 for c in covered if not c)
```

**java**

```java
public class Main {
    static int removeCoveredIntervalsBrute(int[][] intervals) {
        int n = intervals.length;
        boolean[] covered = new boolean[n];
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {                       // check every OTHER interval
                if (i != j && intervals[j][0] <= intervals[i][0] && intervals[i][1] <= intervals[j][1]) {
                    covered[i] = true;
                    break;
                }
            }
        }
        int count = 0;
        for (boolean c : covered) if (!c) count++;
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int removeCoveredIntervalsBrute(vector<vector<int>>& intervals) {
    int n = intervals.size();
    vector<bool> covered(n, false);
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {                            // check every OTHER interval
            if (i != j && intervals[j][0] <= intervals[i][0] && intervals[i][1] <= intervals[j][1]) {
                covered[i] = true;
                break;
            }
        }
    }
    int count = 0;
    for (bool c : covered) if (!c) count++;
    return count;
}
```

### Why the code is written this way

- Checking every pair directly implements the coverage definition, correct regardless of order.
- This costs O(n squared), unnecessary once sorting lets a single pass detect coverage in O(n log n) total.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared).  
> **Space:** O(n) for the covered tracking array.

**Limitation:** sorting first (with the right tie-break) lets a single running maximum reveal coverage directly, achieving O(n log n) instead of O(n squared).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every pair is unnecessary: once sorted by start (with the right tie-break), coverage of an interval by an EARLIER-processed one is fully captured by whether its end exceeds the running maximum end seen so far.  
>   
> The critical tie-break: sorting ties (same start) by end DESCENDING ensures the covering (longer) interval is processed before the covered (shorter) one, since both share the exact same start value.  
>   
> The single-pass counting rule: an interval counts as "not covered" only if its end strictly exceeds the running maximum end; if so, update that maximum; otherwise, it is covered by something already processed.  
>   
> The core idea: sort once with a careful tie-break, then a single O(n) pass using a running maximum end to detect and skip covered intervals.

Sort intervals by start ascending, end descending for ties. In a single pass, count an interval only if its end exceeds the running maximum end seen so far, updating that maximum whenever it does.

---

## 9. Optimized Solution

### Dry run for intervals = [[1,4],[3,6],[2,8]] (sorted: [1,4],[2,8],[3,6])

| Interval | Running max end before | end > max? | Action |
|---|---|---|---|
| [1,4] | -infinity | yes | count=1, max=4 |
| [2,8] | 4 | yes (8>4) | count=2, max=8 |
| [3,6] | 8 | no (6<=8) | covered, skip |

![](../images/remove-covered-intervals/1785420572562-483323891.png)

*A single pass with a running maximum end correctly detects and skips covered intervals*

**python**

```python
def remove_covered_intervals(intervals):
    intervals.sort(key=lambda x: (x[0], -x[1]))          # start asc, end desc for ties
    count = 0
    prev_end = float('-inf')
    for start, end in intervals:
        if end > prev_end:                                  # not covered by anything so far
            count += 1
            prev_end = end
    return count
```

**java**

```java
import java.util.*;

public class Main {
    static int removeCoveredIntervals(int[][] intervals) {
        Arrays.sort(intervals, (a, b) -> a[0] != b[0] ? a[0] - b[0] : b[1] - a[1]);   // start asc, end desc
        int count = 0;
        int prevEnd = Integer.MIN_VALUE;
        for (int[] iv : intervals) {
            if (iv[1] > prevEnd) {                              // not covered by anything so far
                count++;
                prevEnd = iv[1];
            }
        }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int removeCoveredIntervals(vector<vector<int>>& intervals) {
    sort(intervals.begin(), intervals.end(), [](vector<int>& a, vector<int>& b) {
        return a[0] != b[0] ? a[0] < b[0] : a[1] > b[1];             // start asc, end desc for ties
    });
    int count = 0;
    int prevEnd = INT_MIN;
    for (auto& iv : intervals) {
        if (iv[1] > prevEnd) {                                          // not covered by anything so far
            count++;
            prevEnd = iv[1];
        }
    }
    return count;
}
```

### Why This Works

Sorting by start ascending guarantees every interval processed later starts no earlier than the running maximum end's originating interval, so if its end does not exceed that running maximum, it must be fully covered by that earlier interval (or one contributing to that maximum). The end-descending tie-break specifically handles same-start intervals correctly, ensuring the longer one is registered first so the shorter, same-start interval is correctly recognized as covered.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by the sort.  
> **Space:** O(1) extra (or O(n) if the sort is not in-place).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every pair | O(n squared) | O(n) | Correct, but slower than necessary. |
| Sort with tie-break, single pass | O(n log n) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Remove Covered Intervals demonstrates how a carefully chosen sort tie-break (end descending, not just start ascending) is what enables a simple single-pass running-maximum technique to correctly detect coverage.

### Common Mistakes

- Forgetting the end-descending tie-break for equal starts, which would incorrectly treat the shorter interval as processed before (and thus not covered by) the longer one.
- Using "<" instead of "<=" (or vice versa) in the coverage check, mishandling exact boundary matches.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Two intervals with identical start and end | The problem guarantees distinct intervals, so this specific case does not arise, but near-identical cases are handled correctly by the tie-break. |
| No interval covers any other | Every interval is counted, returning the full count. |

### Interview Tips

Explicitly explaining WHY the end-descending tie-break is necessary (not just "sort by start") shows precise understanding of the technique's correctness, not just its mechanics.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"remove intervals fully contained in another"**, think: sort by start ascending, end descending for ties, then track a running maximum end in one pass.

### Interview Follow-up Questions

- How would you also report WHICH intervals were removed, not just the count remaining?
- How would this change if coverage were defined with strict inequalities instead of <=?

### Pattern Connections

- Merge Intervals, sharing the "sort by start, single pass" foundation but for a different goal (combining rather than filtering).
- Any "detect full containment among ranges" problem, solvable via a carefully tie-broken sort plus a running extremum.

> **Complexity Summary**
> 
> Checking every pair costs O(n squared) time; sorting with the correct tie-break plus a single pass costs O(n log n) time, both using minimal extra space.

---

## 12. Final Summary

- **Pattern:** sort by start ascending (end descending for ties), then a single pass using a running maximum end to detect coverage.
- **Core Idea:** count an interval only if its end exceeds the running maximum end seen so far, updating that maximum as the pass proceeds.
- **Time:** O(n squared) for checking every pair, O(n log n) for the sort-plus-single-pass approach.
- **Space:** O(n) versus O(1) extra.
- **Most Important Observation:** the end-descending tie-break for equal starts is essential for correctly detecting coverage among same-start intervals.
- **Interview Difficulty:** a well-known interval problem rewarding careful attention to sort tie-breaking.
- **One line memory trick:** sort start asc, end desc; count only if end beats the running max.

---

# Practice in the code editor

## Problem

Given an array intervals where intervals[i] = [l_i, r_i] represent the interval [l_i, r_i), remove all intervals that are covered by another interval in the list.

The interval [a, b) is covered by the interval [c, d) if and only if c <= a and b <= d.

Return the number of remaining intervals.

An interval is removed only when some other interval in the list covers it. Shared endpoints are allowed, so [1, 4) covers both [1, 3) and [2, 4). Intervals that only partly overlap, such as [1, 4) and [3, 6), do not cover each other and both remain. Since all intervals are unique, two intervals can never cover each other. A common approach sorts by start ascending and, for equal starts, by end descending, then counts the intervals whose end is larger than every end seen before.

Input format: the first line contains n, the number of intervals. Each of the next n lines contains two integers l and r for one interval.

Output format: print a single integer, the number of intervals that remain.

## Examples

**Example 1**

```
Input:  intervals = [[1,4],[3,6],[2,8]]
Output: 2
```

Interval [3,6] is covered by [2,8], therefore it is removed. [1,4] is not covered, because [2,8] starts after 1, so 2 intervals remain.
**Example 2**

```
Input:  intervals = [[1,4],[2,3]]
Output: 1
```

[2,3] is covered by [1,4] because 1 <= 2 and 3 <= 4, so only [1,4] remains.

## Constraints

- `1 <= intervals.length <= 1000`
- `intervals[i].length == 2`
- `0 <= l_i < r_i <= 10^5`
- `All the given intervals are unique`

## Hints

<details><summary>Hint 1</summary>

Sort by start ascending; break ties by end descending.

</details>

<details><summary>Hint 2</summary>

Track a running maximum end seen so far.

</details>

<details><summary>Hint 3</summary>

Count an interval only if its end strictly exceeds this running maximum.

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
    // Print the count remaining.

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
        // Print the count remaining.
    }
}

```

**python**

```python
def main():
    n = int(input())
    intervals = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print the count remaining.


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
// Print the count remaining.

```

## Sample test cases

**Test 1**

Input:

```
3
1 4
3 6
2 8
```

Expected output:

```
2
```

