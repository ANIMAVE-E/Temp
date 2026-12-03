# Non-overlapping Intervals

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: greedy, intervals, sorting · Category: Intervals

> Brute force to optimized: exploring every subset of intervals to keep versus a greedy that sorts by end time and keeps whatever does not conflict.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/non-overlapping-intervals  
Code editor: https://algorithmxlr8.io/solve-dsa/non-overlapping-intervals

## 1. Problem Statement

**Problem Summary:** Given an array of intervals, return the minimum number of intervals that need to be removed so that the rest of the intervals do not overlap.

![](../images/non-overlapping-intervals/1785402183638-995144362.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | intervals, an array of [start, end] pairs |
| Output | The minimum number of removals needed so no two remaining intervals overlap |
| Goal | Find this without trying every possible subset to remove |
| Constraints | 1 <= intervals.length <= 100000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Only the count of removals matters, not which specific intervals | A greedy strategy: always keep whichever interval leaves the most room for the rest |
| Overlap depends only on start and end times | Sort by END time, a classic interval-scheduling greedy setup |

---

## 3. Understand the Problem

Given a set of intervals, some of which overlap each other, remove the fewest possible intervals so that none of the remaining ones overlap.

> **Analogy: Scheduling the Most Non-Conflicting Meetings**
> 
> Picture a set of proposed meeting times, some conflicting with each other, and needing to cancel the fewest meetings so that every remaining meeting can happen without conflict. Always keeping whichever meeting ends soonest leaves the most room in the schedule for everything that comes after.

![](../images/non-overlapping-intervals/1785402185412-233911155.png)

*Sorting by end time and always keeping the earliest-ending interval maximizes future room*

---

## 4. Understand with Examples

### Example: intervals = [[1,2],[2,3],[3,4],[1,3]]

Removing [1,3] leaves [1,2], [2,3], [3,4], which do not overlap, so 1 removal is enough.

### Example: intervals = [[1,2],[1,2],[1,2]]

All three intervals are identical and fully overlapping; keeping just one and removing the other two needs 2 removals.

---

## 5. How Should We Think?

Before trying every possible subset of intervals to remove, notice this is the classic "activity selection" problem in disguise: maximize the number of KEPT intervals, then the removals are just the leftover count.

> 💡 **Building the Intuition**
> 
> Observation 1: Minimizing removals is the same as maximizing how many intervals are kept without overlapping.  
>   
> Observation 2: Sorting intervals by their END time, and greedily keeping an interval whenever it starts at or after the end of the last kept interval, is the well-known optimal strategy for maximizing non-overlapping intervals.  
>   
> Observation 3: Keeping the interval that ends soonest, among any conflicting group, always leaves at least as much room for future intervals as keeping any other choice.  
>   
> Observation 4: Every interval that fails this "starts late enough" check must be removed, and counting those failures directly gives the minimum removal count.

This leads to sorting by end time, then greedily keeping intervals that do not conflict with whatever was kept most recently, counting every conflicting one as a removal.

---

## 6. Brute Force Solution

Conceptually, try every possible subset of intervals to remove, and find the smallest one whose remaining intervals do not overlap. Practically demonstrated here as checking every pair for overlap and reasoning about removal counts directly, without the greedy end-time ordering.

### Step by step algorithm

- Consider every possible subset of intervals as "kept," from largest to smallest.
- Check whether the kept subset has any overlapping pair.
- The first (largest) subset with no overlaps determines the minimum removal count, intervals.length minus that subset's size.

![](../images/non-overlapping-intervals/1785402186882-498235074.png)

*Brute force flow: try every subset of intervals to keep, check for overlaps*

**python**

```python
def erase_overlap_intervals(intervals):
    n = len(intervals)
    best_kept = 0
    for mask in range(1 << n):                     # every subset of intervals
        kept = [intervals[i] for i in range(n) if mask & (1 << i)]
        kept.sort()
        ok = True
        for i in range(1, len(kept)):
            if kept[i][0] < kept[i - 1][1]:          # overlap found
                ok = False
                break
        if ok:
            best_kept = max(best_kept, len(kept))
    return n - best_kept
```

**java**

```java
public class Main {
    static int eraseOverlapIntervals(int[][] intervals) {
        int n = intervals.length, bestKept = 0;
        for (int mask = 0; mask < (1 << n); mask++) {          // every subset of intervals
            List<int[]> kept = new ArrayList<>();
            for (int i = 0; i < n; i++) if ((mask & (1 << i)) != 0) kept.add(intervals[i]);
            kept.sort((a, b) -> a[0] - b[0]);
            boolean ok = true;
            for (int i = 1; i < kept.size(); i++) {
                if (kept.get(i)[0] < kept.get(i - 1)[1]) { ok = false; break; }   // overlap found
            }
            if (ok) bestKept = Math.max(bestKept, kept.size());
        }
        return n - bestKept;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int eraseOverlapIntervals(vector<vector<int>>& intervals) {
    int n = intervals.size(), bestKept = 0;
    for (int mask = 0; mask < (1 << n); mask++) {              // every subset of intervals
        vector<vector<int>> kept;
        for (int i = 0; i < n; i++) if (mask & (1 << i)) kept.push_back(intervals[i]);
        sort(kept.begin(), kept.end());
        bool ok = true;
        for (size_t i = 1; i < kept.size(); i++) {
            if (kept[i][0] < kept[i - 1][1]) { ok = false; break; }    // overlap found
        }
        if (ok) bestKept = max(bestKept, (int)kept.size());
    }
    return n - bestKept;
}
```

### Why the code is written this way

- Every one of the 2 to the n possible subsets of intervals is examined as a candidate "kept" set.
- This guarantees the true optimum is found, at the cost of exponential time, only feasible for tiny inputs.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2 to the n times n log n), every subset checked, each requiring a sort and overlap scan.  
> **Space:** O(n) per subset.

