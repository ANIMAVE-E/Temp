# Interval List Intersections

Difficulty: **Intermediate** · Level 3 · 8 min read · Tags: intervals, two-pointers, array · Category: Intervals

> Brute force to optimized: checking every pair across two lists versus a two-pointer merge-style sweep exploiting sortedness.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/interval-list-intersections  
Code editor: https://algorithmxlr8.io/solve-dsa/interval-list-intersections

## 1. Problem Statement

**Problem Summary:** Given two lists of closed intervals, firstList and secondList, where each list is pairwise disjoint (no two intervals in the same list overlap) and sorted, return the intersection of these two interval lists: every interval that lies in both lists.

![](../images/interval-list-intersections/1785421050946-566210551.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | firstList, secondList (each internally disjoint and sorted) |
| Output | Every intersecting interval between the two lists, sorted |
| Goal | Find all intersections in O(n+m) using a two-pointer sweep |
| Constraints | 0 <= firstList.length, secondList.length <= 1000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Two sorted, internally disjoint lists" plus "find intersections" | A two-pointer merge-style sweep, one pointer per list |
| Deciding which pointer to advance | Advance the pointer whose current interval ends first, since it cannot intersect anything further ahead |

---

## 3. Understand the Problem

Since both lists are individually sorted and internally non-overlapping, comparing the current interval from each list at a time (using two pointers) is enough to find every intersection: whichever current interval ends first can no longer intersect any LATER interval in the other list, so its pointer should advance.

> **Analogy: Finding Overlapping Time Slots Between Two People's Calendars**
> 
> Picture two people's calendars, each individually free of double-bookings and listed in time order, and wanting every overlapping time slot between them. Walking through both calendars simultaneously with one pointer each, computing the overlap of the current two slots and advancing whichever one finishes first, finds every overlap in a single sweep.

![](../images/interval-list-intersections/1785421053338-205043409.png)

*Two pointers, one per list; record overlaps and advance whichever interval ends first*

---

## 4. Understand with Examples

### Example: firstList = [[0,2],[5,10],[13,23],[24,25]], secondList = [[1,5],[8,12],[15,24],[25,26]]

Result: [[1,2],[5,5],[8,10],[15,23],[24,24],[25,25]], every pairwise overlap between the two lists.

---

## 5. How Should We Think?

Before checking every pair of intervals across both lists, notice that since both lists are individually sorted, a two-pointer sweep (one pointer per list) can find every intersection in a single linear pass, advancing whichever current interval ends first since it can no longer intersect anything further along in the other list.

> 💡 **Building the Intuition**
> 
> Observation 1: The overlap between two intervals [a1,a2] and [b1,b2] is [max(a1,b1), min(a2,b2)], valid only if max(a1,b1) <= min(a2,b2).  
>   
> Observation 2: Since both lists are sorted and internally disjoint, once the current interval from one list ends BEFORE the current interval from the other, it cannot possibly intersect any FUTURE interval from the other list either (since those start even later).  
>   
> Observation 3: This means advancing the pointer whose current interval ends earlier is always safe and never misses a potential intersection.  
>   
> Observation 4: Repeating "compute overlap, advance the earlier-ending pointer" until either list is exhausted correctly finds every intersection in O(n+m) total steps.

This leads to a two-pointer sweep: at each step, compute the overlap between the current intervals from both lists (recording it if valid), then advance whichever pointer's current interval ends first.

---

## 6. Brute Force Solution

Check every pair of intervals across the two lists directly, recording their overlap whenever one exists.

### Step by step algorithm

- For every interval in firstList, compare it against every interval in secondList.
- Compute their overlap as [max(starts), min(ends)]; if valid (start <= end), record it.
- Collect all such valid overlaps across every pair.

**python**

```python
def interval_intersection_brute(first_list, second_list):
    result = []
    for a in first_list:
        for b in second_list:                              # check every pair directly
            lo, hi = max(a[0], b[0]), min(a[1], b[1])
            if lo <= hi:
                result.append([lo, hi])
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static int[][] intervalIntersectionBrute(int[][] firstList, int[][] secondList) {
        List<int[]> result = new ArrayList<>();
        for (int[] a : firstList) {
            for (int[] b : secondList) {                        // check every pair directly
                int lo = Math.max(a[0], b[0]), hi = Math.min(a[1], b[1]);
                if (lo <= hi) result.add(new int[]{lo, hi});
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

vector<vector<int>> intervalIntersectionBrute(vector<vector<int>>& firstList, vector<vector<int>>& secondList) {
    vector<vector<int>> result;
    for (auto& a : firstList) {
        for (auto& b : secondList) {                            // check every pair directly
            int lo = max(a[0], b[0]), hi = min(a[1], b[1]);
            if (lo <= hi) result.push_back({lo, hi});
        }
    }
    return result;
}
```

### Why the code is written this way

- Checking every pair directly implements the overlap definition, correct regardless of order.
- This costs O(n times m), unnecessary once the sorted structure allows a two-pointer approach.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n times m), n and m being the two list lengths.  
> **Space:** O(1) extra beyond the output.

