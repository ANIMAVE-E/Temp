# Minimum Lines to Represent a Line Chart

Difficulty: **Intermediate** · Level 2 · 6 min read · Tags: math, geometry, sorting · Category: Maths Geometry

> Brute force to optimized: reducing every slope to an exact fraction with GCD versus comparing neighbouring slopes with cross multiplication.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-lines-to-represent-a-line-chart  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-lines-to-represent-a-line-chart

## 1. Problem Statement

**Problem Summary:** Sort the points by day, join neighbours, and count how many straight lines are needed when consecutive segments with equal slope merge into one line.

| Aspect | Detail |
|---|---|
| Input | n points [day, price] with distinct days, in any order |
| Output | The minimum number of straight lines |
| Key Insight | A new line starts exactly where the slope changes; compare slopes exactly with cross multiplication |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Connecting adjacent points" | Sort by x, then walk neighbours |
| "Minimum number of lines" | Count slope changes along the chain |
| Coordinates up to 10^9 | Do not divide; use 64 bit cross products |

---

## 3. Understand the Problem

After sorting by day, the chart is a chain of n - 1 segments. Two consecutive segments can be drawn as one line exactly when they have the same slope, because they already share a point. So the answer is 1 for the first segment plus 1 for every place where the slope changes. A single point has no segments and needs 0 lines.

> **Analogy: Drawing With a Ruler**
> 
> You trace the chart with a ruler from left to right. As long as the next point lies along the ruler's edge, you keep going. Each time the chart bends, you must lift the ruler and place it again. The answer is how many times you place the ruler.

---

## 4. Understand with Examples

### Example: [[1,7],[2,6],[3,5],[4,4],[5,4],[6,3],[7,2],[8,1]]

Slopes of the 7 segments are -1, -1, -1, 0, -1, -1, -1. The slope changes at (4,4) and at (5,4), so the answer is 1 + 2 = 3.

### Example: [[1,1],[500000000,499999999],[1000000000,999999998]]

The slopes are 499999998 / 499999999 and 499999999 / 500000000. As doubles both round to the same value, but 499999998 * 500000000 = 249999999000000000 while 499999999 * 499999999 = 249999999000000001, so they differ and the answer is 2.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The input order is not the chart order; sorting by day gives the real chain of segments.  
>   
> Observation 2: Two consecutive segments share an endpoint, so equal slopes mean they lie on one line.  
>   
> Observation 3: Since days are distinct and sorted, every dx is positive, so dy1 / dx1 == dy2 / dx2 is the same as dy1 * dx2 == dy2 * dx1.

So the answer is a single pass over sorted points that counts slope changes, as long as slopes are compared exactly.

---

## 6. Brute Force Solution

Sort by day. For every segment, store its slope as an exact reduced fraction (dy / g, dx / g) with g = gcd(dx, |dy|). Count a new line whenever a segment's reduced slope differs from the previous segment's slope.

**python**

```python
from math import gcd


def minimum_lines(stock_prices):
    pts = sorted(stock_prices)
    lines, prev = 0, None
    for (x1, y1), (x2, y2) in zip(pts, pts[1:]):
        dx, dy = x2 - x1, y2 - y1
        g = gcd(dx, abs(dy))
        slope = (dy // g, dx // g)
        if slope != prev:
            lines += 1
            prev = slope
    return lines
```

**java**

```java
import java.util.*;

class Solution {
    private long gcd(long a, long b) {
        return b == 0 ? a : gcd(b, a % b);
    }

    public int minimumLines(int[][] stockPrices) {
        Arrays.sort(stockPrices, (a, b) -> Integer.compare(a[0], b[0]));
        int lines = 0;
        long prevDy = 0, prevDx = 0;
        for (int i = 1; i < stockPrices.length; i++) {
            long dx = stockPrices[i][0] - stockPrices[i - 1][0];
            long dy = stockPrices[i][1] - stockPrices[i - 1][1];
            long g = gcd(dx, Math.abs(dy));
            dx /= g;
            dy /= g;
            if (lines == 0 || dx != prevDx || dy != prevDy) {
                lines++;
                prevDx = dx;
                prevDy = dy;
            }
        }
        return lines;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minimumLines(vector<vector<int>>& stockPrices) {
        sort(stockPrices.begin(), stockPrices.end());
        int lines = 0;
        long long prevDy = 0, prevDx = 0;
        for (size_t i = 1; i < stockPrices.size(); i++) {
            long long dx = stockPrices[i][0] - stockPrices[i - 1][0];
            long long dy = stockPrices[i][1] - stockPrices[i - 1][1];
            long long g = gcd(dx, llabs(dy));
            dx /= g;
            dy /= g;
            if (lines == 0 || dx != prevDx || dy != prevDy) {
                lines++;
                prevDx = dx;
                prevDy = dy;
            }
        }
        return lines;
    }
};
```

