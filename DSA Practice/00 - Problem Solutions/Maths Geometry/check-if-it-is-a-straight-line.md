# Check If It Is a Straight Line

Difficulty: **Beginner** · Level 1 · 5 min read · Tags: math, geometry, arrays · Category: Maths Geometry

> Brute force to optimized: comparing floating point slopes versus checking every point with an integer cross product.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/check-if-it-is-a-straight-line  
Code editor: https://algorithmxlr8.io/solve-dsa/check-if-it-is-a-straight-line

## 1. Problem Statement

**Problem Summary:** Return true if all given points lie on one straight line.

| Aspect | Detail |
|---|---|
| Input | n distinct points with integer coordinates |
| Output | true if they are all collinear |
| Key Insight | The first two points fix the line; test every other point with a cross product |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Make a straight line" | Collinearity test |
| Coordinates can be vertical | Avoid slopes with division |
| Many points | Compare each against one reference line |

---

## 3. Understand the Problem

Two distinct points always define a line. So take the first two points as the reference line, then check every other point against it. A point P is on the line through A and B when the cross product of AB and AP is zero.

> **Analogy: Fence Posts Along a String**
> 
> Stretch a string between the first two fence posts. Every other post must touch the string. The cross product checks whether a post is off the string, and by how much.

---

## 4. Understand with Examples

### Example: [[1,2],[2,3],[3,4],...]

AB = (1, 1). For (3, 4), AP = (2, 2). 1 * 2 - 1 * 2 = 0. Every point gives 0, so true.

### Example: [[1,1],[2,2],[3,4],...]

AB = (1, 1). For (3, 4), AP = (2, 3). 1 * 3 - 1 * 2 = 1 != 0, so false.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The line is fixed by any two distinct points; the first two are convenient.  
>   
> Observation 2: Slopes divide by dx, which is 0 for vertical lines.  
>   
> Observation 3: Cross multiplying gives an exact integer test.

One pass with an integer test solves it.

---

## 6. Brute Force Solution

Compute the slope between every consecutive pair of points as a floating point number (infinity for vertical pairs) and check that all slopes are equal.

**python**

```python
def check_straight_line(coordinates):
    def slope(a, b):
        if a[0] == b[0]:
            return float("inf")
        return (b[1] - a[1]) / (b[0] - a[0])

    first = slope(coordinates[0], coordinates[1])
    for i in range(1, len(coordinates) - 1):
        if slope(coordinates[i], coordinates[i + 1]) != first:
            return False
    return True
```

**java**

```java
class Solution {
    private double slope(int[] a, int[] b) {
        if (a[0] == b[0]) return Double.POSITIVE_INFINITY;
        return (double) (b[1] - a[1]) / (b[0] - a[0]);
    }

    public boolean checkStraightLine(int[][] c) {
        double first = slope(c[0], c[1]);
        for (int i = 1; i + 1 < c.length; i++) {
            if (slope(c[i], c[i + 1]) != first) return false;
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    double slope(vector<int>& a, vector<int>& b) {
        if (a[0] == b[0]) return INFINITY;
        return (double)(b[1] - a[1]) / (b[0] - a[0]);
    }
public:
    bool checkStraightLine(vector<vector<int>>& c) {
        double first = slope(c[0], c[1]);
        for (int i = 1; i + 1 < (int)c.size(); i++) {
            if (slope(c[i], c[i + 1]) != first) return false;
        }
        return true;
    }
};
```

### Why the code is written this way

- Collinear points have the same slope between any two of them.
- Vertical pairs are mapped to infinity to avoid division by zero.
- Any slope that differs proves the points are not on one line.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1).

**Limitation:** floating point division can round two different slopes to the same double or two equal slopes to slightly different doubles. It also needs a special case for vertical lines.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Fix A = points[0] and B = points[1]. For every point P, check (B.x - A.x) * (P.y - A.y) == (B.y - A.y) * (P.x - A.x). This is the slope equality multiplied out, exact in integers and valid for vertical lines.

An integer cross product against the first two points is exact and handles every direction.

---

## 9. Optimized Solution

### Dry run for coordinates = [[1,1],[2,2],[3,4]]

| P | dx * (P.y - A.y) | dy * (P.x - A.x) | Equal? |
|---|---|---|---|
| (1,1) | 1 * 0 = 0 | 1 * 0 = 0 | yes |
| (2,2) | 1 * 1 = 1 | 1 * 1 = 1 | yes |
| (3,4) | 1 * 3 = 3 | 1 * 2 = 2 | no, return false |

