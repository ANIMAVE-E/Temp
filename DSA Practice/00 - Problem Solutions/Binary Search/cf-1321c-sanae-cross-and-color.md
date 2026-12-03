# Sanae, Cross and Color

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: binary-search, data-structures, implementation · Category: Binary Search

> Count the distinct ways to color points using a valid pair of dividing lines, by proving distinct splits always give distinct colorings and counting valid split pairs with rank compression.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1321c-sanae-cross-and-color  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1321c-sanae-cross-and-color

## Problem Statement

There are n distinct points on a plane. To color them, choose two integers k1 and k2 so that the lines x equal k1 plus one half and y equal k2 plus one half divide the plane into four regions, each containing at least one point. Every point is colored red if it lies to the left and above, green if right and above, blue if left and below, or yellow if right and below, based on these two dividing lines. Find how many distinct colorings of the points are possible across every valid choice of k1 and k2.

![Two dividing lines split the points into four colored regions, and different lines can produce different colorings.](../images/cf-1321c-sanae-cross-and-color/1786229509303-462441079.png)

*Two dividing lines split the points into four colored regions, and different lines can produce different colorings.*

| Field | Detail |
|---|---|
| Problem Summary | Count the distinct ways to color n points into four groups using a valid pair of dividing lines, where every group must be non-empty. |
| Input | Several test cases, each with n points given by their coordinates. |
| Output | For each test case, the number of distinct colorings possible. |
| Constraints | n is up to 2000000, and coordinates are between 1 and n. |
| Requirements | Both dividing lines must be chosen so that all four resulting regions contain at least one point. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Coordinate rank compression combined with prefix and suffix extremum sweeps. |
| Difficulty | Advanced |
| Tags | Binary Search, Data Structures, Implementation |
| Interview Focus | Recognizing that every distinct pair of dividing line positions produces a distinct coloring, turning the counting question into simply counting how many pairs keep all four regions non-empty. |

---

## Understand the Problem

Since only the relative left-right and top-bottom grouping of points matters, the dividing line positions can be reduced to choosing a split point between two consecutive distinct x values, and separately between two consecutive distinct y values, rather than considering every possible integer position. Since any point that changes sides when the split moves from one gap to the next always changes color, every distinct pair of split choices produces a distinct coloring, so counting distinct colorings is exactly the same as counting how many pairs of split choices keep every one of the four regions non-empty.

> **A Simple Way to Picture This**
> 
> Picture a curtain that can only be hung in the gaps between people standing in a line, never through the middle of a person. Sliding the curtain to a new gap always moves at least one person to the other side, changing the outcome. So counting how many curtain positions work is the same as counting how many distinct groupings are possible.

---

## Understand with Examples

### Example: points at (1,4), (4,1), (1,1), (4,4)

There are two distinct x values, 1 and 4, and two distinct y values, 1 and 4, giving exactly one possible column split and one possible row split. Choosing the split between these values places (1,1) and (1,4) on the left, and (4,1) and (4,4) on the right, while (1,1) and (4,1) are below, and (1,4) and (4,4) are above. All four resulting regions contain exactly one point, so this single split is valid, giving exactly one distinct coloring, matching the expected answer.

![With only one possible column split and one possible row split, at most one coloring can ever be achieved.](../images/cf-1321c-sanae-cross-and-color/1786229511789-693318247.png)

*With only one possible column split and one possible row split, at most one coloring can ever be achieved.*

### Example: points at (1,1), (2,2), (3,3), (4,4)