**Limitation:** completely impractical beyond a handful of intervals; the well-known greedy "sort by end time" strategy achieves the exact same optimum without ever enumerating subsets.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why exploring every subset is unnecessary: this is exactly the classical activity selection problem, maximize non-overlapping intervals kept, which has a well-known greedy optimal strategy.  
>   
> What is the greedy rule: sort intervals by their END time; walk through them, keeping an interval whenever its start is at or after the end of the most recently kept interval, otherwise discarding (removing) it.  
>   
> Why does sorting by END time (not start time) work: keeping the interval that finishes earliest, among any group of conflicting intervals, always leaves the most possible room for intervals that come later.  
>   
> The core idea: sort by end time, greedily keep non-conflicting intervals, and count every discarded one as a removal.

Sort intervals by their end time. Track the end of the most recently kept interval, starting at negative infinity. For each interval in sorted order, if its start is at or after that tracked end, keep it and update the tracked end; otherwise, it conflicts and must be removed, incrementing the removal count.

---

## 9. Optimized Solution

### Dry run for intervals = [[1,2],[2,3],[3,4],[1,3]], sorted by end: [1,2],[2,3],[1,3],[3,4]

| Interval | Start vs tracked end | Action |
|---|---|---|
| [1,2] | 1 >= -infinity | keep; end = 2 |
| [2,3] | 2 >= 2 | keep; end = 3 |
| [1,3] | 1 < 3 | remove (count = 1) |
| [3,4] | 3 >= 3 | keep; end = 4 |

![](../images/non-overlapping-intervals/1785402188383-266080022.png)

*Optimized flow: sort by end time, greedily keep non-conflicting intervals*

**python**

```python
def erase_overlap_intervals(intervals):
    intervals_sorted = sorted(intervals, key=lambda iv: iv[1])   # sort by END time
    count = 0
    end = float('-inf')
    for s, e in intervals_sorted:
        if s >= end:
            end = e                     # keep this interval, update the tracked end
        else:
            count += 1                    # conflicts, must be removed
    return count
```

**java**

```java
import java.util.*;

public class Main {
    static int eraseOverlapIntervals(int[][] intervals) {
        Arrays.sort(intervals, (a, b) -> a[1] - b[1]);   // sort by END time
        int count = 0;
        long end = Long.MIN_VALUE;
        for (int[] iv : intervals) {
            if (iv[0] >= end) {
                end = iv[1];                 // keep this interval, update the tracked end
            } else {
                count++;                       // conflicts, must be removed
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

int eraseOverlapIntervals(vector<vector<int>>& intervals) {
    sort(intervals.begin(), intervals.end(), [](auto& a, auto& b) { return a[1] < b[1]; });  // sort by END time
    int count = 0;
    long long end = LLONG_MIN;
    for (auto& iv : intervals) {
        if (iv[0] >= end) {
            end = iv[1];                       // keep this interval, update the tracked end
        } else {
            count++;                             // conflicts, must be removed
        }
    }
    return count;
}
```

### Why This Works

Sorting by end time and always keeping the interval that finishes soonest is provably optimal for maximizing kept non-overlapping intervals: any other choice among conflicting intervals would end no earlier, leaving no more (and possibly less) room for subsequent intervals. Since removals are exactly the intervals that fail this greedy keep-check, counting them directly gives the true minimum.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by the sort.  
> **Space:** O(1) extra, or O(log n) to O(n) depending on the sort implementation.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every subset) | O(2^n times n log n) | O(n) | Only feasible for tiny inputs, purely illustrative. |
| Optimized (greedy, sort by end time) | O(n log n) | O(1) extra | The expected answer, a classic and provably optimal greedy. |

