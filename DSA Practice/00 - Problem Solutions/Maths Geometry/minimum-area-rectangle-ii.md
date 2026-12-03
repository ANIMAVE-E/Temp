# Minimum Area Rectangle II

Difficulty: **Intermediate** · Level 2 · 10 min read · Tags: math, geometry, hash table · Category: Maths Geometry

> Brute force to optimized: trying every right angle corner and looking up the fourth point versus grouping point pairs by diagonal midpoint and length.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-area-rectangle-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-area-rectangle-ii

## 1. Problem Statement

**Problem Summary:** Among all rectangles (rotated at any angle) whose four corners are given points, return the smallest area, or 0 if no rectangle exists.

| Aspect | Detail |
|---|---|
| Input | Up to 50 distinct points with coordinates up to 4 * 10^4 |
| Output | The minimum rectangle area, or 0 |
| Key Insight | Two segments with the same midpoint and the same length are the diagonals of a rectangle |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Rectangle with sides not parallel to the axes | Use vectors: dot product for right angles, cross product for area |
| Four corners from a point set | Hash the points or hash point pairs |
| "Diagonals" of a rectangle | Equal midpoints and equal lengths |
| Small n (50) | O(n^2) pairs or O(n^3) triples are both affordable |

---

## 3. Understand the Problem

A rectangle is a parallelogram with a right angle. Two facts describe it neatly with coordinates. First, at any corner the two sides are perpendicular, so their dot product is 0, and the fourth corner is found by adding the two side vectors. Second, a quadrilateral whose diagonals bisect each other and have equal length is a rectangle. With integer coordinates we can test both facts exactly. The area is the product of the two side lengths, which for perpendicular sides equals the absolute cross product of the side vectors, again an exact integer.

> **Analogy: Two Sticks Pinned at the Middle**
> 
> Take two sticks of the same length and pin them together at their middles. However you rotate one stick against the other, the four stick ends always form a rectangle. So searching for rectangles means searching for pairs of equal length segments that share a midpoint.

---

## 4. Understand with Examples

### Example: points = [[1,2],[2,1],[1,0],[0,1]]

Segments (1,2)-(1,0) and (2,1)-(0,1) both have midpoint (1,1) and squared length 4. They are the diagonals of a square tilted by 45 degrees, with sides of length sqrt(2), so the area is 2.

### Example: points = [[0,1],[2,1],[1,1],[1,0],[2,0]]

The unit square (1,0), (1,1), (2,1), (2,0) has area 1. The 2 by 1 rectangle (0,1), (2,1), (2,0), (0,0) would need (0,0), which is missing.

### Example: points = [[0,3],[1,2],[3,1],[1,3],[2,1]]

No two pairs of points share both a midpoint and a length, so the answer is 0.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A rectangle is fixed by one corner and its two neighbouring corners, if the angle there is 90 degrees: the fourth corner is p2 + p3 - p1.  
>   
> Observation 2: A right angle at p1 means (p2 - p1) . (p3 - p1) = 0, an exact integer test.  
>   
> Observation 3: Diagonals of a rectangle share the same midpoint and have the same length, and any two such segments form a rectangle.  
>   
> Observation 4: Comparing midpoints as sums (x1 + x2, y1 + y2) and lengths as squared distances keeps everything in integers.  
>   
> Observation 5: For perpendicular sides u and v, |u| * |v| = |u x v|, so the area is an integer and needs no square roots.

Hash all pairs by (midpoint, length). Every two pairs in the same bucket form a rectangle; compute its area with one cross product and keep the minimum.

---

## 6. Brute Force Solution

Treat every point p1 as a corner and every two other points p2 and p3 as its neighbours. If the angle at p1 is a right angle (dot product 0) and the fourth corner p2 + p3 - p1 exists in a hash set of points, we found a rectangle with area |(p2 - p1) x (p3 - p1)|.

**python**

```python
def min_area_free_rect(points):
    seen = {(x, y) for x, y in points}
    n = len(points)
    best = 0
    for i in range(n):
        x1, y1 = points[i]
        for j in range(n):
            if j == i:
                continue
            x2, y2 = points[j]
            for k in range(j + 1, n):
                if k == i:
                    continue
                x3, y3 = points[k]
                if (x2 - x1) * (x3 - x1) + (y2 - y1) * (y3 - y1) != 0:
                    continue
                if (x2 + x3 - x1, y2 + y3 - y1) in seen:
                    area = abs((x2 - x1) * (y3 - y1) - (y2 - y1) * (x3 - x1))
                    if best == 0 or area < best:
                        best = area
    return float(best)
```