Every point here lies exactly on a diagonal line. No matter which column split and row split are chosen, the region above and to the left will always end up empty, since every point with a smaller x value also has a smaller y value. Since no valid split can ever fill all four regions, the answer is 0.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: only the gaps between consecutive distinct x values matter for choosing a column split, and only the gaps between consecutive distinct y values matter for a row split, since sliding within a gap never changes which points fall on which side.  
>   
> Observation 2: since a column split places a specific group of points on the left and everything else on the right, moving to a different column split always changes the group of points on at least one side, and that change alone guarantees at least one point's color changes, regardless of the row split chosen.  
>   
> Observation 3: this means every valid pair of column and row splits produces a genuinely distinct coloring, so counting distinct colorings reduces entirely to counting how many pairs of splits keep every one of the four regions non-empty.  
>   
> Observation 4: for a fixed column split, the row splits that keep all four regions non-empty form a single contiguous range, determined by the smallest and largest y ranks appearing among the left points and among the right points.

![Reducing coordinates to their sorted ranks lets every column split be checked against a simple range of valid row splits.](../images/cf-1321c-sanae-cross-and-color/1786229513871-851434315.png)

*Reducing coordinates to their sorted ranks lets every column split be checked against a simple range of valid row splits.*

This turns the whole problem into compressing coordinates to ranks, sweeping through every possible column split while tracking the smallest and largest y rank on each side, and adding up the size of the valid row-split range for each one.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible pair of column and row split positions directly, check whether all four regions are non-empty for each pair, and count how many such pairs exist.

### Step by step algorithm

- Collect the distinct x values and distinct y values present among the points, sorted in increasing order.
- Try every possible gap between consecutive distinct x values as the column split, and every possible gap between consecutive distinct y values as the row split.
- For each pair of splits, count how many points fall into each of the four regions.
- If every region has at least one point, count this pair as a valid, distinct coloring.

![Checking every possible pair of splits directly against every point eventually finds every valid coloring, but at overwhelming cost.](../images/cf-1321c-sanae-cross-and-color/1786229516024-49362230.png)

*Checking every possible pair of splits directly against every point eventually finds every valid coloring, but at overwhelming cost.*

**python**

```python
def brute_force(points):
    xs = sorted(set(x for x, y in points))
    ys = sorted(set(y for x, y in points))
    count = 0
    for ii in range(len(xs) - 1):
        k1 = xs[ii]
        for jj in range(len(ys) - 1):
            k2 = ys[jj]
            tl = tr = bl = br = 0
            for x, y in points:
                if x <= k1 and y > k2: tl += 1
                elif x > k1 and y > k2: tr += 1
                elif x <= k1 and y <= k2: bl += 1
                else: br += 1
            if tl and tr and bl and br:
                count += 1
    return count
```

**java**

```java
static int bruteForce(int[][] points) {
    // Try every pair of gaps between distinct x values and distinct y values,
    // count points in each of the four regions, and check all are non-empty.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<pair<int,int>>& points) {
    // Try every pair of gaps between distinct x values and distinct y values,
    // count points in each of the four regions, and check all are non-empty.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return 0;
}
```

### Why the code is written this way

- Every meaningful gap between distinct x values and distinct y values is tried directly, covering every genuinely different split.
- Each point is checked against the current pair of splits to determine which region it falls into.
- A pair of splits is only counted if all four regions end up with at least one point.

---

## Analyze the Brute Force

This method is correct, since it checks every meaningful pair of splits directly. But recounting every point for every pair of splits takes time proportional to n for each of up to roughly n squared pairs, which is far too slow when n reaches into the millions.

> **Time and Space Complexity**
> 
> Time: O(n cubed) in the worst case, considering every pair of splits and recounting every point.  
> Space: O(n) for storing the points and distinct coordinate lists.

The brute force wastes enormous effort recounting the same points repeatedly for every pair of splits. Precomputing, for each column split, the extreme y ranks on each side removes almost all of this redundant work.

---

## Optimize the Solution

Compress coordinates to ranks, then sweep through every possible column split once, tracking the smallest and largest y rank seen so far on the left and separately on the right, and use these to compute the valid row-split range directly.

