# Valid Boomerang

Difficulty: **Beginner** · Level 1 · 5 min read · Tags: math, geometry · Category: Maths Geometry

> Brute force to optimized: comparing slopes with division versus a single integer cross product.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/valid-boomerang  
Code editor: https://algorithmxlr8.io/solve-dsa/valid-boomerang

## 1. Problem Statement

**Problem Summary:** Return true if three points are pairwise distinct and do not all lie on one straight line.

| Aspect | Detail |
|---|---|
| Input | Three points with integer coordinates |
| Output | true if they form a boomerang (a real triangle) |
| Key Insight | Zero cross product means collinear or repeated points |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Not in a straight line" | Collinearity test with a cross product |
| Integer coordinates | Avoid floating point slopes |
| Distinct points also required | The cross product covers this case too |

---

## 3. Understand the Problem

Three points form a proper triangle only if they are not collinear. The usual slope comparison needs division and breaks on vertical lines. The cross product of the vectors from point 1 to point 2 and from point 1 to point 3 equals twice the signed area of the triangle. It is zero exactly when the points are collinear, including the case where two points coincide.

> **Analogy: A Tent With Three Poles**
> 
> A tent stands only if its three poles are not in one line. If they are in a line, or two poles are in the same hole, the cloth has no area to stretch over. The cross product measures that area.

---

## 4. Understand with Examples

### Example: points = [[1,1],[2,3],[3,2]]

Cross = (2 - 1) * (2 - 1) - (3 - 1) * (3 - 1) = 1 - 4 = -3, not zero, so true.

### Example: points = [[1,1],[2,2],[3,3]]

Cross = 1 * 2 - 1 * 2 = 0, so false.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Slopes (y2 - y1) / (x2 - x1) fail when x2 = x1.  
>   
> Observation 2: Comparing a / b == c / d can be done as a * d == b * c, with no division.  
>   
> Observation 3: That cross multiplication is exactly the cross product.

A single integer expression decides the answer.

---

## 6. Brute Force Solution

Check that all three points are different. Then compute the slopes from point 1 to point 2 and from point 1 to point 3 as floating point numbers, treating vertical lines specially, and say the points are collinear if the slopes are equal.

**python**

```python
def is_boomerang(points):
    (x1, y1), (x2, y2), (x3, y3) = points
    if (x1, y1) == (x2, y2) or (x1, y1) == (x3, y3) or (x2, y2) == (x3, y3):
        return False

    def slope(ax, ay, bx, by):
        if ax == bx:
            return float("inf")
        return (by - ay) / (bx - ax)

    return slope(x1, y1, x2, y2) != slope(x1, y1, x3, y3)
```

**java**

```java
class Solution {
    private double slope(int ax, int ay, int bx, int by) {
        if (ax == bx) return Double.POSITIVE_INFINITY;
        return (double) (by - ay) / (bx - ax);
    }

    public boolean isBoomerang(int[][] p) {
        for (int i = 0; i < 3; i++)
            for (int j = i + 1; j < 3; j++)
                if (p[i][0] == p[j][0] && p[i][1] == p[j][1]) return false;
        return slope(p[0][0], p[0][1], p[1][0], p[1][1]) != slope(p[0][0], p[0][1], p[2][0], p[2][1]);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    double slope(int ax, int ay, int bx, int by) {
        if (ax == bx) return INFINITY;
        return (double)(by - ay) / (bx - ax);
    }
public:
    bool isBoomerang(vector<vector<int>>& p) {
        for (int i = 0; i < 3; i++)
            for (int j = i + 1; j < 3; j++)
                if (p[i] == p[j]) return false;
        return slope(p[0][0], p[0][1], p[1][0], p[1][1]) != slope(p[0][0], p[0][1], p[2][0], p[2][1]);
    }
};
```

### Why the code is written this way

- Distinctness is checked separately because equal points make slopes meaningless.
- A vertical line gets an infinite slope instead of dividing by zero.
- Equal slopes from the same starting point mean the points are on one line.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(1).  
> **Space:** O(1).

**Limitation:** it relies on floating point division and special cases. With larger coordinates, slightly different slopes could compare equal or equal slopes could differ by rounding.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Cross multiply the slope comparison: (y2 - y1) / (x2 - x1) == (y3 - y1) / (x3 - x1) becomes (y2 - y1) * (x3 - x1) == (y3 - y1) * (x2 - x1). That is the cross product, which is exact with integers, needs no special case for vertical lines, and is zero when any two points coincide.