### Why the code is written this way

- Sorting by day turns the input into the real chain of segments.
- Dividing dy and dx by their GCD gives one canonical form per slope, so equal slopes compare equal exactly.
- dx is always positive after sorting, so the sign of the fraction lives only in dy and needs no extra normalisation.
- A horizontal segment has dy = 0 and gcd(dx, 0) = dx, so its slope is stored as (0, 1).

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n log n + n log V) for the sort and one GCD per segment, where V is the coordinate range.  
> **Space:** O(1) extra beyond the sort.

**Limitation:** it is correct, but it pays for a GCD on every segment and needs care with signs and zero slopes, while comparing two neighbouring slopes never needs a canonical form at all.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> We never need the slope itself, only whether two neighbouring slopes are equal. Since both dx values are positive, dy1 / dx1 == dy2 / dx2 is equivalent to dy1 * dx2 == dy2 * dx1. Each factor is below 10^9, so each product is below 10^18 and fits in a signed 64 bit integer. Start with 1 line when there are at least two points and add 1 at every point where the two segments around it fail the test.

Sort, then one pass with an exact integer cross multiplication per point: no division, no GCD, no floating point.

---

## 9. Optimized Solution

### Dry run for stockPrices = [[1,7],[2,6],[3,5],[4,4],[5,4],[6,3],[7,2],[8,1]]

| i | Points i-2, i-1, i | dy1 * dx2 | dy2 * dx1 | Same slope? | lines |
|---|---|---|---|---|---|
| start | n = 8 >= 2 |  |  |  | 1 |
| 2 | (1,7), (2,6), (3,5) | -1 | -1 | yes | 1 |
| 3 | (2,6), (3,5), (4,4) | -1 | -1 | yes | 1 |
| 4 | (3,5), (4,4), (5,4) | -1 | 0 | no | 2 |
| 5 | (4,4), (5,4), (6,3) | 0 | -1 | no | 3 |
| 6 | (5,4), (6,3), (7,2) | -1 | -1 | yes | 3 |
| 7 | (6,3), (7,2), (8,1) | -1 | -1 | yes | 3 |

**python**

```python
def minimum_lines(stock_prices):
    pts = sorted(stock_prices)
    n = len(pts)
    if n < 2:
        return 0
    lines = 1
    for i in range(2, n):
        (x0, y0), (x1, y1), (x2, y2) = pts[i - 2], pts[i - 1], pts[i]
        if (y1 - y0) * (x2 - x1) != (y2 - y1) * (x1 - x0):
            lines += 1
    return lines
```

**java**

```java
import java.util.*;

class Solution {
    public int minimumLines(int[][] stockPrices) {
        int n = stockPrices.length;
        if (n < 2) return 0;
        Arrays.sort(stockPrices, (a, b) -> Integer.compare(a[0], b[0]));
        int lines = 1;
        for (int i = 2; i < n; i++) {
            long dx1 = stockPrices[i - 1][0] - stockPrices[i - 2][0];
            long dy1 = stockPrices[i - 1][1] - stockPrices[i - 2][1];
            long dx2 = stockPrices[i][0] - stockPrices[i - 1][0];
            long dy2 = stockPrices[i][1] - stockPrices[i - 1][1];
            if (dy1 * dx2 != dy2 * dx1) lines++;
        }
        return lines;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minimumLines(vector<vector<int>>& stockPrices) {
        int n = stockPrices.size();
        if (n < 2) return 0;
        sort(stockPrices.begin(), stockPrices.end());
        int lines = 1;
        for (int i = 2; i < n; i++) {
            long long dx1 = stockPrices[i - 1][0] - stockPrices[i - 2][0];
            long long dy1 = stockPrices[i - 1][1] - stockPrices[i - 2][1];
            long long dx2 = stockPrices[i][0] - stockPrices[i - 1][0];
            long long dy2 = stockPrices[i][1] - stockPrices[i - 1][1];
            if (dy1 * dx2 != dy2 * dx1) lines++;
        }
        return lines;
    }
};
```

### Why This Works

Each point in the middle of the chain joins two segments, and a new line is needed there exactly when their slopes differ. Because days are distinct and sorted, dx1 and dx2 are positive, so cross multiplying keeps the comparison exact and needs no division. Each difference is below 10^9 in absolute value and fits in an int, and the products are taken in 64 bit integers, where they stay below 10^18.

