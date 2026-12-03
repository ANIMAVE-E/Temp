# Largest Triangle Area

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: math, geometry · Category: Maths Geometry

> Brute force to optimized: Heron's formula with square roots versus the exact shoelace (cross product) formula over all triples.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/largest-triangle-area  
Code editor: https://algorithmxlr8.io/solve-dsa/largest-triangle-area

## 1. Problem Statement

**Problem Summary:** Among all triples of the given points, return the largest triangle area.

| Aspect | Detail |
|---|---|
| Input | Up to 50 distinct points with small integer coordinates |
| Output | The largest triangle area |
| Key Insight | Area = \|cross product\| / 2, exact with integers |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Any three points" with n <= 50 | Trying every triple (about 20,000) is fine |
| "Area of a triangle" from coordinates | Shoelace formula / cross product |
| Floating point answer | Keep integers until the final division |

---

## 3. Understand the Problem

We look at every way to choose three points and compute the area of the triangle they form, keeping the largest one. With coordinates the easiest exact area formula is the shoelace formula: twice the area equals the absolute cross product of two edge vectors. Only the final answer needs a division by 2.

> **Analogy: Fencing the Biggest Field**
> 
> A farmer has posts at fixed spots and wants to fence the largest triangular field using three of them. With only 50 posts, the farmer can afford to try every set of three posts and measure the area each time.

---

## 4. Understand with Examples

### Example: points = [[0,0],[0,1],[1,0],[0,2],[2,0]]

The triple (0,0), (0,2), (2,0) gives cross product 2 * 2 - 0 * 0 = 4, so area 2. No triple does better.

### Example: points = [[1,0],[0,0],[0,1]]

The only triangle has cross product magnitude 1, so area 0.5.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: n <= 50 means at most 19,600 triples.  
>   
> Observation 2: Side lengths need square roots, but the cross product does not.  
>   
> Observation 3: Twice the area is always an integer for integer points, so the answer is a multiple of 0.5.

Enumerating triples with the exact formula is simple, precise and fast enough.

---

## 6. Brute Force Solution

For every triple, compute the three side lengths with square roots, then apply Heron's formula: area = sqrt(s(s - a)(s - b)(s - c)) where s is half the perimeter.

**python**

```python
from math import dist, sqrt


def largest_triangle_area(points):
    best = 0.0
    n = len(points)
    for i in range(n):
        for j in range(i + 1, n):
            for k in range(j + 1, n):
                a = dist(points[i], points[j])
                b = dist(points[j], points[k])
                c = dist(points[i], points[k])
                s = (a + b + c) / 2
                best = max(best, sqrt(max(0.0, s * (s - a) * (s - b) * (s - c))))
    return best
```

**java**

```java
class Solution {
    private double d(int[] p, int[] q) {
        return Math.hypot(p[0] - q[0], p[1] - q[1]);
    }

    public double largestTriangleArea(int[][] points) {
        double best = 0;
        int n = points.length;
        for (int i = 0; i < n; i++)
            for (int j = i + 1; j < n; j++)
                for (int k = j + 1; k < n; k++) {
                    double a = d(points[i], points[j]), b = d(points[j], points[k]), c = d(points[i], points[k]);
                    double s = (a + b + c) / 2;
                    best = Math.max(best, Math.sqrt(Math.max(0, s * (s - a) * (s - b) * (s - c))));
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
    double d(vector<int>& p, vector<int>& q) {
        return hypot(p[0] - q[0], p[1] - q[1]);
    }
public:
    double largestTriangleArea(vector<vector<int>>& points) {
        double best = 0;
        int n = points.size();
        for (int i = 0; i < n; i++)
            for (int j = i + 1; j < n; j++)
                for (int k = j + 1; k < n; k++) {
                    double a = d(points[i], points[j]), b = d(points[j], points[k]), c = d(points[i], points[k]);
                    double s = (a + b + c) / 2;
                    best = max(best, sqrt(max(0.0, s * (s - a) * (s - b) * (s - c))));
                }
        return best;
    }
};
```

### Why the code is written this way

- Three nested loops visit every triple once.
- Heron's formula gives the area from side lengths.
- max(0, ...) protects against tiny negative values caused by rounding.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^3).  
> **Space:** O(1).

**Limitation:** it computes four square roots per triple and suffers from rounding, especially for long thin or degenerate triangles.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Switch to the shoelace formula: twice the area is |(x2 - x1)(y3 - y1) - (y2 - y1)(x3 - x1)|. It uses only integer multiplications, so it is exact and faster. Track the largest cross product and divide by 2 once. For much larger inputs, only points on the convex hull can be triangle corners, which shrinks the search.

Exact integer cross products over all triples, with one division at the end.

---

## 9. Optimized Solution

### Dry run for points = [[0,0],[0,2],[2,0]] (one triple)

| Term | Value |
|---|---|
| (x2 - x1, y2 - y1) | (0, 2) |
| (x3 - x1, y3 - y1) | (2, 0) |
| Cross = 0 * 0 - 2 * 2 | -4 |
| Area = \|cross\| / 2 | 2.0 |