**python**

```python
def check_straight_line(coordinates):
    (x0, y0), (x1, y1) = coordinates[0], coordinates[1]
    dx, dy = x1 - x0, y1 - y0
    for x, y in coordinates:
        if dx * (y - y0) != dy * (x - x0):
            return False
    return True
```

**java**

```java
class Solution {
    public boolean checkStraightLine(int[][] c) {
        int x0 = c[0][0], y0 = c[0][1];
        int dx = c[1][0] - x0, dy = c[1][1] - y0;
        for (int[] p : c) {
            if (dx * (p[1] - y0) != dy * (p[0] - x0)) return false;
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool checkStraightLine(vector<vector<int>>& c) {
        int x0 = c[0][0], y0 = c[0][1];
        int dx = c[1][0] - x0, dy = c[1][1] - y0;
        for (auto& p : c) {
            if (dx * (p[1] - y0) != dy * (p[0] - x0)) return false;
        }
        return true;
    }
};
```

### Why This Works

Since the points are distinct, A and B define a unique line. A point P lies on it exactly when vectors AB and AP are parallel, which is when their cross product dx * (P.y - A.y) - dy * (P.x - A.x) is zero. Checking every point verifies that all of them are on that one line.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Floating point slopes | O(n) | O(1) | Fragile on precision and vertical lines. |
| Integer cross product | O(n) | O(1) | Recommended. |

---

## 11. Key Takeaways

Collinearity of many points is just the three point test repeated with a fixed reference pair. Keep everything in integers with cross products.

### Common Mistakes

- Dividing by dx and crashing on vertical lines.
- Comparing doubles for equality.
- Using two points that are equal as the reference line (ruled out here because points are distinct).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Exactly two points | Always true. |
| Vertical line | dx = 0, the check becomes P.x == x0. |
| Horizontal line | dy = 0, the check becomes P.y == y0. |

### Interview Tips

Mention that the products stay within about 4 * 10^8 for these limits, so 32 bit integers are safe. Checking overflow ranges is a good habit.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find the largest number of points on any one line"**, think: Max Points on a Line, grouping points by reduced slope from each anchor point.

### Interview Follow-up Questions

- How would you find the maximum number of collinear points (Max Points on a Line)?
- How would you test collinearity in 3D?
- What if the points may contain duplicates?

### Pattern Connections

- Valid Boomerang (three point version).
- Max Points on a Line (grouping by slope).
- Minimum Lines to Represent a Line Chart (counting slope changes).

> **Complexity Summary**
> 
> Both run in O(n); the cross product version is exact and needs no special cases.

---

## 12. Final Summary

- **Pattern:** collinearity with cross products.
- **Reference:** the first two points.
- **Test:** dx * (y - y0) == dy * (x - x0).
- **Time:** O(n); **Space:** O(1).

---

# Practice in the code editor

## Problem

You are given an array coordinates, coordinates[i] = [x, y], where [x, y] represents the coordinate of a point. Check if these points make a straight line in the XY plane.

All points must lie on one common line. Vertical lines are allowed.

Input format: the first line is n. Each of the next n lines has two integers x and y.

Output format: print true or false.

## Examples

**Example 1**

```
Input:  coordinates = [[1,2],[2,3],[3,4],[4,5],[5,6],[6,7]]
Output: true
```

Every point lies on the line y = x + 1.
**Example 2**

```
Input:  coordinates = [[1,1],[2,2],[3,4],[4,5],[5,6],[7,7]]
Output: false
```

The point (3, 4) is not on the line through (1, 1) and (2, 2).

## Constraints

- `2 <= coordinates.length <= 1000`
- `coordinates[i].length == 2`
- `-10^4 <= coordinates[i][0], coordinates[i][1] <= 10^4`
- `coordinates contains no duplicate point.`

## Hints

<details><summary>Hint 1</summary>

The first two points define the line.

</details>

<details><summary>Hint 2</summary>

A point (x, y) is on it when (x1 - x0) * (y - y0) == (y1 - y0) * (x - x0).

</details>

<details><summary>Hint 3</summary>

Use multiplication, not division, so vertical lines work.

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
6
1 2
2 3
3 4
4 5
5 6
6 7
```

Expected output:

```
true
```
**Test 2**

Input:

```
6
1 1
2 2
3 4
4 5
5 6
7 7
```

Expected output:

```
false
```