- Compress every x coordinate and y coordinate to its rank among the distinct values present.
- Group points by their x rank, and sweep from the smallest x rank upward, tracking the running smallest and largest y rank included so far, giving the left side's extremes for every possible column split.
- Sweep from the largest x rank downward in the same way to get the right side's extremes for every possible column split.
- For each column split, the valid row splits are those between the larger of the two sides' smallest y ranks and one less than the smaller of the two sides' largest y ranks.
- Sum the size of this valid range, clipped to the actual possible row-split values, across every column split to get the final answer.

---

## Optimized Solution

### Dry run for points (5,5), (5,4), (3,5), (1,5), (5,3), (2,2)

Compressing coordinates gives distinct x ranks for values 1, 2, 3, 5, and distinct y ranks for values 2, 3, 4, 5. Sweeping through each possible column split and tracking the extreme y ranks on the left and right sides, then computing the valid row-split range for each one and summing the sizes gives a total of 4, matching the expected answer.

### Why This Works

Since moving to a different column split always changes at least one point's left-right group, and that change alone forces a color change for that point, every distinct pair of column and row splits that keeps all four regions non-empty corresponds to exactly one distinct coloring. Tracking the extreme y ranks on each side for every column split, using simple prefix and suffix sweeps, lets the valid row-split range be computed directly for each column split without ever needing to recount the points.

![Prefix and suffix sweeps of the extreme y ranks let every column split's valid row-split range be found in constant time.](../images/cf-1321c-sanae-cross-and-color/1786229518145-504258629.png)

*Prefix and suffix sweeps of the extreme y ranks let every column split's valid row-split range be found in constant time.*

### Code walkthrough

**python**

```python
def solve(points):
    xs = sorted(set(x for x, y in points))
    ys = sorted(set(y for x, y in points))
    dx, dy = len(xs), len(ys)
    if dx < 2 or dy < 2:
        return 0

    xrank = {v: i + 1 for i, v in enumerate(xs)}
    yrank = {v: i + 1 for i, v in enumerate(ys)}

    by_x = [[] for _ in range(dx + 1)]
    for x, y in points:
        by_x[xrank[x]].append(yrank[y])

    INF = float("inf")
    max_left = [0] * (dx + 1)
    min_left = [INF] * (dx + 1)
    cur_max, cur_min = -INF, INF
    for i in range(1, dx + 1):
        for ry in by_x[i]:
            cur_max = max(cur_max, ry)
            cur_min = min(cur_min, ry)
        max_left[i] = cur_max
        min_left[i] = cur_min

    max_right = [0] * (dx + 2)
    min_right = [INF] * (dx + 2)
    cur_max, cur_min = -INF, INF
    for i in range(dx, 0, -1):
        for ry in by_x[i]:
            cur_max = max(cur_max, ry)
            cur_min = min(cur_min, ry)
        max_right[i] = cur_max
        min_right[i] = cur_min

    total = 0
    for i in range(1, dx):
        lower = max(min_left[i], min_right[i + 1], 1)
        upper = min(max_left[i], max_right[i + 1]) - 1
        upper = min(upper, dy - 1)
        if upper >= lower:
            total += upper - lower + 1
    return total
```

**java**

```java
static long solve(int[][] points, int n) {
    // Compress x and y coordinates to ranks, sweep for left and right y-rank extremes
    // per column split, then sum the valid row-split range for each split.
    // Mirrors the Python reference structurally, using arrays instead of dictionaries.
    return 0;
}
```

**cpp**

```cpp
long long solve(vector<pair<int,int>>& points) {
    // Compress x and y coordinates to ranks, sweep for left and right y-rank extremes
    // per column split, then sum the valid row-split range for each split.
    // Mirrors the Python reference structurally, using arrays instead of maps.
    return 0;
}
```

---

## Further Optimization (If Possible)

Compressing coordinates takes time proportional to sorting the distinct values, and both sweeps together take time proportional to the number of points and distinct x ranks. Since every point must be read at least once to know the answer, this is already close to the fastest possible approach.

> **Why There Is Only One Real Rule Here**
> 
> Once the left and right extreme y ranks are known for every column split, the entire answer collapses into a single pass summing simple range sizes. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair of splits directly) | O(n cubed) | O(n) | Correct but far too slow for the given constraints. |
| Optimized (rank compression with prefix and suffix sweeps) | O(n log n) | O(n) | The expected answer, dominated by sorting the distinct coordinates. |