One integer cross product replaces slopes, special cases and the distinctness check.

---

## 9. Optimized Solution

### Dry run for points = [[1,1],[2,3],[3,2]]

| Term | Value |
|---|---|
| x2 - x1, y2 - y1 | 1, 2 |
| x3 - x1, y3 - y1 | 2, 1 |
| Cross = 1 * 1 - 2 * 2 | -3 |
| Cross != 0 | true |

**python**

```python
def is_boomerang(points):
    (x1, y1), (x2, y2), (x3, y3) = points
    return (x2 - x1) * (y3 - y1) - (y2 - y1) * (x3 - x1) != 0
```

**java**

```java
class Solution {
    public boolean isBoomerang(int[][] p) {
        return (p[1][0] - p[0][0]) * (p[2][1] - p[0][1]) - (p[1][1] - p[0][1]) * (p[2][0] - p[0][0]) != 0;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool isBoomerang(vector<vector<int>>& p) {
        return (p[1][0] - p[0][0]) * (p[2][1] - p[0][1]) - (p[1][1] - p[0][1]) * (p[2][0] - p[0][0]) != 0;
    }
};
```

### Why This Works

The cross product of vectors AB and AC equals twice the signed area of triangle ABC. The area is zero exactly when C lies on the line through A and B, and also when any two points coincide, because then one of the vectors is zero or the two vectors are equal. So the cross product is non zero exactly for a valid boomerang.

> **Time and Space Complexity**
> 
> **Time:** O(1).  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Floating point slopes | O(1) | O(1) | Works here, but fragile. |
| Integer cross product | O(1) | O(1) | Recommended: exact and one line. |

---

## 11. Key Takeaways

Whenever you are tempted to compare slopes, cross multiply instead. The cross product is the standard exact tool for collinearity and orientation tests.

### Common Mistakes

- Dividing by zero on vertical lines.
- Comparing floating point slopes with ==.
- Forgetting the distinct points rule when using slopes.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Two equal points | Cross product is 0, so false. |
| Vertical line x = 0 | Cross product is 0, so false, with no division. |
| Right triangle | Cross product is non zero, so true. |

### Interview Tips

Say "the cross product is twice the triangle area". It is a memorable one line justification.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"check many points for collinearity"**, think: Check If It Is a Straight Line, comparing every point against the first two with the same cross product.

### Interview Follow-up Questions

- How would you check whether n points are collinear?
- How do you tell whether three points turn clockwise or counterclockwise?
- How would you compute the triangle's area?

### Pattern Connections

- Check If It Is a Straight Line (many points).
- Largest Triangle Area (cross product as area).
- Erect the Fence (orientation tests in convex hulls).

> **Complexity Summary**
> 
> Both are O(1); the cross product is exact and simpler.

---

## 12. Final Summary

- **Pattern:** geometry with cross products.
- **Formula:** (x2 - x1)(y3 - y1) - (y2 - y1)(x3 - x1).
- **Answer:** true when it is non zero.
- **Time:** O(1).

---

# Practice in the code editor

## Problem

Given an array points where points[i] = [xi, yi] represents a point on the X-Y plane, return true if these points are a boomerang.

A boomerang is a set of three points that are all distinct and not in a straight line.

Input format: three lines, each with two integers x and y.

Output format: print true or false.

## Examples

**Example 1**

```
Input:  points = [[1,1],[2,3],[3,2]]
Output: true
```

The three points are distinct and do not lie on one line.
**Example 2**

```
Input:  points = [[1,1],[2,2],[3,3]]
Output: false
```

All three points lie on the line y = x.

## Constraints

- `points.length == 3`
- `points[i].length == 2`
- `0 <= xi, yi <= 100`

## Hints

<details><summary>Hint 1</summary>

Three points are on one line exactly when the triangle they form has zero area.

</details>

<details><summary>Hint 2</summary>

Twice the area is the cross product (x2 - x1) * (y3 - y1) - (y2 - y1) * (x3 - x1).

</details>

<details><summary>Hint 3</summary>

If two points are equal the cross product is also 0, so one check handles both rules.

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
1 1
2 3
3 2
```

Expected output:

```
true
```
**Test 2**

Input:

```
1 1
2 2
3 3
```

Expected output:

```
false
```