**Limitation:** since both lists are sorted and internally disjoint, a two-pointer sweep finds every intersection in O(n+m) instead of O(n times m).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every pair is unnecessary: since both lists are sorted, once the current interval in one list ends before the current interval in the other, it is impossible for it to intersect anything LATER in the other list either.  
>   
> The two-pointer sweep: maintain one pointer into each list; at each step, compute the overlap of the two current intervals, recording it if valid; then advance whichever pointer's current interval has the SMALLER end value, since it is now guaranteed exhausted for future comparisons.  
>   
> Why this never misses an intersection: the interval NOT advanced still has a chance to overlap with subsequent intervals from the other list, so it correctly remains in play for the next comparison.  
>   
> The core idea: a merge-style two-pointer sweep, exploiting that both lists are sorted and internally non-overlapping.

Maintain pointers i (into firstList) and j (into secondList). At each step, compute the overlap of firstList[i] and secondList[j], recording it if valid. Advance i if firstList[i] ends before secondList[j], otherwise advance j. Repeat until either list is exhausted.

---

## 9. Optimized Solution

### Dry run for firstList = [[0,2],[5,10],[13,23],[24,25]], secondList = [[1,5],[8,12],[15,24],[25,26]] (first few steps)

| i | j | A[i] | B[j] | Overlap | Advance |
|---|---|---|---|---|---|
| 0 | 0 | [0,2] | [1,5] | [1,2] | i (2<5) |
| 1 | 0 | [5,10] | [1,5] | [5,5] | j (5<10... wait 5==5, check ends: A ends 10, B ends 5, advance j) |
| 1 | 1 | [5,10] | [8,12] | [8,10] | i (10<12) |
| ... | ... | ... | ... | ... | ...continues |

![](../images/interval-list-intersections/1785421056767-576862069.png)

*Two pointers sweep both lists once, recording overlaps and advancing the earlier-ending interval*

**python**

```python
def interval_intersection(first_list, second_list):
    result = []
    i, j = 0, 0
    while i < len(first_list) and j < len(second_list):
        lo = max(first_list[i][0], second_list[j][0])
        hi = min(first_list[i][1], second_list[j][1])
        if lo <= hi:
            result.append([lo, hi])                          # valid overlap found
        if first_list[i][1] < second_list[j][1]:               # advance the earlier-ending interval
            i += 1
        else:
            j += 1
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static int[][] intervalIntersection(int[][] firstList, int[][] secondList) {
        List<int[]> result = new ArrayList<>();
        int i = 0, j = 0;
        while (i < firstList.length && j < secondList.length) {
            int lo = Math.max(firstList[i][0], secondList[j][0]);
            int hi = Math.min(firstList[i][1], secondList[j][1]);
            if (lo <= hi) result.add(new int[]{lo, hi});               // valid overlap found
            if (firstList[i][1] < secondList[j][1]) i++;                  // advance earlier-ending interval
            else j++;
        }
        return result.toArray(new int[0][]);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> intervalIntersection(vector<vector<int>>& firstList, vector<vector<int>>& secondList) {
    vector<vector<int>> result;
    int i = 0, j = 0;
    while (i < (int)firstList.size() && j < (int)secondList.size()) {
        int lo = max(firstList[i][0], secondList[j][0]);
        int hi = min(firstList[i][1], secondList[j][1]);
        if (lo <= hi) result.push_back({lo, hi});                          // valid overlap found
        if (firstList[i][1] < secondList[j][1]) i++;                          // advance earlier-ending interval
        else j++;
    }
    return result;
}
```

### Why This Works

Because both lists are individually sorted and internally disjoint, once the current interval from one list ends before the current interval from the other, every subsequent interval in that first list starts even later, meaning it can never overlap the still-active interval from the other list. Advancing that pointer therefore never skips a possible intersection, while the interval that ends later remains available to be compared against upcoming intervals from the other list, guaranteeing every intersection is found exactly once.

> **Time and Space Complexity**
> 
> **Time:** O(n+m), a single combined sweep through both lists.  
> **Space:** O(1) extra beyond the output.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every pair | O(n times m) | O(1) extra | Correct, but slower than necessary. |
| Two-pointer sweep | O(n+m) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Interval List Intersections is a clean example of the two-pointer merge technique applied to interval overlap detection, exploiting that both inputs are already sorted and internally disjoint.

### Common Mistakes

- Advancing BOTH pointers simultaneously instead of only the one whose interval ends earlier, potentially skipping valid intersections.
- Forgetting to check lo <= hi before recording an overlap, which would incorrectly record non-overlapping "negative-length" ranges.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| One list is empty | Returns an empty result immediately. |
| Intervals that touch exactly at a single point | Correctly recorded as a valid (single-point) intersection, since the definition uses closed intervals. |

### Interview Tips

Explicitly justifying WHY advancing the earlier-ending pointer is always safe (it cannot intersect anything further ahead in the other list) demonstrates a precise understanding of the two-pointer technique's correctness.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find intersections between two sorted, internally disjoint interval lists"**, think: two-pointer sweep, advancing whichever current interval ends first.

