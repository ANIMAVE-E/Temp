# Count Number of Rectangles Containing Each Point

Difficulty: **Intermediate** · Level 2 · 10 min read · Tags: binary-search, sorting, hash-table · Category: Segment Tree

> Brute force to optimized: checking every rectangle per point versus grouping rectangles by height (a small fixed range) and binary searching lengths within each group.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/count-number-of-rectangles-containing-each-point  
Code editor: https://algorithmxlr8.io/solve-dsa/count-number-of-rectangles-containing-each-point

## 1. Problem Statement

**Problem Summary:** Given a list of axis-aligned rectangles, each with its bottom-left corner at the origin and described by [length, height], and a list of query points, return, for each point, how many of the rectangles contain it (a point is contained if it lies within or on the boundary of a rectangle).

![](../images/count-number-of-rectangles-containing-each-point/1785408595461-761046762.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | rectangles (each [length, height], from the origin), points (each [x, y]) |
| Output | For each point, the count of rectangles containing it |
| Goal | Answer each query efficiently, using the small height range as a key structural fact |
| Constraints | 1 <= rectangles.length, points.length <= 100000; 1 <= height <= 100 (a small, fixed range) |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Every rectangle starts at the origin | A point (x, y) is contained exactly when some rectangle has length at least x AND height at least y |
| The height range is small and fixed (1 to 100) | Group rectangles by height, and binary search within each height group for widths at least x |

---

## 3. Understand the Problem

Since every rectangle starts at the origin, a point (x, y) is contained in a rectangle [length, height] exactly when length is at least x and height is at least y. For every query point, count how many rectangles satisfy both conditions.

> **Analogy: Counting How Many Overlapping Origin-Anchored Frames Cover a Point**
> 
> Picture several rectangular frames, all anchored at the same corner (the origin), of varying width and height, and needing to count, for many query points, how many of these frames extend far enough in both directions to cover each point.

![](../images/count-number-of-rectangles-containing-each-point/1785408597197-530046629.png)

*Group rectangles by height (a small, fixed range); binary search widths within each group*

---

## 4. Understand with Examples

### Example: rectangles = [[1,2],[2,3],[2,5]], points = [[2,1],[1,4]]

Point (2,1) is contained in rectangles [2,3] and [2,5] (2 rectangles); point (1,4) is contained only in [2,5] (1 rectangle). Result: [2, 1].

---

## 5. How Should We Think?

Before checking every rectangle against every point directly, notice that the height range is small and fixed, letting rectangles be grouped by height, with widths searched efficiently within each group.

> 💡 **Building the Intuition**
> 
> Observation 1: A point (x, y) is contained in rectangle [length, height] exactly when length is at least x and height is at least y, since both start at the origin.  
>   
> Observation 2: Grouping rectangles by their height, and sorting each group's lengths, lets "how many rectangles of THIS height have length at least x" be answered with a single binary search.  
>   
> Observation 3: For a query point (x, y), the answer is the sum, over every height from y up to the maximum possible height (100), of how many rectangles at that height have length at least x.  
>   
> Observation 4: Since the height range is small and fixed (at most 100), this sum runs in a small, bounded number of steps, each an O(log n) binary search.

This leads to grouping rectangles by height, sorting lengths within each group, and answering each query by summing binary-search counts across every height at least the point's y-coordinate.

---

## 6. Brute Force Solution

For every query point, check every rectangle directly for containment.

### Step by step algorithm

- For every point (x, y), scan every rectangle [length, height].
- Count the rectangle if length is at least x and height is at least y.
- Record the total count for that point.

**python**

```python
def count_rectangles(rectangles, points):
    result = []
    for x, y in points:
        count = 0
        for length, height in rectangles:            # check every rectangle directly
            if length >= x and height >= y:
                count += 1
        result.append(count)
    return result
```

**java**

```java
public class Main {
    static int[] countRectangles(int[][] rectangles, int[][] points) {
        int[] result = new int[points.length];
        for (int p = 0; p < points.length; p++) {
            int x = points[p][0], y = points[p][1];
            int count = 0;
            for (int[] rect : rectangles) {                // check every rectangle directly
                if (rect[0] >= x && rect[1] >= y) count++;
            }
            result[p] = count;
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> countRectangles(vector<vector<int>>& rectangles, vector<vector<int>>& points) {
    vector<int> result;
    for (auto& pt : points) {
        int x = pt[0], y = pt[1], count = 0;
        for (auto& rect : rectangles) {                    // check every rectangle directly
            if (rect[0] >= x && rect[1] >= y) count++;
        }
        result.push_back(count);
    }
    return result;
}
```

### Why the code is written this way

- Every rectangle is checked directly against every point, with no precomputation or grouping.
- With both rectangles and points up to 100000, this repeats a huge number of redundant comparisons.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(rectangles.length times points.length).  
> **Space:** O(1) extra beyond the result.

**Limitation:** with both counts up to 100000, this is up to 10 billion comparisons, far too slow; the small, fixed height range should be exploited instead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every rectangle per point is wasteful: the height range is small and fixed (1 to 100), so rectangles can be grouped by height once, and within each group, lengths can be searched efficiently.  
>   
> How to answer a query using this grouping: for a point (x, y), sum, over every height h from y to 100, how many rectangles at height h have length at least x, found via binary search in each height's sorted length list.  
>   
> The core idea: group rectangles by height and sort each group's lengths once; for each query, loop over the small range of relevant heights, binary searching within each.

Group rectangles by height, sorting each group's lengths. For each query point (x, y), loop over every height from y up to the maximum possible height, and for each height present, binary search its sorted length list for how many lengths are at least x, summing these counts.

---

## 9. Optimized Solution

### Dry run for point (2,1), rectangles = [[1,2],[2,3],[2,5]]

| Height group | Sorted lengths | Count with length >= 2 |
|---|---|---|
| height 2 | [1] | 0 |
| height 3 | [2] | 1 |
| height 5 | [2] | 1 |
| Total | - | 2 |

![](../images/count-number-of-rectangles-containing-each-point/1785408600003-430617077.png)

*Optimized flow: group by height, binary search lengths within each relevant height*

**python**

```python
from bisect import bisect_left

def count_rectangles(rectangles, points):
    by_height = {}
    for length, height in rectangles:
        by_height.setdefault(height, []).append(length)
    for arr in by_height.values():
        arr.sort()                                   # sort once per height group

    result = []
    for x, y in points:
        count = 0
        for h in range(y, 101):                       # small, fixed height range
            if h in by_height:
                arr = by_height[h]
                idx = bisect_left(arr, x)               # binary search for length >= x
                count += len(arr) - idx
        result.append(count)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static int[] countRectangles(int[][] rectangles, int[][] points) {
        Map<Integer, List<Integer>> byHeight = new HashMap<>();
        for (int[] rect : rectangles) {
            byHeight.computeIfAbsent(rect[1], k -> new ArrayList<>()).add(rect[0]);
        }
        for (List<Integer> list : byHeight.values()) Collections.sort(list);  // sort once per height group

        int[] result = new int[points.length];
        for (int p = 0; p < points.length; p++) {
            int x = points[p][0], y = points[p][1], count = 0;
            for (int h = y; h <= 100; h++) {                    // small, fixed height range
                List<Integer> arr = byHeight.get(h);
                if (arr != null) {
                    int idx = Collections.binarySearch(arr, x);
                    if (idx < 0) idx = -idx - 1;
                    count += arr.size() - idx;                    // binary search for length >= x
                }
            }
            result[p] = count;
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> countRectangles(vector<vector<int>>& rectangles, vector<vector<int>>& points) {
    unordered_map<int, vector<int>> byHeight;
    for (auto& rect : rectangles) byHeight[rect[1]].push_back(rect[0]);
    for (auto& [h, arr] : byHeight) sort(arr.begin(), arr.end());    // sort once per height group

    vector<int> result;
    for (auto& pt : points) {
        int x = pt[0], y = pt[1], count = 0;
        for (int h = y; h <= 100; h++) {                              // small, fixed height range
            auto it = byHeight.find(h);
            if (it != byHeight.end()) {
                auto& arr = it->second;
                int idx = lower_bound(arr.begin(), arr.end(), x) - arr.begin();  // binary search for length >= x
                count += arr.size() - idx;
            }
        }
        result.push_back(count);
    }
    return result;
}
```

### Why This Works

Grouping rectangles by height means every rectangle at a given height with length at least x is exactly what a binary search on that height's sorted length list finds directly. Since a point's y-coordinate only ever needs heights at least y considered, and the height range is capped at 100, looping over that small range and binary searching each relevant group answers every query with far less work than checking every rectangle individually.

> **Time and Space Complexity**
> 
> **Time:** O(n log n) to group and sort once, then O(100 times log n) per query.  
> **Space:** O(n) for the grouped structure.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every rectangle per point) | O(rectangles times points) | O(1) extra | Correct, but far too slow for the given constraints. |
| Optimized (group by height, binary search lengths) | O(n log n) plus O(100 log n) per query | O(n) | The expected answer, exploiting the small fixed height range. |

