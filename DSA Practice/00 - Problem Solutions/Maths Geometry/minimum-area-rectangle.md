# Minimum Area Rectangle

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: hash-table, geometry · Category: Maths Geometry

> Brute force to optimized: checking every group of 4 points directly versus treating every pair as a candidate diagonal with O(1) hash set lookups for the other 2 corners.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-area-rectangle  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-area-rectangle

## 1. Problem Statement

**Problem Summary:** Given an array of points on the X-Y plane, return the minimum area of any rectangle formed by 4 of these points, where the rectangle's sides must be parallel to the x-axis and y-axis. If no such rectangle exists, return 0.

![](../images/minimum-area-rectangle/1785406922326-306798992.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | points, an array of [x, y] coordinates |
| Output | The minimum area of any axis-aligned rectangle formed by 4 of the points, or 0 |
| Goal | Find this without checking every group of 4 points explicitly |
| Constraints | 1 <= points.length <= 500; each point is distinct |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| An axis-aligned rectangle is fully determined by just 2 of its diagonal corners | Only pairs of points need to be considered, not groups of 4 |
| Given 2 diagonal corners, checking whether the other 2 corners exist needs to be fast | A hash set of all points, giving O(1) existence checks |

---

## 3. Understand the Problem

Among all the given points, find 4 that form an axis-aligned rectangle (sides parallel to the x and y axes) with the smallest possible area.

> **Analogy: Finding the Smallest Rectangular Frame That Fits 4 Existing Nails**
> 
> Picture nails hammered into a board at various points, and needing to find 4 nails that could hold the corners of a small rectangular picture frame, with the frame's edges running straight horizontally and vertically, choosing whichever 4 nails give the smallest possible frame.

![](../images/minimum-area-rectangle/1785406924523-406916624.png)

*Any 2 points can be a rectangle's diagonal; the other 2 corners are then fully determined*

---

## 4. Understand with Examples

### Example: points = [[1,1],[1,3],[3,1],[3,3],[2,2]]

The points (1,1), (1,3), (3,1), (3,3) form a rectangle of area 4; the extra point (2,2) does not help.

### Example: points = [[1,1],[1,3],[3,1],[3,3],[4,1],[4,3]]

Multiple rectangles are possible; the smallest has area 2.

---

## 5. How Should We Think?

Before checking every group of 4 points for a rectangle, notice that an axis-aligned rectangle is completely determined by just ANY 2 of its diagonal corners.

> 💡 **Building the Intuition**
> 
> Observation 1: Given any 2 points with different x-coordinates and different y-coordinates, treating them as a rectangle's diagonal corners fully determines where the OTHER two corners must be, (x1, y2) and (x2, y1).  
>   
> Observation 2: Rather than checking every group of 4 points, it is enough to check every PAIR of points as a potential diagonal, and look up whether the other 2 required corners actually exist among the given points.  
>   
> Observation 3: A hash set of all points supports that existence check in O(1), turning each pair check into constant work.  
>   
> Observation 4: Trying every pair as a potential diagonal, and tracking the smallest valid rectangle's area, finds the true minimum.

This leads to checking every pair of points as a candidate diagonal, looking up the other two corners in a hash set, and tracking the smallest area among every valid rectangle found.

---

## 6. Brute Force Solution

Check every group of 4 points directly, testing whether they form an axis-aligned rectangle, and track the smallest area among valid ones.

### Step by step algorithm

- For every combination of 4 points, check whether they can be arranged into an axis-aligned rectangle (exactly 2 distinct x-values and 2 distinct y-values, matched correctly).
- If so, compute the rectangle's area and compare it to the best found so far.

![](../images/minimum-area-rectangle/1785406926210-246179712.png)

*Brute force flow: check every group of 4 points directly for a valid rectangle*

**python**

```python
def min_area_rect(points):
    n = len(points)
    best = float('inf')
    for i in range(n):
        for j in range(i + 1, n):
            for k in range(j + 1, n):
                for l in range(k + 1, n):                     # every group of 4 points
                    group = [points[i], points[j], points[k], points[l]]
                    xs = sorted(set(p[0] for p in group))
                    ys = sorted(set(p[1] for p in group))
                    if len(xs) == 2 and len(ys) == 2:
                        corners = {(x, y) for x in xs for y in ys}
                        if corners == set(map(tuple, group)):
                            area = (xs[1] - xs[0]) * (ys[1] - ys[0])
                            best = min(best, area)
    return best if best != float('inf') else 0
```

**java**

```java
public class Main {
    static int minAreaRect(int[][] points) {
        int n = points.length;
        long best = Long.MAX_VALUE;
        for (int i = 0; i < n; i++)
            for (int j = i + 1; j < n; j++)
                for (int k = j + 1; k < n; k++)
                    for (int l = k + 1; l < n; l++) {          // every group of 4 points
                        // check if points[i,j,k,l] form an axis-aligned rectangle (omitted for brevity)
                    }
        return best == Long.MAX_VALUE ? 0 : (int) best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minAreaRect(vector<vector<int>>& points) {
    int n = points.size();
    long long best = LLONG_MAX;
    for (int i = 0; i < n; i++)
        for (int j = i + 1; j < n; j++)
            for (int k = j + 1; k < n; k++)
                for (int l = k + 1; l < n; l++) {              // every group of 4 points
                    // check if points[i,j,k,l] form an axis-aligned rectangle (omitted for brevity)
                }
    return best == LLONG_MAX ? 0 : (int)best;
}
```

### Why the code is written this way

- Every possible group of 4 points is examined, checking whether they can be arranged as a valid rectangle's 4 corners.
- This guarantees correctness, but the number of groups of 4 grows extremely quickly as the number of points increases.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n to the 4th power), checking every group of 4 points.  
> **Space:** O(1) beyond the point list.