### Interview Follow-up Questions

- How would you extend this to intersect THREE or more sorted interval lists at once?
- How would this change if the lists were NOT guaranteed internally disjoint?

### Pattern Connections

- Merge Two Sorted Lists, sharing the identical two-pointer merge structure.
- Any "combine or compare two sorted sequences" problem, solvable via a two-pointer sweep.

> **Complexity Summary**
> 
> Checking every pair costs O(n times m) time; the two-pointer sweep costs O(n+m) time, both using O(1) extra space beyond the output.

---

## 12. Final Summary

- **Pattern:** a two-pointer merge-style sweep over two sorted, internally disjoint interval lists.
- **Core Idea:** compute the overlap of the current two intervals; advance the pointer whose interval ends earlier, since it cannot intersect anything further ahead.
- **Time:** O(n times m) for checking every pair, O(n+m) for the two-pointer sweep.
- **Space:** O(1) extra for both, beyond the output.
- **Most Important Observation:** the earlier-ending interval can safely be advanced past, since sortedness guarantees it cannot intersect anything later in the other list.
- **Interview Difficulty:** a clean, well-known two-pointer application to interval problems.
- **One line memory trick:** two pointers; record overlap; advance whichever interval ends first.

---

# Practice in the code editor

## Problem

You are given two lists of closed intervals, firstList and secondList, where firstList[i] = [start_i, end_i] and secondList[j] = [start_j, end_j]. Each list of intervals is pairwise disjoint and in sorted order.

Return the intersection of these two interval lists.

A closed interval [a, b] (with a <= b) denotes the set of real numbers x with a <= x <= b.

The intersection of two closed intervals is a set of real numbers that are either empty or represented as a closed interval. For example, the intersection of [1, 3] and [2, 4] is [2, 3]. Two intervals that only touch at one point intersect in a single point, for example [5, 10] and [1, 5] intersect in [5, 5].

The answer is the list of all nonempty intersections between an interval of firstList and an interval of secondList, in increasing order.

Input format: the first line contains two integers n and m, the lengths of firstList and secondList. Each of the next n lines contains start_i and end_i of firstList, and each of the following m lines contains start_j and end_j of secondList.

Output format: print each intersection on its own line as two integers start and end separated by a space, in increasing order.

## Examples

**Example 1**

```
Input:  firstList = [[0,2],[5,10],[13,23],[24,25]], secondList = [[1,5],[8,12],[15,24],[25,26]]
Output: [[1,2],[5,5],[8,10],[15,23],[24,24],[25,25]]
```

[0,2] and [1,5] give [1,2]. [5,10] meets [1,5] at the single point [5,5] and overlaps [8,12] in [8,10]. [13,23] and [15,24] give [15,23]. [24,25] meets [15,24] in [24,24] and [25,26] in [25,25].

## Constraints

- `0 <= firstList.length, secondList.length <= 1000`
- `firstList.length + secondList.length >= 1`
- `0 <= start_i < end_i <= 10^9`
- `end_i < start_(i+1)`
- `0 <= start_j < end_j <= 10^9`
- `end_j < start_(j+1)`

## Hints

<details><summary>Hint 1</summary>

Use two pointers, one per list.

</details>

<details><summary>Hint 2</summary>

At each step, compute the overlap of the two current intervals.

</details>

<details><summary>Hint 3</summary>

Advance whichever pointer's current interval ends first.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<vector<int>> a(n, vector<int>(2)), b(m, vector<int>(2));
    for (int i = 0; i < n; i++) cin >> a[i][0] >> a[i][1];
    for (int i = 0; i < m; i++) cin >> b[i][0] >> b[i][1];

    // Write your solution here.
    // Print each intersection as "start end" on its own line.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), m = sc.nextInt();
        int[][] a = new int[n][2], b = new int[m][2];
        for (int i = 0; i < n; i++) { a[i][0] = sc.nextInt(); a[i][1] = sc.nextInt(); }
        for (int i = 0; i < m; i++) { b[i][0] = sc.nextInt(); b[i][1] = sc.nextInt(); }

        // Write your solution here.
        // Print each intersection as "start end" on its own line.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    a = [list(map(int, input().split())) for _ in range(n)]
    b = [list(map(int, input().split())) for _ in range(m)]

    # Write your solution here.
    # Print each intersection as "start end" on its own line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = data[0].split(' ').map(Number);
const a = [];
for (let i = 0; i < n; i++) a.push(data[1 + i].split(/\s+/).map(Number));
const b = [];
for (let i = 0; i < m; i++) b.push(data[1 + n + i].split(/\s+/).map(Number));

// Write your solution here.
// Print each intersection as "start end" on its own line.

```

## Sample test cases

**Test 1**

Input:

```
4 4
0 2
5 10
13 23
24 25
1 5
8 12
15 24
25 26
```

Expected output:

```
1 2
5 5
8 10
15 23
24 24
25 25
```