**java**

```java
import java.util.*;

class Solution {
    public double minAreaFreeRect(int[][] points) {
        Set<Long> seen = new HashSet<>();
        for (int[] p : points) seen.add((long) p[0] * 40001 + p[1]);
        int n = points.length;
        long best = 0;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {
                if (j == i) continue;
                for (int k = j + 1; k < n; k++) {
                    if (k == i) continue;
                    long ux = points[j][0] - points[i][0], uy = points[j][1] - points[i][1];
                    long vx = points[k][0] - points[i][0], vy = points[k][1] - points[i][1];
                    if (ux * vx + uy * vy != 0) continue;
                    long fx = points[j][0] + vx, fy = points[j][1] + vy;
                    if (fx < 0 || fy < 0 || fx > 40000 || fy > 40000) continue;
                    if (!seen.contains(fx * 40001 + fy)) continue;
                    long area = Math.abs(ux * vy - uy * vx);
                    if (best == 0 || area < best) best = area;
                }
            }
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    double minAreaFreeRect(vector<vector<int>>& points) {
        set<pair<long long, long long>> seen;
        for (auto& p : points) seen.insert({p[0], p[1]});
        int n = points.size();
        long long best = 0;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {
                if (j == i) continue;
                for (int k = j + 1; k < n; k++) {
                    if (k == i) continue;
                    long long ux = points[j][0] - points[i][0], uy = points[j][1] - points[i][1];
                    long long vx = points[k][0] - points[i][0], vy = points[k][1] - points[i][1];
                    if (ux * vx + uy * vy != 0) continue;
                    if (!seen.count({points[j][0] + vx, points[j][1] + vy})) continue;
                    long long area = llabs(ux * vy - uy * vx);
                    if (best == 0 || area < best) best = area;
                }
            }
        }
        return (double) best;
    }
};
```

### Why the code is written this way

- The dot product test is exact for integers and detects the right angle at p1.
- For a parallelogram with corner p1 and neighbours p2 and p3, the opposite corner is p2 + p3 - p1.
- Using k > j avoids checking each pair of neighbours twice.
- Every rectangle has a positive area because the points are distinct, so best == 0 can safely mean "none found yet".

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^3): about 60,000 corner and neighbour triples for n = 50.  
> **Space:** O(n) for the hash set.

**Limitation:** it tries every triple even though most are not right angles. It is fast enough for n = 50, but grows cubically, and every rectangle is found four times, once from each corner.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Look at the rectangle from its diagonals instead of its corners. A quadrilateral is a rectangle exactly when its two diagonals have the same midpoint and the same length. So iterate over all O(n^2) pairs once and put each pair into a bucket keyed by (x1 + x2, y1 + y2, squared length). Inside a bucket, any two pairs (p1, p2) and (p3, p4) are the diagonals of a rectangle, and they never share a point. The corners in order are p1, p3, p2, p4, so the sides leaving p1 are p3 - p1 and p4 - p1, and the area is |(p3 - p1) x (p4 - p1)|. Only pairs that really belong together are compared, instead of every triple.

Hash pairs by diagonal midpoint and length; every two pairs in a bucket form a rectangle whose area is one cross product.

---

## 9. Optimized Solution

### Dry run for points = [[1,2],[2,1],[1,0],[0,1]]

| Pair | Midpoint key (x1 + x2, y1 + y2) | Squared length | Bucket |
|---|---|---|---|
| (1,2)-(2,1) | (3, 3) | 2 | A |
| (1,2)-(1,0) | (2, 2) | 4 | B |
| (1,2)-(0,1) | (1, 3) | 2 | C |
| (2,1)-(1,0) | (3, 1) | 2 | D |
| (2,1)-(0,1) | (2, 2) | 4 | B |
| (1,0)-(0,1) | (1, 1) | 2 | E |
| Bucket B: p1 = (1,2), p3 = (2,1), p4 = (0,1) | u = (1,-1), v = (-1,-1) | u x v = -2 | area 2, answer 2.00000 |

**python**

