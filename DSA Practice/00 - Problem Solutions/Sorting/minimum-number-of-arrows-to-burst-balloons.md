# Minimum Number of Arrows to Burst Balloons

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: Sorting, Greedy, Intervals · Category: Sorting

> Find the minimum arrows needed to burst all overlapping balloon intervals, using a greedy sort-by-end strategy.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-number-of-arrows-to-burst-balloons  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-number-of-arrows-to-burst-balloons

## 1. Problem Statement

Balloons are represented as intervals points[i] = [xstart, xend]. An arrow shot at position x bursts every balloon whose interval contains x. Return the minimum number of arrows needed to burst all balloons.

![](../images/minimum-number-of-arrows-to-burst-balloons/1785092756250-859152261.png)

*Sorting by end coordinate lets a single greedy arrow burst every balloon it can, before moving to the next.*

| Field | Details |
|---|---|
| Input | points[][] (each [xstart, xend], intervals may overlap) |
| Arrow rule | One arrow at position x bursts every balloon with xstart <= x <= xend |
| Output | Minimum number of arrows to burst every balloon |

---

## 2. Pattern Detection

This is a classic interval-scheduling greedy problem: sort by END coordinate, and greedily place each arrow at the earliest possible ending point among still-unburst balloons, since that maximizes how many OTHER overlapping balloons it can also burst.

> 💡 **Connection**
> 
> This "sort by end, greedily pick the earliest-ending compatible choice" technique is the same one behind classic activity-selection and interval-scheduling problems.

---

## 3. Understand the Problem

Picture a row of overlapping balloon ranges along a number line. Shooting an arrow at the END of the earliest-ending balloon guarantees it bursts that balloon, and also bursts every OTHER balloon whose range still overlaps that exact point, since their ranges must extend at least that far (having not yet ended) and start at or before it (since they overlap).

![](../images/minimum-number-of-arrows-to-burst-balloons/1785092759334-566054222.png)

*An arrow at the earliest end point bursts every balloon still overlapping there.*

- Sort balloons by their end coordinate.
- Shoot an arrow at the end of the first (earliest-ending) unburst balloon.
- Skip every subsequent balloon whose start is at or before that arrow position, since they are already burst; the next balloon whose start is AFTER the arrow position needs a new arrow.

---

## 4. Understand with Examples

points = [[10,16],[2,8],[1,6],[7,12]]. Sorted by end: [1,6], [2,8], [7,12], [10,16].

| Balloon | Arrow position so far | Action |
|---|---|---|
| [1,6] | none | shoot arrow at 6, arrowPos = 6 |
| [2,8] | 6 | start 2 <= 6, already burst |
| [7,12] | 6 | start 7 > 6, shoot new arrow at 12, arrowPos = 12 |
| [10,16] | 12 | start 10 <= 12, already burst |

> **Answer**
> 
> Only 2 arrows are needed (at positions 6 and 12), matching the expected output. The first arrow bursts both [1,6] and [2,8]; the second bursts both [7,12] and [10,16].

---

## 5. How Should We Think?

A brute-force approach could try shooting an arrow at each unburst balloon's end, marking every other overlapping balloon as burst, and repeating until all are burst, scanning the full list each time. This is correct but checks every pair of balloons.

Sorting by end coordinate lets a single linear pass make the greedy choice directly: since balloons are processed in order of increasing end, the current arrow position (the end of the first unburst balloon in this order) is guaranteed to be the best possible choice, maximizing how many later balloons it can also burst before a new arrow is ever needed.

---

## 6. Brute Force Solution

For each still-unburst balloon in original order, shoot an arrow at its end coordinate and mark every overlapping balloon (checked against all others) as burst.

**python**