---

## 11. Key Takeaways

This problem shows how a small, fixed constraint (height capped at 100) can be exploited directly: group by that bounded dimension, and binary search the other, unbounded dimension within each group.

### Common Mistakes

- Forgetting that "contains" is inclusive of the boundary (length or height exactly equal to the point's coordinate still counts).
- Looping over the full possible length range instead of the small height range, missing the key optimization opportunity.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A point with y greater than every rectangle's height | The count is 0 for that point. |
| Multiple rectangles with the same height and length | Each counts separately toward the total. |

### Interview Tips

Explicitly noting the small, fixed height range (1 to 100) as the key structural fact enabling this optimization shows attention to the problem's specific constraints, not just its general shape.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the height is capped at a small number"**, think: group by height, and binary search the other dimension within each group.

### Interview Follow-up Questions

- How would this change if BOTH dimensions had a large, unbounded range?
- How would you support adding new rectangles between queries?

### Pattern Connections

- Any problem exploiting a small, fixed constraint on one dimension to group and search efficiently within it.

> **Complexity Summary**
> 
> The brute force runs in O(rectangles times points) time. The optimized grouped binary-search approach runs in O(n log n) to prepare, plus O(100 log n) per query.

---

## 12. Final Summary

- **Pattern:** group by a small, fixed dimension (height); binary search the other, unbounded dimension (length) within each group.
- **Core Idea:** a point is contained exactly when some rectangle has length and height both at least the point's coordinates; sum binary-search counts across the small range of relevant heights.
- **Time:** O(rectangles times points) for the brute force, O(n log n) plus O(100 log n) per query for the optimized approach.
- **Space:** O(1) extra for the brute force, O(n) for the optimized approach.
- **Most Important Observation:** the small, fixed height range (1 to 100) is the key constraint that enables grouping and efficient searching.
- **Interview Difficulty:** a clean example of exploiting a specific numeric constraint rather than treating both dimensions symmetrically.
- **One line memory trick:** group by height (small range), binary search length within each group.

---

# Practice in the code editor

## Problem

You are given a 2D integer array rectangles where rectangles[i] = [l_i, h_i] indicates that the i-th rectangle has a length of l_i and a height of h_i. You are also given a 2D integer array points where points[j] = [x_j, y_j] is a point with coordinates (x_j, y_j).

The i-th rectangle has its bottom-left corner point at the coordinates (0, 0) and its top-right corner point at (l_i, h_i).

Return an integer array count of length points.length where count[j] is the number of rectangles that contain the j-th point.

The i-th rectangle contains the j-th point if 0 <= x_j <= l_i and 0 <= y_j <= h_i. Note that points that lie on the edges of a rectangle are also considered to be contained by that rectangle.

Input format: the first line contains two integers r and p, the number of rectangles and the number of points. Each of the next r lines contains "l h" for one rectangle. Each of the next p lines contains "x y" for one point.

Output format: print p integers separated by spaces on one line, where the j-th integer is the number of rectangles containing the j-th point.

## Examples

**Example 1**

```
Input:  rectangles = [[1,2],[2,3],[2,5]], points = [[2,1],[1,4]]
Output: [2,1]
```

The first rectangle contains no points. The second rectangle contains only the point (2, 1). The third rectangle contains the points (2, 1) and (1, 4). The number of rectangles that contain the point (2, 1) is 2. The number of rectangles that contain the point (1, 4) is 1. Therefore, we return [2, 1].

## Constraints

- `1 <= rectangles.length, points.length <= 5 * 10^4`
- `rectangles[i].length == points[j].length == 2`
- `1 <= l_i, x_j <= 10^9`
- `1 <= h_i, y_j <= 100`
- `All the rectangles are unique.`
- `All the points are unique.`

## Hints

<details><summary>Hint 1</summary>

A point (x,y) is contained exactly when some rectangle has length >= x and height >= y.

</details>

<details><summary>Hint 2</summary>

Group rectangles by height (the range is small, 1 to 100), sorting lengths within each group.

</details>

<details><summary>Hint 3</summary>

For each query, sum binary-search counts of lengths >= x across every height >= the point's y.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, q;
    cin >> n >> q;
    vector<pair<int,int>> rectangles(n);
    for (auto& r : rectangles) cin >> r.first >> r.second;
    vector<pair<int,int>> points(q);
    for (auto& pt : points) cin >> pt.first >> pt.second;

    // Write your solution here.
    // Print the count for each point, space-separated on one line.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), q = sc.nextInt();
        int[][] rectangles = new int[n][2];
        for (int i = 0; i < n; i++) { rectangles[i][0] = sc.nextInt(); rectangles[i][1] = sc.nextInt(); }
        int[][] points = new int[q][2];
        for (int i = 0; i < q; i++) { points[i][0] = sc.nextInt(); points[i][1] = sc.nextInt(); }

        // Write your solution here.
        // Print the count for each point, space-separated on one line.
    }
}

```

**python**

```python
def main():
    n, q = map(int, input().split())
    rectangles = [list(map(int, input().split())) for _ in range(n)]
    points = [list(map(int, input().split())) for _ in range(q)]

    # Write your solution here.
    # Print the count for each point, space-separated on one line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, q] = data[idx++].split(/\s+/).map(Number);
const rectangles = [];
for (let i = 0; i < n; i++) rectangles.push(data[idx++].split(/\s+/).map(Number));
const points = [];
for (let i = 0; i < q; i++) points.push(data[idx++].split(/\s+/).map(Number));

// Write your solution here.
// Print the count for each point, space-separated on one line.

```

## Sample test cases

**Test 1**

Input:

```
3 2
1 2
2 3
2 5
2 1
1 4
```

Expected output:

```
2 1
```