```python
from collections import defaultdict


def min_area_free_rect(points):
    groups = defaultdict(list)
    n = len(points)
    for i in range(n):
        x1, y1 = points[i]
        for j in range(i + 1, n):
            x2, y2 = points[j]
            groups[(x1 + x2, y1 + y2, (x1 - x2) ** 2 + (y1 - y2) ** 2)].append((i, j))
    best = 0
    for pairs in groups.values():
        for a in range(len(pairs)):
            x1, y1 = points[pairs[a][0]]
            for b in range(a + 1, len(pairs)):
                x3, y3 = points[pairs[b][0]]
                x4, y4 = points[pairs[b][1]]
                area = abs((x3 - x1) * (y4 - y1) - (y3 - y1) * (x4 - x1))
                if best == 0 or area < best:
                    best = area
    return float(best)
```

**java**

```java
import java.util.*;

class Solution {
    public double minAreaFreeRect(int[][] points) {
        int n = points.length;
        Map<String, List<int[]>> groups = new HashMap<>();
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                long sx = points[i][0] + points[j][0], sy = points[i][1] + points[j][1];
                long dx = points[i][0] - points[j][0], dy = points[i][1] - points[j][1];
                String key = sx + "," + sy + "," + (dx * dx + dy * dy);
                groups.computeIfAbsent(key, z -> new ArrayList<>()).add(new int[]{i, j});
            }
        }
        long best = 0;
        for (List<int[]> pairs : groups.values()) {
            for (int a = 0; a < pairs.size(); a++) {
                int[] p1 = points[pairs.get(a)[0]];
                for (int b = a + 1; b < pairs.size(); b++) {
                    int[] p3 = points[pairs.get(b)[0]];
                    int[] p4 = points[pairs.get(b)[1]];
                    long ux = p3[0] - p1[0], uy = p3[1] - p1[1];
                    long vx = p4[0] - p1[0], vy = p4[1] - p1[1];
                    long area = Math.abs(ux * vy - uy * vx);
                    if (best == 0 || area < best) best = area;
                }
            }
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    double minAreaFreeRect(vector<vector<int>>& points) {
        int n = points.size();
        map<tuple<long long, long long, long long>, vector<pair<int, int>>> groups;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                long long sx = points[i][0] + points[j][0], sy = points[i][1] + points[j][1];
                long long dx = points[i][0] - points[j][0], dy = points[i][1] - points[j][1];
                groups[{sx, sy, dx * dx + dy * dy}].push_back({i, j});
            }
        }
        long long best = 0;
        for (auto& [key, pairs] : groups) {
            for (int a = 0; a < (int) pairs.size(); a++) {
                auto& p1 = points[pairs[a].first];
                for (int b = a + 1; b < (int) pairs.size(); b++) {
                    auto& p3 = points[pairs[b].first];
                    auto& p4 = points[pairs[b].second];
                    long long ux = p3[0] - p1[0], uy = p3[1] - p1[1];
                    long long vx = p4[0] - p1[0], vy = p4[1] - p1[1];
                    long long area = llabs(ux * vy - uy * vx);
                    if (best == 0 || area < best) best = area;
                }
            }
        }
        return (double) best;
    }
};
```

### Why This Works

If two segments share their midpoint, the four end points form a parallelogram, because the diagonals bisect each other. If the two diagonals also have equal length, the parallelogram is a rectangle. Conversely every rectangle has such a pair of diagonals, so every rectangle is found in some bucket. Two different pairs in a bucket cannot share an end point (a shared end point plus a shared midpoint forces the same other end point) and cannot lie on one line (equal length and midpoint would make them the same segment), so the rectangle is never degenerate. Its sides from p1 are p3 - p1 and p4 - p1, which are perpendicular, so the area is the absolute value of their cross product. Using sums for midpoints and squared lengths keeps every comparison exact.

> **Time and Space Complexity**
> 
> **Time:** O(n^2 + R) where R is the number of pairs compared inside buckets. In the worst case R is O(n^3), but in practice the buckets are tiny.  
> **Space:** O(n^2) for the buckets of pairs.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Every 4 point subset | O(n^4) | O(1) | Too slow to write cleanly and to run. |
| Corner plus two neighbours, hash the fourth | O(n^3) | O(n) | Accepted for n = 50, simple to explain. |
| Group pairs by midpoint and length | O(n^2) typical | O(n^2) | Recommended. |

---

## 11. Key Takeaways