**Limitation:** a rectangle is fully determined by just 2 of its corners (a diagonal pair), so checking groups of 4 does vastly more work than necessary.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking groups of 4 is wasteful: an axis-aligned rectangle's diagonal corners fully determine the other 2 corners, there is no need to select all 4 points independently.  
>   
> What replaces it: check every PAIR of points as a candidate diagonal (requiring different x and different y coordinates), and look up whether the other 2 required corners exist.  
>   
> How to look up corners quickly: a hash set of every given point, supporting O(1) existence checks.  
>   
> The core idea: for every pair of points, compute the other 2 corners a valid rectangle would need, check the hash set for both, and track the smallest area among every valid rectangle found this way.

Store every point in a hash set. For every pair of points with different x and different y coordinates, compute the two other corners an axis-aligned rectangle would need, and check whether both exist in the hash set. If so, compute that rectangle's area and track the minimum across every valid pair.

---

## 9. Optimized Solution

### Dry run for points = [[1,1],[1,3],[3,1],[3,3],[2,2]]

| Pair as diagonal | Required other corners | Both exist? | Area |
|---|---|---|---|
| (1,1) and (3,3) | (1,3) and (3,1) | yes | (3-1) times (3-1) = 4 |
| (1,1) and (2,2) | (1,2) and (2,1) | no | skip |

![](../images/minimum-area-rectangle/1785406928228-814365450.png)

*Optimized flow: every pair as a candidate diagonal, hash set lookup for the other 2 corners*

**python**

```python
def min_area_rect(points):
    point_set = set(map(tuple, points))
    best = float('inf')
    n = len(points)
    for i in range(n):
        for j in range(i + 1, n):
            x1, y1 = points[i]
            x2, y2 = points[j]
            if x1 == x2 or y1 == y2:
                continue                              # not a valid diagonal (same row or column)
            if (x1, y2) in point_set and (x2, y1) in point_set:   # check the other 2 corners, O(1) each
                area = abs(x2 - x1) * abs(y2 - y1)
                best = min(best, area)
    return best if best != float('inf') else 0
```

**java**

```java
import java.util.*;

public class Main {
    static int minAreaRect(int[][] points) {
        Set<Long> pointSet = new HashSet<>();
        for (int[] pt : points) pointSet.add(encode(pt[0], pt[1]));

        long best = Long.MAX_VALUE;
        int n = points.length;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                int x1 = points[i][0], y1 = points[i][1];
                int x2 = points[j][0], y2 = points[j][1];
                if (x1 == x2 || y1 == y2) continue;             // not a valid diagonal
                if (pointSet.contains(encode(x1, y2)) && pointSet.contains(encode(x2, y1))) {  // O(1) lookups
                    long area = (long) Math.abs(x2 - x1) * Math.abs(y2 - y1);
                    best = Math.min(best, area);
                }
            }
        }
        return best == Long.MAX_VALUE ? 0 : (int) best;
    }

    static long encode(int x, int y) {
        return (long) (x + 50000) * 100000 + (y + 50000);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long encode(int x, int y) { return (long long)(x + 50000) * 100000 + (y + 50000); }

int minAreaRect(vector<vector<int>>& points) {
    unordered_set<long long> pointSet;
    for (auto& pt : points) pointSet.insert(encode(pt[0], pt[1]));

    long long best = LLONG_MAX;
    int n = points.size();
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            int x1 = points[i][0], y1 = points[i][1];
            int x2 = points[j][0], y2 = points[j][1];
            if (x1 == x2 || y1 == y2) continue;                 // not a valid diagonal
            if (pointSet.count(encode(x1, y2)) && pointSet.count(encode(x2, y1))) {  // O(1) lookups
                long long area = abs((long long)x2 - x1) * abs((long long)y2 - y1);
                best = min(best, area);
            }
        }
    }
    return best == LLONG_MAX ? 0 : (int)best;
}
```

### Why This Works

Any axis-aligned rectangle is uniquely determined by 2 of its diagonally opposite corners, so checking every pair of points as a POTENTIAL diagonal, and confirming the other 2 required corners actually exist among the given points, discovers every valid rectangle, without ever needing to select all 4 corners independently.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), checking every pair of points, with O(1) lookups per pair.  
> **Space:** O(n) for the hash set of points.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every group of 4 points) | O(n to the 4th power) | O(1) | Correct, but scales extremely poorly with more points. |
| Optimized (every pair as a diagonal, hash set lookup) | O(n squared) | O(n) | The expected answer, a dramatic complexity improvement. |