---

## 11. Key Takeaways

Non-overlapping Intervals is the classic activity selection problem: sorting by end time and greedily keeping non-conflicting intervals maximizes what is kept, and minimizing removals is just the complement of that same greedy process.

### Common Mistakes

- Sorting by START time instead of end time, which does not guarantee the greedy choice is optimal.
- Forgetting that touching endpoints (one interval's end equal to the next's start) do not count as overlapping.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No intervals overlap at all | 0 removals needed. |
| All intervals identical | All but one must be removed. |

### Interview Tips

Explicitly justifying why sorting by END time (not start time) is the detail that makes the greedy provably optimal is the key insight to state clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"why sort by end time and not start time"**, think: keeping whichever interval finishes soonest always leaves the most room for everything after it.

### Interview Follow-up Questions

- How would you adapt this to also return WHICH intervals to remove, not just the count?
- How does this relate to Minimum Number of Arrows to Burst Balloons, a very similar greedy?

### Pattern Connections

- Minimum Number of Arrows to Burst Balloons, the same "sort by end, greedily process" greedy strategy.
- Any classical activity-selection or interval-scheduling greedy problem.

> **Complexity Summary**
> 
> The brute force runs in exponential time; the optimized greedy runs in O(n log n) time, dominated by sorting.

---

## 12. Final Summary

- **Pattern:** classical activity selection, sort by end time, greedily keep non-conflicting intervals.
- **Core Idea:** always keep the interval finishing soonest among any conflicting group, since it leaves the most room for future intervals; count every interval that fails this check as a removal.
- **Time:** exponential for the brute force, O(n log n) for the optimized greedy.
- **Space:** O(n) for the brute force, O(1) extra for the optimized greedy.
- **Most Important Observation:** minimizing removals is the same as maximizing kept intervals, solved optimally by sorting on END time.
- **Interview Difficulty:** a standard, well-known greedy once the end-time sort insight is recognized.
- **One line memory trick:** sort by end time, keep what fits, remove what conflicts.

---

# Practice in the code editor

## Problem

Given an array of intervals intervals where intervals[i] = [starti, endi], return the minimum number of intervals you need to remove to make the rest of the intervals non-overlapping.

Note that intervals which only touch at a point are non-overlapping. For example, [1, 2] and [2, 3] are non-overlapping.

Two intervals overlap when one of them starts strictly before the other one ends. Identical intervals always overlap, so out of several copies of the same interval at most one can be kept. The intervals are not given in any particular order. Equivalently, the answer is n minus the largest number of intervals that can be kept so that no two of them overlap.

Input format: The first line contains an integer n, the number of intervals. Each of the next n lines contains two integers starti and endi.

Output format: Print a single integer: the minimum number of intervals to remove.

## Examples

**Example 1**

```
Input:  intervals = [[1,2],[2,3],[3,4],[1,3]]
Output: 1
```

[1,3] can be removed and the rest of the intervals are non-overlapping: [1,2], [2,3] and [3,4] only touch at their end points.
**Example 2**

```
Input:  intervals = [[1,2],[1,2],[1,2]]
Output: 2
```

You need to remove two [1,2] to make the rest of the intervals non-overlapping.
**Example 3**

```
Input:  intervals = [[1,2],[2,3]]
Output: 0
```

You don't need to remove any of the intervals since they're already non-overlapping.

## Constraints

- `1 <= intervals.length <= 10^5`
- `intervals[i].length == 2`
- `-5 * 10^4 <= starti < endi <= 5 * 10^4`

## Hints

<details><summary>Hint 1</summary>

Sort intervals by their END time, not their start time.

</details>

<details><summary>Hint 2</summary>

Greedily keep an interval whenever its start is at or after the end of the last kept interval.

</details>

<details><summary>Hint 3</summary>

Count every interval that conflicts with the last kept one as a removal.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<pair<int,int>> intervals(n);
    for (auto& iv : intervals) cin >> iv.first >> iv.second;

    // Write your solution here.
    // Print the minimum number of intervals to remove.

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
        // Print the minimum number of intervals to remove.
    }
}

```

**python**

```python
def main():
    n = int(input())
    intervals = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print the minimum number of intervals to remove.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const intervals = [];
for (let i = 1; i <= n; i++) intervals.push(data[i].split(/\s+/).map(Number));

// Write your solution here.
// Print the minimum number of intervals to remove.

```

## Sample test cases

**Test 1**

Input:

```
4
1 2
2 3
3 4
1 3
```

Expected output:

```
1
```
**Test 2**

Input:

```
3
1 2
1 2
1 2
```

Expected output:

```
2
```