```python
def find_min_arrow_shots(points):
    if not points:
        return 0

    n = len(points)
    burst = [False] * n
    arrows = 0

    for i in range(n):
        if burst[i]:
            continue
        arrows += 1
        arrow_pos = points[i][1]
        for j in range(n):
            if not burst[j] and points[j][0] <= arrow_pos <= points[j][1]:
                burst[j] = True

    return arrows


if __name__ == "__main__":
    print(find_min_arrow_shots([[10, 16], [2, 8], [1, 6], [7, 12]]))
    print(find_min_arrow_shots([[1, 2], [3, 4], [5, 6], [7, 8]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int findMinArrowShots(int[][] points) {
        int n = points.length;
        if (n == 0) return 0;

        boolean[] burst = new boolean[n];
        int arrows = 0;

        for (int i = 0; i < n; i++) {
            if (burst[i]) continue;
            arrows++;
            int arrowPos = points[i][1];
            for (int j = 0; j < n; j++) {
                if (!burst[j] && points[j][0] <= arrowPos && arrowPos <= points[j][1]) {
                    burst[j] = true;
                }
            }
        }
        return arrows;
    }

    public static void main(String[] args) {
        System.out.println(findMinArrowShots(new int[][]{{10, 16}, {2, 8}, {1, 6}, {7, 12}}));
        System.out.println(findMinArrowShots(new int[][]{{1, 2}, {3, 4}, {5, 6}, {7, 8}}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findMinArrowShots(vector<vector<int>>& points) {
    int n = points.size();
    if (n == 0) return 0;

    vector<bool> burst(n, false);
    int arrows = 0;

    for (int i = 0; i < n; i++) {
        if (burst[i]) continue;
        arrows++;
        int arrowPos = points[i][1];
        for (int j = 0; j < n; j++) {
            if (!burst[j] && points[j][0] <= arrowPos && arrowPos <= points[j][1]) {
                burst[j] = true;
            }
        }
    }
    return arrows;
}

int main() {
    vector<vector<int>> points1 = {{10, 16}, {2, 8}, {1, 6}, {7, 12}};
    cout << findMinArrowShots(points1) << endl;
    vector<vector<int>> points2 = {{1, 2}, {3, 4}, {5, 6}, {7, 8}};
    cout << findMinArrowShots(points2) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n^2) | Each arrow shot potentially rescans all n balloons |
| Space | O(n) | The burst-tracking array |

> **Bottleneck**
> 
> Rescanning all balloons for every arrow is unnecessary once sorting by end coordinate lets a single linear pass make the correct greedy decision at each step.

---

## 8. Optimize the Solution

Sort balloons by end coordinate. Track the current arrow position, initialized to the first balloon's end. Walk through the remaining balloons in order; if a balloon's start exceeds the current arrow position, it is not burst yet, so shoot a new arrow at its end and update the arrow position.

- Sort by end coordinate, O(n log n).
- Initialize arrows = 1, arrowPos = first balloon's end.
- For each subsequent balloon, if its start exceeds arrowPos, increment arrows and update arrowPos to its end.

---

## 9. Optimized Solution

**python**

```python
def find_min_arrow_shots(points):
    if not points:
        return 0

    sorted_points = sorted(points, key=lambda p: p[1])
    arrows = 1
    arrow_pos = sorted_points[0][1]

    for start, end in sorted_points[1:]:
        if start > arrow_pos:
            arrows += 1
            arrow_pos = end

    return arrows


if __name__ == "__main__":
    print(find_min_arrow_shots([[10, 16], [2, 8], [1, 6], [7, 12]]))
    print(find_min_arrow_shots([[1, 2], [3, 4], [5, 6], [7, 8]]))
```

**java**

```java
import java.util.*;

public class Main {
    static int findMinArrowShots(int[][] points) {
        if (points.length == 0) return 0;

        int[][] sorted = points.clone();
        Arrays.sort(sorted, (a, b) -> Integer.compare(a[1], b[1]));

        int arrows = 1;
        long arrowPos = sorted[0][1];

        for (int i = 1; i < sorted.length; i++) {
            if (sorted[i][0] > arrowPos) {
                arrows++;
                arrowPos = sorted[i][1];
            }
        }
        return arrows;
    }