For rotated shapes, think in vectors: a dot product of 0 means a right angle, a cross product gives the area, and a shape's symmetry (here, diagonals sharing a midpoint and a length) can become a hash key that brings matching pieces together.

### Common Mistakes

- Using floating point midpoints or square rooted lengths as hash keys, which can make equal values compare different.
- Computing the area with square roots and losing precision when an exact integer is available.
- Overflowing 32 bit integers: squared lengths and areas reach about 3.2 * 10^9.
- Returning infinity or a sentinel instead of 0 when no rectangle exists.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Fewer than 4 points | No rectangle, answer 0.00000. |
| Axis parallel unit square | Area 1.00000. |
| Square tilted by 45 degrees with huge coordinates | Area 800000000.00000 for corners at distance 20000 from the centre. |
| 3 by 3 grid of points | The smallest rectangle is a unit square, area 1.00000. |

### Interview Tips

Draw a rectangle and its two diagonals before coding. Saying "same midpoint and same length means rectangle" out loud makes the hashing idea obvious to the interviewer.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the rectangle must be axis aligned"**, think: Minimum Area Rectangle, where you hash the points and try every pair as opposite corners.

### Interview Follow-up Questions

- How would you count all rectangles instead of finding the smallest?
- How would you solve the axis aligned version (Minimum Area Rectangle)?
- How would you find the largest square instead?

### Pattern Connections

- Minimum Area Rectangle (axis aligned version).
- Valid Square (equal sides and diagonals).
- Number of Boomerangs (hashing pairs by squared distance).

> **Complexity Summary**
> 
> Corner based search is O(n^3); grouping pairs by diagonal midpoint and length is O(n^2) plus the pairs inside each bucket.

---

## 12. Final Summary

- **Pattern:** geometry with vector hashing.
- **Key:** (x1 + x2, y1 + y2, squared length) of each pair.
- **Area:** |(p3 - p1) x (p4 - p1)|, an exact integer.
- **Time:** O(n^2) typical; **Space:** O(n^2).

---

# Practice in the code editor

## Problem

You are given an array of points in the X-Y plane points where points[i] = [xi, yi].

Return the minimum area of any rectangle formed from these points, with sides not necessarily parallel to the X and Y axes. If there is not any such rectangle, return 0.

All four corners of the rectangle must be points from the array. The rectangle may be rotated by any angle.

On LeetCode answers within 10^-5 of the actual answer will be accepted. On this website, print the area with exactly 5 digits after the decimal point, and print 0.00000 when no rectangle exists.

Input format: the first line is n. Each of the next n lines has two integers x and y.

Output format: the minimum rectangle area with exactly 5 digits after the decimal point.

## Examples

**Example 1**

```
Input:  points = [[1,2],[2,1],[1,0],[0,1]]
Output: 2.00000
```

The minimum area rectangle occurs at [1,2],[2,1],[1,0],[0,1], with an area of 2.
**Example 2**

```
Input:  points = [[0,1],[2,1],[1,1],[1,0],[2,0]]
Output: 1.00000
```

The minimum area rectangle occurs at [1,0],[1,1],[2,1],[2,0], with an area of 1.
**Example 3**

```
Input:  points = [[0,3],[1,2],[3,1],[1,3],[2,1]]
Output: 0.00000
```

There is no possible rectangle to form from these points, so the answer is 0.

## Constraints

- `1 <= points.length <= 50`
- `points[i].length == 2`
- `0 <= xi, yi <= 4 * 10^4`
- `All the given points are unique.`

## Hints

<details><summary>Hint 1</summary>

The two diagonals of a rectangle have the same midpoint and the same length.

</details>

<details><summary>Hint 2</summary>

Group every pair of points by (x1 + x2, y1 + y2, squared distance). Any two pairs in the same group are the diagonals of a rectangle.

</details>

<details><summary>Hint 3</summary>

For diagonals (p1, p2) and (p3, p4), the sides from p1 are p3 - p1 and p4 - p1, so the area is the absolute cross product of those two vectors.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
1 2
2 1
1 0
0 1
```

Expected output:

```
2.00000
```
**Test 2**

Input:

```
5
0 1
2 1
1 1
1 0
2 0
```

Expected output:

```
1.00000
```
**Test 3**

Input:

```
5
0 3
1 2
3 1
1 3
2 1
```

Expected output:

```
0.00000
```

