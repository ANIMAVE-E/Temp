# Line Reflection

Difficulty: **Intermediate** · Level 2 · 6 min read · Tags: math, geometry, hash table · Category: Maths Geometry

> Brute force to optimized: searching the whole list for each mirror point versus looking every mirror up in a hash set.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/line-reflection  
Code editor: https://algorithmxlr8.io/solve-dsa/line-reflection

## 1. Problem Statement

**Problem Summary:** Decide whether some vertical line x = c maps the set of points onto itself when every point is reflected across it.

| Aspect | Detail |
|---|---|
| Input | n points with integer coordinates, possibly repeated |
| Output | true if a vertical mirror line exists |
| Key Insight | The only possible line is halfway between the smallest and the largest x |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Line parallel to the y-axis" | Only x changes under reflection, y stays the same |
| "Set is the same" after reflecting | Every point needs its mirror partner in the set |
| "Better than O(n^2)" | Replace the partner search with a hash set lookup |

---

## 3. Understand the Problem

Reflecting across x = c sends (x, y) to (2c - x, y). The leftmost point must land on the rightmost x, and the rightmost must land on the leftmost, so 2c is forced to be minX + maxX. Once the line is fixed, the answer is true exactly when every point (x, y) has its partner (minX + maxX - x, y) in the set. Using the sum s = minX + maxX keeps everything in integers even when the line is at a half integer.

> **Analogy: Folding a Paper**
> 
> Mark the points on a sheet of paper and fold it along one vertical crease. The crease has to sit halfway between the leftmost and rightmost marks, otherwise the outer marks hang over nothing. The answer is true when every mark lands on another mark after the fold.

---

## 4. Understand with Examples

### Example: points = [[1,1],[-1,1]]

minX = -1, maxX = 1, so s = 0. (1, 1) needs (-1, 1), which is present, and (-1, 1) needs (1, 1). The answer is true with the line x = 0.

### Example: points = [[0,0],[4,0],[1,2],[3,2],[2,7],[1,5]]

s = 0 + 4 = 4, so the line is x = 2. Every point has its partner except (1, 5), whose partner (3, 5) is missing. The answer is false.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Reflection over a vertical line keeps y and changes x to s - x where s = 2c.  
>   
> Observation 2: The leftmost and rightmost x values must swap, so s must equal minX + maxX.  
>   
> Observation 3: Points on the line itself are their own partners, and repeated points do not change the set.

So there is one candidate line and the work is only to check every partner quickly.

---

## 6. Brute Force Solution

Compute s = minX + maxX. For every point (x, y), scan the whole list looking for a point (s - x, y). If some point has no partner, return false.

**python**

```python
def is_reflected(points):
    s = min(x for x, _ in points) + max(x for x, _ in points)
    for x, y in points:
        if not any(a == s - x and b == y for a, b in points):
            return False
    return True
```

**java**

```java
class Solution {
    public boolean isReflected(int[][] points) {
        int minX = Integer.MAX_VALUE, maxX = Integer.MIN_VALUE;
        for (int[] p : points) {
            minX = Math.min(minX, p[0]);
            maxX = Math.max(maxX, p[0]);
        }
        int s = minX + maxX;
        for (int[] p : points) {
            boolean found = false;
            for (int[] q : points) {
                if (q[0] == s - p[0] && q[1] == p[1]) {
                    found = true;
                    break;
                }
            }
            if (!found) return false;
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
    bool isReflected(vector<vector<int>>& points) {
        int minX = INT_MAX, maxX = INT_MIN;
        for (auto& p : points) {
            minX = min(minX, p[0]);
            maxX = max(maxX, p[0]);
        }
        int s = minX + maxX;
        for (auto& p : points) {
            bool found = false;
            for (auto& q : points) {
                if (q[0] == s - p[0] && q[1] == p[1]) {
                    found = true;
                    break;
                }
            }
            if (!found) return false;
        }
        return true;
    }
};
```

### Why the code is written this way

- The line is fixed by the extreme x values, so only one line needs to be tested.
- Storing s = 2c instead of c avoids fractions when the line is at a half integer.
- A point on the line finds itself as its own partner, which is correct.
- With |x| <= 10^8 the sum s stays far inside the int range.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2), since each point may scan the whole list.  
> **Space:** O(1).

**Limitation:** for n = 10^4 points the nested scan does up to 10^8 comparisons, which is exactly what the follow up asks us to beat.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The slow part is asking "is (s - x, y) in the list?" with a linear scan. A hash set answers that question in O(1) on average. Insert every point once, which also merges repeated points as the set definition requires, then check each partner with a lookup.

One pass for minX and maxX, one pass to fill a hash set, one pass to check partners: O(n) time.

---

## 9. Optimized Solution

### Dry run for points = [[0,0],[4,0],[1,2],[3,2],[2,7],[1,5]] (s = 0 + 4 = 4)

| Point (x, y) | Partner (s - x, y) | In set? |
|---|---|---|
| (0, 0) | (4, 0) | yes |
| (4, 0) | (0, 0) | yes |
| (1, 2) | (3, 2) | yes |
| (3, 2) | (1, 2) | yes |
| (2, 7) | (2, 7) | yes, it is on the line x = 2 |
| (1, 5) | (3, 5) | no, return false |

**python**

```python
def is_reflected(points):
    seen = {(x, y) for x, y in points}
    s = min(x for x, _ in points) + max(x for x, _ in points)
    return all((s - x, y) in seen for x, y in points)
```