**python**

```python
def largest_triangle_area(points):
    best = 0
    n = len(points)
    for i in range(n):
        x1, y1 = points[i]
        for j in range(i + 1, n):
            x2, y2 = points[j]
            for k in range(j + 1, n):
                x3, y3 = points[k]
                best = max(best, abs((x2 - x1) * (y3 - y1) - (y2 - y1) * (x3 - x1)))
    return best / 2
```

**java**

```java
class Solution {
    public double largestTriangleArea(int[][] p) {
        int best = 0, n = p.length;
        for (int i = 0; i < n; i++)
            for (int j = i + 1; j < n; j++)
                for (int k = j + 1; k < n; k++) {
                    int cross = (p[j][0] - p[i][0]) * (p[k][1] - p[i][1]) - (p[j][1] - p[i][1]) * (p[k][0] - p[i][0]);
                    best = Math.max(best, Math.abs(cross));
                }
        return best / 2.0;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    double largestTriangleArea(vector<vector<int>>& p) {
        int best = 0, n = p.size();
        for (int i = 0; i < n; i++)
            for (int j = i + 1; j < n; j++)
                for (int k = j + 1; k < n; k++) {
                    int cross = (p[j][0] - p[i][0]) * (p[k][1] - p[i][1]) - (p[j][1] - p[i][1]) * (p[k][0] - p[i][0]);
                    best = max(best, abs(cross));
                }
        return best / 2.0;
    }
};
```

### Why This Works

For a triangle ABC, the cross product of AB and AC equals twice its signed area, so |cross| / 2 is the exact area. Checking all triples guarantees the maximum is found. Because everything stays an integer until the last division, there is no rounding error.

> **Time and Space Complexity**
> 
> **Time:** O(n^3), about 20,000 triples for n = 50.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Heron's formula on all triples | O(n^3) | O(1) | Works, but uses square roots and rounding. |
| Cross product on all triples | O(n^3) | O(1) | Recommended for n <= 50. |
| Convex hull + search on hull points | O(n log n + h^3) or better | O(n) | Mention for large n. |

---

## 11. Key Takeaways

For polygon areas from coordinates, reach for the shoelace formula first. It is exact for integer points and avoids every square root.

### Common Mistakes

- Forgetting the absolute value and comparing signed areas.
- Dividing by 2 inside the loop with integer division.
- Using Heron's formula and getting small negative values under the square root.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All points collinear | Area 0.00000. |
| Exactly three points | The only triangle. |
| Corners of the bounding square | Half of the square's area. |

### Interview Tips

Tell the interviewer that the largest triangle's corners always lie on the convex hull. Even if you code the O(n^3) version, it shows you know how to scale.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"n can be 10^5"**, think: build the convex hull first, then search triangles only on hull points, using rotating calipers for an O(h^2) or O(h) search.

### Interview Follow-up Questions

- Why must the largest triangle have its corners on the convex hull?
- How would you find the largest area rectangle?
- How would you compute the area of a general polygon?

### Pattern Connections

- Valid Boomerang (cross product of three points).
- Erect the Fence (convex hull).
- Minimum Area Rectangle II (geometry with vectors).

> **Complexity Summary**
> 
> Both shown approaches are O(n^3); the cross product version is exact. Convex hull methods scale further.

---

## 12. Final Summary

- **Pattern:** geometry, all triples.
- **Area:** |cross product| / 2.
- **Precision:** integers until the last step.
- **Time:** O(n^3); **Space:** O(1).

---

# Practice in the code editor

## Problem

Given an array of points on the X-Y plane points where points[i] = [xi, yi], return the area of the largest triangle that can be formed by any three different points.

On LeetCode answers within 10^-5 of the actual answer will be accepted. On this website, print the area with exactly 5 digits after the decimal point.

Input format: the first line is n. Each of the next n lines has two integers x and y.

Output format: the largest area with exactly 5 digits after the decimal point.

## Examples

**Example 1**

```
Input:  points = [[0,0],[0,1],[1,0],[0,2],[2,0]]
Output: 2.00000
```

The triangle with corners (0,0), (0,2) and (2,0) has area 2, which is the largest.
**Example 2**

```
Input:  points = [[1,0],[0,0],[0,1]]
Output: 0.50000
```

There is only one triangle, a right triangle with legs of length 1, so the area is 0.5.

## Constraints

- `3 <= points.length <= 50`
- `-50 <= xi, yi <= 50`
- `All the given points are unique.`

## Hints

<details><summary>Hint 1</summary>

With n <= 50 you can afford to try every triple of points.

</details>

<details><summary>Hint 2</summary>

The area of a triangle is |cross product| / 2, where the cross product is (x2 - x1) * (y3 - y1) - (y2 - y1) * (x3 - x1).

</details>

<details><summary>Hint 3</summary>

Keep the maximum cross product and divide by 2 at the end.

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
5
0 0
0 1
1 0
0 2
2 0
```

Expected output:

```
2.00000
```
**Test 2**

Input:

```
3
1 0
0 0
0 1
```

Expected output:

```
0.50000
```