    public static void main(String[] args) {
        System.out.println(findMinArrowShots(new int[][]{{10, 16}, {2, 8}, {1, 6}, {7, 12}}));
        System.out.println(findMinArrowShots(new int[][]{{1, 2}, {3, 4}, {5, 6}, {7, 8}}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findMinArrowShots(vector<vector<int>>& points) {
    if (points.empty()) return 0;

    vector<vector<int>> sorted = points;
    sort(sorted.begin(), sorted.end(), [](const vector<int>& a, const vector<int>& b) {
        return a[1] < b[1];
    });

    int arrows = 1;
    long long arrowPos = sorted[0][1];

    for (int i = 1; i < (int)sorted.size(); i++) {
        if (sorted[i][0] > arrowPos) {
            arrows++;
            arrowPos = sorted[i][1];
        }
    }
    return arrows;
}

int main() {
    vector<vector<int>> points1 = {{10, 16}, {2, 8}, {1, 6}, {7, 12}};
    cout << findMinArrowShots(points1) << endl;
    vector<vector<int>> points2 = {{1, 2}, {3, 4}, {5, 6}, {7, 8}};
    cout << findMinArrowShots(points2) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, rescan on each arrow | O(n^2) | O(n) |
| Optimized, sort by end + greedy sweep | O(n log n) | O(n) |

---

## 11. Key Takeaways

- "Minimum points to cover all overlapping intervals" is solved by sorting by end coordinate and greedily placing each point at the earliest possible end.
- Sorting by END (not start) is what guarantees the greedy choice at each step is optimal, since it maximizes how many later intervals the current point can also cover.
- This exact greedy pattern is the classic interval point-covering technique, reused across many overlapping-interval problems.

---

## 12. Final Summary

Minimum Number of Arrows to Burst Balloons is solved by sorting balloons by end coordinate and greedily shooting each arrow at the earliest unburst balloon's end, since that choice bursts the maximum possible number of overlapping later balloons before a new arrow is needed, giving an O(n log n) solution.

---

# Practice in the code editor

## Problem

There are some spherical balloons taped onto a flat wall that represents the XY-plane. The balloons are represented as a 2D integer array points where points[i] = [xstart, xend] denotes a balloon whose horizontal diameter stretches between xstart and xend. You do not know the exact y-coordinates of the balloons.

Arrows can be shot up directly vertically (in the positive y-direction) from different points along the x-axis. A balloon with xstart and xend is burst by an arrow shot at x if xstart <= x <= xend. There is no limit to the number of arrows that can be shot. A shot arrow keeps traveling up infinitely, bursting any balloons in its path.

Given the array points, return the minimum number of arrows that must be shot to burst all balloons.

Because the bounds are inclusive, two balloons that only touch at one point (such as [1,2] and [2,3]) can be burst by a single arrow at that point. Values can be as large as 2^31 - 1 in absolute size, so be careful with overflow when comparing or subtracting.

Input format: the first line contains an integer n, the number of balloons. Each of the next n lines contains two integers xstart and xend.

Output format: print a single integer, the minimum number of arrows.

## Examples

**Example 1**

```
Input:  points = [[10,16],[2,8],[1,6],[7,12]]
Output: 2
```

The balloons can be burst by 2 arrows:
- Shoot an arrow at x = 6, bursting the balloons [2,8] and [1,6].
- Shoot an arrow at x = 11, bursting the balloons [10,16] and [7,12].
**Example 2**

```
Input:  points = [[1,2],[3,4],[5,6],[7,8]]
Output: 4
```

One arrow needs to be shot for each balloon for a total of 4 arrows, because no two balloons share any point.
**Example 3**

```
Input:  points = [[1,2],[2,3],[3,4],[4,5]]
Output: 2
```

The balloons can be burst by 2 arrows:
- Shoot an arrow at x = 2, bursting the balloons [1,2] and [2,3].
- Shoot an arrow at x = 4, bursting the balloons [3,4] and [4,5].

## Constraints

- `1 <= points.length <= 10^5`
- `points[i].length == 2`
- `-2^31 <= xstart < xend <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Sort balloons by their end coordinate, not their start.

</details>

<details><summary>Hint 2</summary>

Track the current arrow's position, starting at the first (earliest-ending) balloon's end.

</details>

<details><summary>Hint 3</summary>

Whenever a balloon's start exceeds the current arrow position, it needs a brand new arrow; update the arrow position to that balloon's end.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<pair<int,int>> points(n);
    for (int i = 0; i < n; i++) cin >> points[i].first >> points[i].second;

    // Write your solution here.
    // Sort balloons by end coordinate. Track arrowPos, starting at the
    // first balloon's end. For each later balloon, if its start
    // exceeds arrowPos, it needs a new arrow: increment the count and
    // update arrowPos to its end. Print the total arrows used.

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
        int[][] points = new int[n][2];
        for (int i = 0; i < n; i++) { points[i][0] = sc.nextInt(); points[i][1] = sc.nextInt(); }

        // Write your solution here.
        // Sort balloons by end coordinate. Track arrowPos, starting at the
        // first balloon's end. For each later balloon, if its start
        // exceeds arrowPos, it needs a new arrow: increment the count and
        // update arrowPos to its end. Print the total arrows used.
    }
}

```

**python**

```python
def main():
    n = int(input())
    points = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Sort balloons by end coordinate. Track arrow_pos, starting at the
    # first balloon's end. For each later balloon, if its start
    # exceeds arrow_pos, it needs a new arrow: increment the count and
    # update arrow_pos to its end. Print the total arrows used.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const points = [];
for (let i = 0; i < n; i++) points.push(data[1 + i].split(' ').map(Number));

// Write your solution here.
// Sort balloons by end coordinate. Track arrowPos, starting at the
// first balloon's end. For each later balloon, if its start
// exceeds arrowPos, it needs a new arrow: increment the count and
// update arrowPos to its end. Print the total arrows used.

```

## Sample test cases

**Test 1**

Input:

```
4
10 16
2 8
1 6
7 12
```

Expected output:

```
2
```
**Test 2**

Input:

```
4
1 2
3 4
5 6
7 8
```

Expected output:

```
4
```
**Test 3**

Input:

```
4
1 2
2 3
3 4
4 5
```

Expected output:

```
2
```