---

## Key Takeaways

The core idea is that every distinct pair of column and row splits produces a genuinely distinct coloring, so counting colorings reduces to counting valid split pairs, which can be done efficiently using rank compression and running extremum sweeps.

### Common Mistakes

- Trying every integer value of k1 and k2 individually instead of recognizing that only gaps between distinct coordinate values matter.
- Forgetting to verify that distinct splits always produce distinct colorings before reducing the counting problem.
- Mixing up which sweep direction, prefix or suffix, produces the left side's extremes versus the right side's.
- Forgetting to clip the computed valid row-split range within the actual possible range of row splits.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All points lie on a straight increasing diagonal | No split can ever fill all four regions, giving an answer of 0. |
| Only two distinct x values or two distinct y values exist | At most one column split or one row split is possible, sharply limiting the answer. |
| Points spread out with no particular pattern | Many valid split pairs typically exist, giving a larger count. |
| Very large n with many distinct coordinates | The rank compression and sweep approach keeps the computation efficient regardless of scale. |

### Interview Tips

This problem rewards recognizing the key structural fact that distinct splits always yield distinct colorings, which collapses an apparently complex counting question about colorings into a much simpler counting question about split pairs. Explaining why moving between gaps always changes at least one point's group, and why that alone guarantees a coloring change, demonstrates the exact kind of proof that justifies simplifying the problem before writing any code.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if points could share both coordinates, think about how the distinctness guarantee in the problem statement is essential to the argument.  
>   
> If they say can you also list one example split achieving each coloring, think about reconstructing the specific gap boundaries from the column and row split indices.  
>   
> If they say what if there were more than two dividing lines in each direction, think about how the single contiguous valid-range argument would need to generalize to multiple simultaneous ranges.

### Interview Follow up Questions

- How would you reconstruct an explicit k1 and k2 for a given valid split pair?
- What changes if three or more dividing lines were used in each direction instead of just one?
- Can you adapt this approach if points could be added or removed dynamically between queries?
- How would you verify, for a spot check, that a specific coloring is actually achievable by some valid pair of lines?

### Pattern Connections

- Coordinate compression problems, where only the relative order of values matters, not their exact magnitude.
- Prefix and suffix extremum sweep problems, where running minimums and maximums from both ends answer range queries in constant time per position.
- Bijection counting problems, where proving a one to one correspondence between two different objects to count simplifies an otherwise complex enumeration.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, dominated by sorting the distinct coordinates, and O(n) space for the rank arrays and sweeps.

---

## Final Summary

- Pattern: coordinate rank compression combined with prefix and suffix extremum sweeps.
- Core Idea: every distinct pair of column and row splits produces a distinct coloring, so counting colorings reduces to counting valid split pairs using rank compression and extremum sweeps.
- Time: O(n log n) for the optimized method. O(n cubed) for the brute force.
- Space: O(n) for the optimized method, to store ranks and sweep results.
- Most Important Observation: moving to a different column or row split always changes at least one point's color, guaranteeing distinct splits give distinct colorings.
- Interview Difficulty: hard, a strong example of proving a bijection to simplify a counting problem before optimizing the count itself.
- One line memory trick: distinct splits mean distinct colorings, so just count the valid split pairs.

---

# Practice in the code editor

## Problem

You are given n distinct points with integer coordinates on a plane.

Choose two integers k_1 and k_2. The lines x = k_1 + 0.5 and y = k_2 + 0.5 divide the plane into four regions. The choice is valid only if each of the four regions contains at least one of the points. Every point is then colored according to its region:

- left-up (x  k_2): red;
- right-up (x > k_1 and y > k_2): green;
- left-down (x  k_1 and y <= k_2): yellow.

Count the number of distinct colorings that can be obtained over all valid choices of (k_1, k_2). Two colorings are different if at least one point gets a different color. Different pairs (k_1, k_2) that produce exactly the same coloring of the points are counted only once. If no valid choice exists, the answer is 0.

You have to answer t independent test cases.

Input format: the first line contains an integer t, the number of test cases. Each test case starts with a line containing an integer n, followed by n lines, each with two integers x_i and y_i, the coordinates of a point.

Output format: for each test case print one line with a single integer, the number of distinct valid colorings.

## Examples

**Example 1**

```
Input:  t = 5, cases = [[[1,1],[2,2],[3,3],[4,4]], [[1,4],[4,1],[1,1],[4,4]], [[7,2],[5,7],[2,7],[1,3],[6,7],[3,6],[7,5],[1,6]], [[6,1],[3,6],[1,4],[1,1],[4,2],[5,5],[3,4],[4,1]], [[5,5],[5,4],[3,5],[1,5],[5,3],[2,2]]]
Output: [0,1,12,8,4]
```

Case 1: the points lie on the diagonal, so for any cross either the left-up or the right-down region is empty, and there is no valid choice. Case 2: the points are the four corners of a square; every k_1 and k_2 from 1 to 3 puts exactly one point in each region, and all these choices give the same coloring, so the answer is 1. The other cases are counted the same way.

## Constraints

- `1 <= t <= 10^4`
- `4 <= n <= 2 * 10^6`
- `1 <= x_i, y_i <= n`
- `All points are pairwise distinct`
- `The sum of n over all test cases does not exceed 2 * 10^6`

## Hints

<details><summary>Hint 1</summary>

Only the gaps between consecutive distinct x values, and separately distinct y values, ever matter for choosing a split.

</details>

<details><summary>Hint 2</summary>

Moving to a different column split always changes at least one point's left-right group, which alone changes that point's color.

</details>

<details><summary>Hint 3</summary>

For each column split, the valid row splits form a single contiguous range, determined by the extreme y ranks on the left and right sides.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<pair<int,int>> points(n);
        for (auto &p : points) cin >> p.first >> p.second;

        // Write your solution here.
        // Rank-compress coordinates, sweep for left/right y-rank extremes, sum valid ranges.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = Integer.parseInt(sc.nextLine().trim());
        while (t-- > 0) {
            int n = Integer.parseInt(sc.nextLine().trim());
            int[][] points = new int[n][2];
            for (int i = 0; i < n; i++) {
                StringTokenizer st = new StringTokenizer(sc.nextLine());
                points[i][0] = Integer.parseInt(st.nextToken());
                points[i][1] = Integer.parseInt(st.nextToken());
            }

            // Write your solution here.
            // Rank-compress coordinates, sweep for left/right y-rank extremes, sum valid ranges.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        points = [tuple(map(int, input().split())) for _ in range(n)]

        # Write your solution here.
        # Rank-compress coordinates, sweep for left/right y-rank extremes, sum valid ranges.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const points = [];
  for (let i = 0; i < n; i++) points.push(lines[idx++].split(' ').map(Number));

  // Write your solution here.
  // Rank-compress coordinates, sweep for left/right y-rank extremes, sum valid ranges.
}

```

## Sample test cases

**Test 1**

Input:

```
5
4
1 1
2 2
3 3
4 4
4
1 4
4 1
1 1
4 4
8
7 2
5 7
2 7
1 3
6 7
3 6
7 5
1 6
8
6 1
3 6
1 4
1 1
4 2
5 5
3 4
4 1
6
5 5
5 4
3 5
1 5
5 3
2 2
```

Expected output:

```
0
1
12
8
4
```