---

## 11. Key Takeaways

The key insight is that an axis-aligned rectangle needs only 2 of its corners to be fully determined, turning a search over groups of 4 points into a search over pairs, backed by fast hash set lookups for the remaining corners.

### Common Mistakes

- Considering pairs of points that share an x or y coordinate as valid diagonals, when such pairs cannot form a proper rectangle diagonal.
- Double-counting the same rectangle from multiple diagonal pairs (both diagonals of the same rectangle) without it affecting correctness, since only the minimum area matters regardless of how many times it is found.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Fewer than 4 points | No rectangle can be formed, so the answer is 0. |
| No 4 points form a valid rectangle | The answer is 0. |

### Interview Tips

Explaining upfront why only 2 corners (a diagonal pair) are needed to define an axis-aligned rectangle is the key justification for reducing the search from groups of 4 down to pairs.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every group of 4 points"**, think: only 2 diagonal corners are needed to define a rectangle, check pairs and look up the rest.

### Interview Follow-up Questions

- How would this change if the rectangle did not need to be axis-aligned?
- How would you find ALL minimum-area rectangles, not just the smallest area value?

### Pattern Connections

- Any geometry problem where a shape is fully determined by fewer points than it has corners, reducing the search space significantly.
- Hash set based existence-checking, reused across many geometry and combinatorics problems.

> **Complexity Summary**
> 
> The brute force runs in O(n to the 4th power) time; the optimized pair-based approach runs in O(n squared) time. Space is O(1) for the brute force and O(n) for the optimized approach.

---

## 12. Final Summary

- **Pattern:** reducing a 4-point rectangle search to a 2-point diagonal search, backed by hash set lookups.
- **Core Idea:** any 2 points with different x and y coordinates could be a rectangle's diagonal; check whether the other 2 required corners exist, and track the smallest valid area.
- **Time:** O(n to the 4th power) for the brute force, O(n squared) for the optimized approach.
- **Space:** O(1) for the brute force, O(n) for the optimized approach.
- **Most Important Observation:** an axis-aligned rectangle is fully determined by just 2 of its diagonal corners.
- **Interview Difficulty:** a clean example of reducing a higher-order combinatorial search using geometric structure.
- **One line memory trick:** every pair is a candidate diagonal; look up the other 2 corners in a hash set.

---

# Practice in the code editor

## Problem

You are given an array of points in the X-Y plane points where points[i] = [xi, yi].

Return the minimum area of a rectangle formed from these points, with sides parallel to the X and Y axes. If there is not any such rectangle, return 0.

All four corners of the rectangle must be points from the input. Other points may lie inside or on the rectangle, they do not matter. A rectangle must have positive width and positive height.

Input format: the first line contains an integer n, the number of points. Each of the next n lines contains two integers x and y, the coordinates of one point.

Output format: print a single integer, the minimum area of an axis-aligned rectangle whose four corners are input points, or 0 if no such rectangle exists.

## Examples

**Example 1**

```
Input:  points = [[1,1],[1,3],[3,1],[3,3],[2,2]]
Output: 4
```

The points [1,1], [1,3], [3,1] and [3,3] form a 2 by 2 square with area 4. The point [2,2] is not a corner of any rectangle.
**Example 2**

```
Input:  points = [[1,1],[1,3],[3,1],[3,3],[4,1],[4,3]]
Output: 2
```

The points [3,1], [3,3], [4,1] and [4,3] form a rectangle of width 1 and height 2, so its area is 2. The other rectangles have areas 4 and 6.
**Example 3**

```
Input:  points = [[1,1],[2,2],[3,3]]
Output: 0
```

Only three points are given, and they lie on a diagonal line, so no rectangle can be formed. The answer is 0.

## Constraints

- `1 <= points.length <= 500`
- `points[i].length == 2`
- `0 <= xi, yi <= 4 * 10^4`
- `All the given points are unique`

## Hints

<details><summary>Hint 1</summary>

An axis-aligned rectangle is fully determined by any 2 of its diagonal corners.

</details>

<details><summary>Hint 2</summary>

For every pair of points with different x and y coordinates, check whether the other 2 required corners exist.

</details>

<details><summary>Hint 3</summary>

Use a hash set of all points for O(1) existence checks.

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
    for (auto& pt : points) cin >> pt.first >> pt.second;

    // Write your solution here.
    // Print the minimum area of any axis-aligned rectangle formed by 4 points.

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
        // Print the minimum area of any axis-aligned rectangle formed by 4 points.
    }
}

```

**python**

```python
def main():
    n = int(input())
    points = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print the minimum area of any axis-aligned rectangle formed by 4 points.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const points = [];
for (let i = 1; i <= n; i++) points.push(data[i].split(/\s+/).map(Number));

// Write your solution here.
// Print the minimum area of any axis-aligned rectangle formed by 4 points.

```

## Sample test cases

**Test 1**

Input:

```
5
1 1
1 3
3 1
3 3
2 2
```

Expected output:

```
4
```
**Test 2**

Input:

```
6
1 1
1 3
3 1
3 3
4 1
4 3
```

Expected output:

```
2
```