> **Time and Space Complexity**
> 
> **Time:** O(n log n) for the sort; the scan is O(n).  
> **Space:** O(1) extra beyond the sort.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Compare slopes as doubles | O(n log n) | O(1) | Wrong for large coordinates. |
| Reduced fractions with GCD | O(n log n + n log V) | O(1) | Correct but more work. |
| Cross multiplication | O(n log n) | O(1) | Recommended. |

---

## 11. Key Takeaways

To test whether two slopes are equal, cross multiply in 64 bit integers instead of dividing. It is exact, handles horizontal segments, and is the standard trick for every collinearity question.

### Common Mistakes

- Comparing slopes as floating point numbers, which fails on inputs like [[1,1],[500000000,499999999],[1000000000,999999998]].
- Forgetting to sort by day, since the input is not in chart order.
- Returning 1 for a single point instead of 0.
- Multiplying in 32 bit ints, which overflows for differences near 10^9.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| One point | 0 lines. |
| Two points | 1 line. |
| All prices equal | 1 line, every slope is 0. |
| Large nearly equal slopes | Only exact integer comparison tells them apart. |

### Interview Tips

Mention the floating point trap before you code. Interviewers often include this problem precisely to see whether you reach for division or for cross multiplication.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"now find the largest number of points on any single line"**, think: Max Points on a Line, where slopes from a fixed point are hashed as reduced fractions with GCD.

### Interview Follow-up Questions

- Why exactly does the double comparison fail, and for which inputs?
- How would you handle repeated days, which make vertical segments possible?
- How would you return the lines themselves instead of their count?

### Pattern Connections

- Check If It Is a Straight Line (cross product collinearity).
- Max Points on a Line (slopes as reduced fractions).
- Valid Boomerang (three point collinearity).

> **Complexity Summary**
> 
> Both exact methods are dominated by the O(n log n) sort; cross multiplication avoids the extra GCD per segment and any rounding risk.

---

## 12. Final Summary

- **Pattern:** sort, then compare neighbouring slopes exactly.
- **Step 1:** sort by day; 0 lines for one point, else start at 1.
- **Step 2:** add 1 whenever dy1 * dx2 != dy2 * dx1.
- **Time:** O(n log n); **Space:** O(1) extra.

---

# Practice in the code editor

## Problem

You are given a 2D integer array stockPrices where stockPrices[i] = [day_i, price_i] indicates the price of the stock on day day_i is price_i. A line chart is created from the array by plotting the points on an XY plane with the X-axis representing the day and the Y-axis representing the price and connecting adjacent points.

Adjacent points are neighbours in order of day: the points are joined from the earliest day to the latest day, whatever order they appear in the array. Several consecutive segments can be drawn as one straight line when they all lie on the same line.

Return the minimum number of lines needed to represent the line chart.

A chart with a single point has no segments, so it needs 0 lines.

Input format: the first line is n. Each of the next n lines has two integers day and price.

Output format: print the minimum number of lines.

## Examples

**Example 1**

```
Input:  stockPrices = [[1,7],[2,6],[3,5],[4,4],[5,4],[6,3],[7,2],[8,1]]
Output: 3
```

The following 3 lines can be drawn to represent the line chart: Line 1 from (1,7) to (4,4) passing through (1,7), (2,6), (3,5), and (4,4). Line 2 from (4,4) to (5,4). Line 3 from (5,4) to (8,1) passing through (5,4), (6,3), (7,2), and (8,1). It can be shown that it is not possible to represent the line chart using less than 3 lines.
**Example 2**

```
Input:  stockPrices = [[3,4],[1,2],[7,8],[2,3]]
Output: 1
```

Sorted by day the points are (1,2), (2,3), (3,4) and (7,8). They all lie on the line y = x + 1, so the line chart can be represented with a single line.

## Constraints

- `1 <= stockPrices.length <= 10^5`
- `stockPrices[i].length == 2`
- `1 <= day_i, price_i <= 10^9`
- `All day_i are distinct.`

## Hints

<details><summary>Hint 1</summary>

Sort the points by day, because the chart connects points in order along the X axis.

</details>

<details><summary>Hint 2</summary>

Two neighbouring segments can share one line exactly when they have the same slope.

</details>

<details><summary>Hint 3</summary>

Compare slopes dy1 / dx1 and dy2 / dx2 with cross multiplication, dy1 * dx2 == dy2 * dx1, in 64 bit integers. Floating point division is not precise enough for values up to 10^9.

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
8
1 7
2 6
3 5
4 4
5 4
6 3
7 2
8 1
```

Expected output:

```
3
```
**Test 2**

Input:

```
4
3 4
1 2
7 8
2 3
```

Expected output:

```
1
```