**java**

```java
import java.util.*;

class Solution {
    private long key(long x, long y) {
        return x * 1_000_000_000L + y;
    }

    public boolean isReflected(int[][] points) {
        long minX = Long.MAX_VALUE, maxX = Long.MIN_VALUE;
        Set<Long> seen = new HashSet<>();
        for (int[] p : points) {
            minX = Math.min(minX, p[0]);
            maxX = Math.max(maxX, p[0]);
            seen.add(key(p[0], p[1]));
        }
        long s = minX + maxX;
        for (int[] p : points) {
            if (!seen.contains(key(s - p[0], p[1]))) return false;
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
    long long key(long long x, long long y) {
        return x * 1000000000LL + y;
    }
public:
    bool isReflected(vector<vector<int>>& points) {
        long long minX = LLONG_MAX, maxX = LLONG_MIN;
        unordered_set<long long> seen;
        for (auto& p : points) {
            minX = min(minX, (long long) p[0]);
            maxX = max(maxX, (long long) p[0]);
            seen.insert(key(p[0], p[1]));
        }
        long long s = minX + maxX;
        for (auto& p : points) {
            if (!seen.count(key(s - p[0], p[1]))) return false;
        }
        return true;
    }
};
```

### Why This Works

The extreme points force the line to x = (minX + maxX) / 2, so s = minX + maxX is the only candidate. A reflection maps the set onto itself exactly when every point's partner (s - x, y) is in the set, and checking every point covers both directions because the partner of the partner is the point itself. In Java and C++ each point is packed into one 64 bit key x * 10^9 + y; since |y| <= 10^8 is far smaller than 10^9 / 2, different points never share a key.

> **Time and Space Complexity**
> 
> **Time:** O(n) on average.  
> **Space:** O(n) for the hash set.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Linear search for each partner | O(n^2) | O(1) | Fine for small n only. |
| Sort and compare with two pointers | O(n log n) | O(n) | Works but is fiddly with ties. |
| Hash set of points | O(n) | O(n) | Recommended. |

---

## 11. Key Takeaways

When a symmetry must map a set onto itself, the extreme elements fix the symmetry, and a hash set checks every partner in constant time.

### Common Mistakes

- Dividing minX + maxX by 2 in integers, which breaks lines like x = 0.5.
- Counting repeated points as a multiset, which wrongly returns false for [[-16,1],[16,1],[16,1]].
- Using x * y or x + y as a hash key, which merges different points.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single point | true, the line passes through it. |
| All points on the same vertical line | true, every point is its own partner. |
| Repeated points | They count once, so [[-16,1],[16,1],[16,1]] is true. |
| Line at a half integer | Points (0, 5) and (1, 5) give s = 1, the line x = 0.5, true. |

### Interview Tips

Say early that you will work with s = 2c instead of c. It removes every fraction and shows you have thought about lines at half integers.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"what about a horizontal mirror, or any line"**, think: swap the roles of x and y for a horizontal line; for any line, the centroid of the set must lie on it, which limits the candidates.

### Interview Follow-up Questions

- How would you check symmetry across a horizontal line?
- How would the answer change if points were a multiset and copies had to pair up?
- How would you do it in O(1) extra space after sorting?

### Pattern Connections

- Check If It Is a Straight Line (exact integer geometry).
- Max Points on a Line (hashing geometric keys).
- Valid Boomerang (cross products and collinearity).

> **Complexity Summary**
> 
> Scanning for each partner is quadratic; hashing every point makes each partner check constant time, for linear work overall.

---

## 12. Final Summary

- **Pattern:** symmetry check with a hash set.
- **Step 1:** s = minX + maxX fixes the only possible line.
- **Step 2:** every (x, y) must have (s - x, y) in the set.
- **Time:** O(n); **Space:** O(n).

---

# Practice in the code editor

## Problem

Given n points on a 2D plane, find if there is such a line parallel to the y-axis that reflects the given points symmetrically.

In other words, answer whether or not if there exists a line that after reflecting all points over the given line, the original points' set is the same as the reflected ones.

Note that there can be repeated points.

Reflecting the point (x, y) over the vertical line x = c gives the point (2c - x, y). The line may sit at a half integer position, such as x = 0.5. Because the comparison is between sets of points, a repeated point counts the same as a single copy of it.

Input format: the first line is n. Each of the next n lines has two integers x and y, the coordinates of one point.

Output format: print true if such a line exists, otherwise print false.

Follow up: Could you do better than O(n^2)?

## Examples

**Example 1**

```
Input:  points = [[1,1],[-1,1]]
Output: true
```

We can choose the line x = 0.
**Example 2**

```
Input:  points = [[1,1],[-1,-1]]
Output: false
```

We can't choose a line.

## Constraints

- `n == points.length`
- `1 <= n <= 10^4`
- `-10^8 <= points[i][j] <= 10^8`

## Hints

<details><summary>Hint 1</summary>

Find the smallest and the largest x value among all points.

</details>

<details><summary>Hint 2</summary>

If a line exists, it must be x = (minX + maxX) / 2, so every point (x, y) needs the partner (minX + maxX - x, y). Work with the sum minX + maxX to avoid halves.

</details>

<details><summary>Hint 3</summary>

Put every point in a hash set, then check each partner in O(1) time.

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
2
1 1
-1 1
```

Expected output:

```
true
```
**Test 2**

Input:

```
2
1 1
-1 -1
```

Expected output:

```
false
```

