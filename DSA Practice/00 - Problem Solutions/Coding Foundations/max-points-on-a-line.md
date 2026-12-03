# Max Points on a Line

Difficulty: **Advanced** · Level 3 · 12 min read · Tags: math, hash-table · Category: Coding Foundations

> Brute force to optimized: cross-product triple-checking versus anchor-and-slope grouping, then a fraction-based fix for a real floating point correctness bug.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/max-points-on-a-line  
Code editor: https://algorithmxlr8.io/solve-dsa/max-points-on-a-line

## 1. Problem Statement

**Problem Summary:** Given a list of points on a 2D plane, find the largest number of points that all lie on a single straight line at the same time.

![](../images/max-points-on-a-line/1784754783427-249579757.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given points on a 2D plane, find the largest number of them that all lie on a single straight line at the same time. |
| Input | points, an array of [x, y] integer coordinate pairs. |
| Output | An integer, the maximum number of collinear points. |
| Constraints | 1 <= points.length <= 300, each point has integer coordinates, and duplicate coordinates may appear among the points. |
| Requirements | The input array is read only, never mutated. There is no output-order concept to preserve beyond the single numeric answer itself. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Fixing an anchor point and grouping every other point by direction relative to it, using reduced integer fractions instead of floating point slopes to avoid a real precision bug. |
| Difficulty | Advanced |
| Tags | Math, Hash Table |
| Interview Focus | Recognizing the anchor-and-group technique, knowing that floating point slope equality is unreliable, and applying the gcd based fraction reduction fix. |

---

## 3. Understand the Problem

Given a list of **points** on a 2D plane, find the largest number of points that all lie on a single straight line at the same time.

> **Analogy: Sliding a Ruler Across a Page of Dots**
> 
> Picture a page covered in scattered dots, and a ruler that can be placed anywhere and rotated to any angle. The goal is to find the one placement of the ruler that touches the **most dots at once**. Rather than trying every possible angle by hand, a smarter approach is to anchor the ruler on one dot at a time and check, for every other dot, exactly which direction it sits in, dots sharing the same direction from the anchor automatically line up together.

![](../images/max-points-on-a-line/1784641180324-470612337.png)

*Anchor on one point, group the rest by the direction they sit in*

---

## 4. Understand with Examples

### Example: points = [1,1], [2,2], [3,3]

| Points | On the same line? | Why |
|---|---|---|
| (1,1), (2,2), (3,3) | Yes, all three sit on the line y = x | Each point's y-coordinate always equals its x-coordinate, the defining property of the line y = x. |

All 3 points are collinear, so the answer is **3**.

### Example: points = [0,0], [1,1], [2,2], [3,1]

| Points | On the same line? | Why |
|---|---|---|
| (0,0), (1,1), (2,2) | Yes, on y = x | Each of these three also satisfies y equals x. |
| (3,1) | No, it does not fit that line | Its y-coordinate, 1, does not equal its x-coordinate, 3, so it falls off the line y = x. |

The best line still only covers 3 points, giving **3**, with (3,1) left out.

### Example: a single point, or exactly two points

Any 1 or 2 points are trivially considered to lie on a common line, since a line can always be drawn through 1 or 2 points, so the answer is simply the number of points given.

---

## 5. How Should We Think?

Before writing any code, it helps to reason about what "collinear" really depends on.

> 💡 **How Should We Think?**
> 
> Observation 1: Three points are collinear exactly when the direction from the first to the second matches the direction from the first to the third, no rotation or measurement needed, just a direction comparison.  
>   
> Observation 2: If one point is fixed as an anchor, every other point has some direction relative to it, and any two points sharing that exact same direction from the anchor automatically lie on the same line through the anchor.  
>   
> Observation 3: This means the whole problem, for one anchor, reduces to grouping every other point by its direction from that anchor and finding the largest group, repeated once per possible anchor.  
>   
> Observation 4: Representing direction as a floating point slope seems natural, but floating point division can round two mathematically identical directions into two slightly different numbers, so representing direction as a reduced whole number ratio instead avoids that risk entirely.

That reasoning alone already sketches the whole approach: anchor, group by direction, and be careful how "direction" is represented.

---

## 6. Brute Force Solution

The most direct approach is to check every possible pair of points, and for each pair, test every other point to see whether it also lies on the same line, using the cross product to test collinearity without ever dividing.

### Step by step algorithm

- For every pair of points i and j.
- Start a count at 2, for the pair itself.
- For every other point k, check whether the cross product formed by i, j, and k is zero, which means all three are collinear.
- If so, increase the count.
- Track the largest count seen across every pair.

![](../images/max-points-on-a-line/1784641182494-598519127.png)

*Brute force flow: check every third point against every pair using the cross product*

**python**

```python
def max_points(points):
    n = len(points)
    if n <= 2:
        return n                        # any 2 or fewer points are trivially "on a line"
    max_count = 2
    for i in range(n):
        for j in range(i + 1, n):
            count = 2                     # the pair itself always counts as 2
            for k in range(n):
                if k == i or k == j:
                    continue
                # cross product is zero exactly when i, j, k are collinear, no division needed
                cross = (points[j][0] - points[i][0]) * (points[k][1] - points[i][1]) - \
                        (points[j][1] - points[i][1]) * (points[k][0] - points[i][0])
                if cross == 0:
                    count += 1              # point k lies on the same line as i and j
            max_count = max(max_count, count)
    return max_count


if __name__ == "__main__":
    points = [[1, 1], [2, 2], [3, 3]]
    print(max_points(points))
```

**java**

```java
import java.util.*;

public class Main {
    int maxPoints(int[][] points) {
        int n = points.length;
        if (n <= 2) {
            return n;                          // any 2 or fewer points are trivially "on a line"
        }
        int maxCount = 2;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                int count = 2;                   // the pair itself always counts as 2
                for (int k = 0; k < n; k++) {
                    if (k == i || k == j) {
                        continue;
                    }
                    // cross product is zero exactly when i, j, k are collinear, no division needed
                    long cross = (long) (points[j][0] - points[i][0]) * (points[k][1] - points[i][1])
                               - (long) (points[j][1] - points[i][1]) * (points[k][0] - points[i][0]);
                    if (cross == 0) {
                        count++;                     // point k lies on the same line as i and j
                    }
                }
                maxCount = Math.max(maxCount, count);
            }
        }
        return maxCount;
    }

    public static void main(String[] args) {
        int[][] points = {{1, 1}, {2, 2}, {3, 3}};
        Main solution = new Main();
        System.out.println(solution.maxPoints(points));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxPoints(vector<vector<int>>& points) {
    int n = points.size();
    if (n <= 2) {
        return n;                          // any 2 or fewer points are trivially "on a line"
    }
    int maxCount = 2;
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            int count = 2;                   // the pair itself always counts as 2
            for (int k = 0; k < n; k++) {
                if (k == i || k == j) {
                    continue;
                }
                // cross product is zero exactly when i, j, k are collinear, no division needed
                long long cross = (long long)(points[j][0] - points[i][0]) * (points[k][1] - points[i][1])
                                 - (long long)(points[j][1] - points[i][1]) * (points[k][0] - points[i][0]);
                if (cross == 0) {
                    count++;                     // point k lies on the same line as i and j
                }
            }
            maxCount = max(maxCount, count);
        }
    }
    return maxCount;
}

int main() {
    vector<vector<int>> points = {{1, 1}, {2, 2}, {3, 3}};
    cout << maxPoints(points) << endl;
    return 0;
}
```

### Why the code is written this way

- The cross product formula tests collinearity using only multiplication and subtraction, with no division and therefore no floating point risk at all in this brute force version.
- count starts at 2 for every pair, since the pair itself, i and j, always trivially counts as 2 points on whatever line is being considered.
- The n <= 2 special case is handled before the main loops begin, since any 1 or 2 points are trivially collinear and the triple-nested loop logic below assumes at least 3 points exist to compare.

---

## 7. Analyze the Brute Force

This works because the cross product of two direction vectors is exactly zero when the three points involved are collinear, a reliable test that never requires dividing by anything.

> **Time and Space Complexity**
> 
> **Time:** O(n cubed), checking every pair of points, and for each pair, every other point.  
> **Space:** O(1).

**Limitation:** re-testing every pair from scratch against every other point repeats a huge amount of work. A cleaner approach is to fix **one** point at a time and look at the direction from it to every other point, points sharing the exact same direction from that anchor are automatically collinear with it, and can all be grouped together in one pass instead of tested pair by pair.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every pair against every third point works but is wasteful: the same underlying question, whether point k lines up with the direction between some anchor and point k, keeps getting re-derived from scratch for every different pair.  
>   
> What stays fixed if one point is chosen as an anchor: the anchor's own position, letting every other point's relationship to it be described by a single direction, computed once per point rather than once per pair.  
>   
> Can points be grouped by that direction instead of compared pair by pair: yes, points sharing the exact same direction from the anchor are automatically all collinear with each other and with the anchor.  
>   
> What is the largest line through this anchor: the size of the largest such direction group, plus the anchor itself.  
>   
> The core idea: for each point as an anchor, group every other point by its direction, its slope, from that anchor, and track the largest group.

For each point used as an anchor, compute the **slope** from that anchor to every other point, and group points by matching slope using a hash map. The largest group found, plus the anchor point itself, gives the most points collinear through that anchor. Repeat for every possible anchor and keep the largest result.

---

## 9. Optimized Solution

Fix each point in turn as the anchor. For every other point, compute the change in x and y, and derive a slope (using a floating point division, treating a vertical line as infinity). Group points by that slope value, and track the largest group size for this anchor.

### Dry run for points = [1,1], [2,2], [3,3], anchored at (1,1)

| Other point | dx | dy | Slope | Why |
|---|---|---|---|---|
| (2,2) | 1 | 1 | 1.0 | The change in x and y are equal, giving a slope of exactly 1.0. |
| (3,3) | 2 | 2 | 1.0 | A different dx and dy, but the same ratio, so this point shares the exact same slope. |

Both other points share the slope 1.0, so the group size is 2, plus the anchor itself gives **3**.

![](../images/max-points-on-a-line/1784641184711-560612969.png)

*Optimized flow: group every other point by its floating point slope from the anchor*

**python**

```python
def max_points(points):
    n = len(points)
    if n <= 2:
        return n
    max_count = 1
    for i in range(n):
        slopes = {}                      # maps a slope value to how many points share it
        duplicates = 0
        local_max = 0
        for j in range(n):
            if i == j:
                continue
            dx = points[j][0] - points[i][0]
            dy = points[j][1] - points[i][1]
            if dx == 0 and dy == 0:
                duplicates += 1            # the exact same point appears twice
                continue
            slope = float('inf') if dx == 0 else dy / dx   # floating point division, precision risk
            slopes[slope] = slopes.get(slope, 0) + 1
            local_max = max(local_max, slopes[slope])
        max_count = max(max_count, local_max + duplicates + 1)
    return max_count


if __name__ == "__main__":
    points = [[1, 1], [2, 2], [3, 3]]
    print(max_points(points))
```

**java**

```java
import java.util.*;

public class Main {
    int maxPoints(int[][] points) {
        int n = points.length;
        if (n <= 2) {
            return n;
        }
        int maxCount = 1;
        for (int i = 0; i < n; i++) {
            Map<Double, Integer> slopes = new HashMap<>();  // maps a slope value to how many points share it
            int duplicates = 0;
            int localMax = 0;
            for (int j = 0; j < n; j++) {
                if (i == j) {
                    continue;
                }
                int dx = points[j][0] - points[i][0];
                int dy = points[j][1] - points[i][1];
                if (dx == 0 && dy == 0) {
                    duplicates++;                        // the exact same point appears twice
                    continue;
                }
                double slope = dx == 0 ? Double.POSITIVE_INFINITY : (double) dy / dx; // floating point, precision risk
                int updated = slopes.getOrDefault(slope, 0) + 1;
                slopes.put(slope, updated);
                localMax = Math.max(localMax, updated);
            }
            maxCount = Math.max(maxCount, localMax + duplicates + 1);
        }
        return maxCount;
    }

    public static void main(String[] args) {
        int[][] points = {{1, 1}, {2, 2}, {3, 3}};
        Main solution = new Main();
        System.out.println(solution.maxPoints(points));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxPoints(vector<vector<int>>& points) {
    int n = points.size();
    if (n <= 2) {
        return n;
    }
    int maxCount = 1;
    for (int i = 0; i < n; i++) {
        unordered_map<double, int> slopes;   // maps a slope value to how many points share it
        int duplicates = 0;
        int localMax = 0;
        for (int j = 0; j < n; j++) {
            if (i == j) {
                continue;
            }
            int dx = points[j][0] - points[i][0];
            int dy = points[j][1] - points[i][1];
            if (dx == 0 && dy == 0) {
                duplicates++;                          // the exact same point appears twice
                continue;
            }
            double slope = dx == 0 ? INFINITY : (double) dy / dx;  // floating point division, precision risk
            localMax = max(localMax, ++slopes[slope]);
        }
        maxCount = max(maxCount, localMax + duplicates + 1);
    }
    return maxCount;
}

int main() {
    vector<vector<int>> points = {{1, 1}, {2, 2}, {3, 3}};
    cout << maxPoints(points) << endl;
    return 0;
}
```

### Why This Works

This works because collinearity with a fixed anchor point is entirely determined by direction: two other points lie on the same line through the anchor exactly when the direction from the anchor to each of them is identical. Grouping every other point by that computed slope, and tracking the size of the largest group, directly counts the most points collinear through that specific anchor; repeating this once per anchor and keeping the overall largest result guarantees the true best line is found, since the best line must pass through at least one of the given points, which becomes the anchor for that check.

| Case | What Happens | Result |
|---|---|---|
| Two other points share the exact same slope from the anchor | They fall into the same group in the slope map | Both count toward the same potential line through the anchor |
| A point coincides exactly with the anchor, a duplicate coordinate | It is tracked separately as a duplicate, not given a slope at all | It is added to every group's final count, since a duplicate point lies on every line through that location |

### Code walkthrough

- Duplicate points, where dx and dy are both 0, are tracked in a separate duplicates counter rather than being given a slope, since a point at the exact same location as the anchor cannot meaningfully be assigned a direction, yet it does belong on every line through the anchor.
- A vertical line, where dx is 0 and dy is nonzero, is assigned the special slope value infinity specifically to avoid a division by zero, while still giving every point sharing that same vertical line an identical, matching key.
- local_max plus duplicates plus 1, for the anchor itself, is computed once per anchor, and the running maxCount only updates if this anchor's best line beats every anchor checked so far.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), a genuine complexity class improvement, one pass over every other point for each anchor.  
> **Space:** O(n), for the slope map at each anchor.

---

## 10. Further Optimization: Fraction Based Slopes, No Floating Point

Using a floating point division to represent a slope is a well known source of bugs in this exact problem. Two directions that are mathematically identical, like 1 divided by 3 and 2 divided by 6, can come out as **slightly different floating point values** due to rounding, causing them to be incorrectly placed in different groups and producing a wrong answer.

**The fix:** instead of dividing at all, reduce dx and dy to their simplest whole number ratio using their greatest common divisor, and use that exact pair of whole numbers as the grouping key. Two directions that are truly the same will always reduce to the exact same pair, with no rounding involved anywhere.

### Dry run for points = [1,1], [2,2], [3,3], anchored at (1,1)

| Other point | dx, dy | gcd | Reduced key | Why |
|---|---|---|---|---|
| (2,2) | 1, 1 | 1 | (1, 1) | dx and dy are already in their simplest form, since their gcd is 1. |
| (3,3) | 2, 2 | 2 | (1, 1) | Dividing both 2 and 2 by their gcd, 2, reduces this direction down to exactly the same key as the point above. |

Both directions reduce to the exact same key, (1, 1), grouped correctly with no floating point involved at any point, giving the same correct answer of **3**.

![](../images/max-points-on-a-line/1784641190670-207256453.png)

*Further optimization: reduce each direction to a whole number ratio, eliminating floating point entirely*

**python**

```python
from math import gcd

def max_points(points):
    n = len(points)
    if n <= 2:
        return n
    max_count = 1
    for i in range(n):
        slopes = {}                      # maps a reduced (dx, dy) direction to how many points share it
        duplicates = 0
        local_max = 0
        for j in range(n):
            if i == j:
                continue
            dx = points[j][0] - points[i][0]
            dy = points[j][1] - points[i][1]
            if dx == 0 and dy == 0:
                duplicates += 1
                continue
            g = gcd(dx, dy)              # reduce the direction to its simplest whole number form
            dx, dy = dx // g, dy // g
            if dx < 0:
                dx, dy = -dx, -dy          # normalize sign so opposite directions share one key
            key = (dx, dy)
            slopes[key] = slopes.get(key, 0) + 1
            local_max = max(local_max, slopes[key])
        max_count = max(max_count, local_max + duplicates + 1)
    return max_count


if __name__ == "__main__":
    points = [[1, 1], [2, 2], [3, 3]]
    print(max_points(points))
```

**java**

```java
import java.util.*;

public class Main {
    int gcdHelper(int a, int b) {
        return b == 0 ? a : gcdHelper(b, a % b);
    }

    int maxPoints(int[][] points) {
        int n = points.length;
        if (n <= 2) {
            return n;
        }
        int maxCount = 1;
        for (int i = 0; i < n; i++) {
            Map<String, Integer> slopes = new HashMap<>();  // maps a reduced direction key to how many points share it
            int duplicates = 0;
            int localMax = 0;
            for (int j = 0; j < n; j++) {
                if (i == j) {
                    continue;
                }
                int dx = points[j][0] - points[i][0];
                int dy = points[j][1] - points[i][1];
                if (dx == 0 && dy == 0) {
                    duplicates++;
                    continue;
                }
                int g = gcdHelper(Math.abs(dx), Math.abs(dy));  // reduce the direction to its simplest whole number form
                dx /= g;
                dy /= g;
                if (dx < 0) {
                    dx = -dx;
                    dy = -dy;                                     // normalize sign so opposite directions share one key
                }
                String key = dx + "," + dy;
                int updated = slopes.getOrDefault(key, 0) + 1;
                slopes.put(key, updated);
                localMax = Math.max(localMax, updated);
            }
            maxCount = Math.max(maxCount, localMax + duplicates + 1);
        }
        return maxCount;
    }

    public static void main(String[] args) {
        int[][] points = {{1, 1}, {2, 2}, {3, 3}};
        Main solution = new Main();
        System.out.println(solution.maxPoints(points));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int gcdHelper(int a, int b) {
    return b == 0 ? a : gcdHelper(b, a % b);
}

int maxPoints(vector<vector<int>>& points) {
    int n = points.size();
    if (n <= 2) {
        return n;
    }
    int maxCount = 1;
    for (int i = 0; i < n; i++) {
        map<pair<int, int>, int> slopes;   // maps a reduced (dx, dy) direction to how many points share it
        int duplicates = 0;
        int localMax = 0;
        for (int j = 0; j < n; j++) {
            if (i == j) {
                continue;
            }
            int dx = points[j][0] - points[i][0];
            int dy = points[j][1] - points[i][1];
            if (dx == 0 && dy == 0) {
                duplicates++;
                continue;
            }
            int g = gcdHelper(abs(dx), abs(dy));  // reduce the direction to its simplest whole number form
            dx /= g;
            dy /= g;
            if (dx < 0) {
                dx = -dx;
                dy = -dy;                            // normalize sign so opposite directions share one key
            }
            localMax = max(localMax, ++slopes[{dx, dy}]);
        }
        maxCount = max(maxCount, localMax + duplicates + 1);
    }
    return maxCount;
}

int main() {
    vector<vector<int>> points = {{1, 1}, {2, 2}, {3, 3}};
    cout << maxPoints(points) << endl;
    return 0;
}
```

### Code walkthrough

- The greatest common divisor of dx and dy is computed using their absolute values, since gcd is only meaningfully defined for non-negative numbers, even though dx or dy individually may be negative.
- Dividing both dx and dy by their gcd reduces the direction to its simplest whole number form, so any two directions that are truly identical, no matter how large the original coordinates were, always reduce to the exact same pair.
- Normalizing the sign, forcing dx to be non-negative and flipping dy's sign to match if needed, ensures that two exactly opposite directions, like (1,2) and (-1,-2), which represent the same line, are always mapped to the same key rather than being treated as different groups.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), the same order as the floating point version.  
> **Space:** O(n). This round is not about speed, it is a genuine **correctness** fix, eliminating a real source of wrong answers on inputs where floating point precision would otherwise fail.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (cross product triple check) | O(n cubed) | O(1) | Not applicable, single integer output | Correct and division free, but far too slow for larger point counts; expect a follow up asking for a faster approach. |
| Optimized (floating point slope grouping) | O(n squared) | O(n) | Not applicable, single integer output | Much faster, but carries a real correctness risk from floating point precision on certain inputs. |
| Further optimized (reduced integer fraction slopes) | O(n squared) | O(n) | Not applicable, single integer output | Best answer, same speed as the floating point version but with no precision risk at all. |

---

## 12. Key Takeaways

The core pattern here is fixing an **anchor point** and grouping everything else by direction relative to it, turning an O(n cubed) all-pairs-and-a-third-point check into an O(n squared) grouping problem. Equally important is the lesson that floating point comparisons are unreliable for exact equality checks, and reducing to a whole number fraction is the standard, safe fix whenever exact directions need to be compared.

### Common Mistakes

- Comparing floating point slopes directly for equality, which can silently produce wrong answers on certain inputs due to rounding.
- Forgetting to handle duplicate points, the exact same coordinates appearing more than once, which are collinear with every line through that location.
- Forgetting to normalize the sign of the reduced direction, without it, opposite directions like (1, 2) and (-1, -2) would be treated as different lines when they are actually the same.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| 0 or 1 points | Trivially returns that same count, since a line can always be drawn through 0 or 1 points with nothing to compare against. |
| Vertical lines, where the change in x is 0 | A plain slope calculation would divide by zero here, requiring a special case, a sentinel value like infinity, or the reduced fraction key (0, 1), to represent this direction safely. |
| Duplicate points at the exact same coordinates | Must be counted toward every line through that location, but do not themselves define a direction or belong to any particular slope group. |

### Interview Tips

This problem is one of the clearest real world demonstrations of why floating point should be avoided for exact comparisons. Proactively mentioning the floating point precision risk, and proposing the gcd based fraction fix without being asked, signals strong attention to correctness, not just getting a solution that passes the obvious test cases.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every triple"**, think: anchor on one point at a time and group the rest by direction.  
> If the interviewer says **"is floating point safe here"**, think: no, reduce dx and dy to a whole number ratio using their gcd instead.  
> If the interviewer says **"what about duplicate points"**, think: track them separately and add them to every group's count, since they never define their own direction.

### Interview Follow-up Questions

- Can you construct a concrete input where the floating point slope version would give a wrong answer?
- Why must the sign of the reduced (dx, dy) pair be normalized?
- How would you handle duplicate points if the problem asked for the maximum line through distinct points only?
- Can you extend this anchor-and-group technique to count collinear points in 3D space?
- What is the overall time complexity if there are many duplicate points among the input?

### Pattern Connections

- Any "compare directions or slopes for exact equality" problem, which should generally avoid floating point and prefer reduced integer ratios instead, the same fix applied here.
- Anchor-and-group techniques in general, fixing one element and grouping the rest by some derived relationship, which reappears in problems beyond geometry, like grouping strings by a canonical signature.
- Convex hull and other computational geometry problems, which share this problem's broader theme of reasoning about points, directions, and collinearity.
- GCD based normalization, which shows up whenever two ratios need to be compared for exact mathematical equality without rounding error, such as simplifying fractions in general.

> **Complexity Summary**
> 
> The brute force triple-checking approach runs in O(n cubed) time and O(1) space. The slope grouping approach, whether using floating point or reduced fractions, runs in O(n squared) time and O(n) space, a genuine complexity class improvement. The fraction based version is not faster than the floating point version, it exists to fix a real correctness bug that floating point precision can otherwise introduce.

---

## 13. Final Summary

- **Pattern:** fixing an anchor point and grouping every other point by direction relative to it, using reduced integer fractions instead of floating point slopes to avoid a real precision bug.
- **Core Idea:** two points share a line through a fixed anchor exactly when their direction from that anchor matches; grouping by direction, using a gcd-reduced, sign-normalized (dx, dy) pair as the key instead of a floating point slope, finds the largest such group correctly and without rounding risk.
- **Time:** O(n cubed) for the brute force, O(n squared) for both the floating point and fraction based grouping versions.
- **Space:** O(1) for the brute force, O(n) for both grouping versions.
- **Most Important Observation:** this problem's final optimization round is not about speed, both slope based versions run at the same O(n squared), it is a genuine correctness fix, since floating point equality is fundamentally unreliable for this exact use case.
- **Interview Difficulty:** the anchor-and-group idea itself is a moderate leap from the brute force, but proactively catching and fixing the floating point precision risk is what distinguishes a truly strong answer.
- **One line memory trick:** anchor on a point, group the rest by a gcd-reduced direction, never compare floating point slopes for exact equality.

---

# Practice in the code editor

## Problem

Given an array of points where points[i] = [xi, yi] represents a point on the X-Y plane, return the maximum number of points that lie on the same straight line.

A straight line can have any direction: horizontal, vertical, or slanted with any slope, including non-integer slopes. All the points are distinct. A single point always lies on some line, and any two distinct points always lie on one common line, so the answer is n when n is 1 or 2, and at least 2 otherwise.

To decide whether three points A, B and C are collinear without floating point error, you can compare cross products: they lie on one line exactly when (B.x - A.x) * (C.y - A.y) == (B.y - A.y) * (C.x - A.x).

Input format: The first line contains the integer n, the number of points. Each of the next n lines contains two integers x and y, the coordinates of one point.

Output format: Print a single integer, the maximum number of points on one straight line.

## Examples

**Example 1**

```
Input:  points = [[1,1],[2,2],[3,3]]
Output: 3
```

All three points lie on the line y = x.
**Example 2**

```
Input:  points = [[1,1],[3,2],[5,3],[4,1],[2,3],[1,4]]
Output: 4
```

The points (1,4), (2,3), (3,2) and (4,1) all lie on the line x + y = 5. No line passes through 5 of the points.
**Example 3**

```
Input:  points = [[1,1],[1,2],[1,3],[2,5]]
Output: 3
```

The points (1,1), (1,2) and (1,3) lie on the vertical line x = 1. The point (2,5) is not on it.

## Constraints

- `1 <= points.length <= 300`
- `points[i].length == 2`
- `-10^4 <= xi, yi <= 10^4`
- `All the points are unique`

## Hints

<details><summary>Hint 1</summary>

For any pair of points, you can describe the line through them by a slope. Points sharing the same slope relative to a fixed reference point lie on the same line as that point.

</details>

<details><summary>Hint 2</summary>

Fix one point at a time as the reference. For every other point, compute the slope from the reference to it, and group points by matching slope.

</details>

<details><summary>Hint 3</summary>

Avoid floating point slopes, since they can introduce precision errors. Represent a slope as a reduced (dx, dy) pair using the greatest common divisor, with a consistent sign convention so equivalent slopes always produce the identical key.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<pair<long long,long long>> points(n);
    for (int i = 0; i < n; i++) cin >> points[i].first >> points[i].second;

    // Write your solution here.
    // Print the maximum number of points that lie on the same straight line.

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
        long[][] points = new long[n][2];
        for (int i = 0; i < n; i++) {
            points[i][0] = sc.nextLong();
            points[i][1] = sc.nextLong();
        }

        // Write your solution here.
        // Print the maximum number of points that lie on the same straight line.
    }
}

```

**python**

```python
def main():
    n = int(input())
    points = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print the maximum number of points that lie on the same straight line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const points = [];
for (let i = 0; i < n; i++) {
  points.push(data[i + 1].split(/\s+/).map(Number));
}

// Write your solution here.
// Print the maximum number of points that lie on the same straight line.

```

## Sample test cases

**Test 1**

Input:

```
3
1 1
2 2
3 3
```

Expected output:

```
3
```
**Test 2**

Input:

```
6
1 1
3 2
5 3
4 1
2 3
1 4
```

Expected output:

```
4
```
**Test 3**

Input:

```
1
0 0
```

Expected output:

```
1
```

