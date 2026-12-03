# Eastern Exhibition

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: geometry, math, sorting · Category: Geometry

> Count the number of integer coordinate points minimizing the total Manhattan distance to a given set of houses, using independent median ranges for each coordinate axis.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1486b-eastern-exhibition  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1486b-eastern-exhibition

## Problem Statement

Several houses are located at integer coordinate points on a plane, with multiple houses possibly sharing the exact same point. Distance is measured as the sum of the absolute horizontal and vertical differences between 2 points. Find the number of distinct integer coordinate points where the total distance summed across every house to that point is as small as possible.

![Every candidate exhibition point is scored by summing its Manhattan distance to every house, and only the points achieving the smallest possible total count as valid answers.](../images/cf-1486b-eastern-exhibition/1786312612767-354325374.png)

*Every candidate exhibition point is scored by summing its Manhattan distance to every house, and only the points achieving the smallest possible total count as valid answers.*

| Field | Detail |
|---|---|
| Problem Summary | Count the number of integer coordinate points minimizing the total Manhattan distance to a given set of houses. |
| Input | The number of houses, followed by each house's integer coordinates. |
| Output | A single integer, the count of optimal integer coordinate points. |
| Constraints | Up to 1000 houses per test case, coordinates up to 1e9, with the sum of house counts across all test cases also bounded by 1000. |
| Requirements | Count every distinct integer point achieving the exact minimum total Manhattan distance, including points that coincide with an existing house. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Manhattan distance decomposition into independent horizontal and vertical components, each minimized separately using the classic median property, then multiplying the sizes of the 2 resulting optimal ranges. |
| Difficulty | Intermediate |
| Tags | Geometry, Math, Sorting |
| Interview Focus | Recognizing that Manhattan distance sums split cleanly into a horizontal coordinate sum and a vertical coordinate sum, each independently minimized by any point within the median range of its own sorted coordinates, and that the final answer is the product of the 2 independent optimal range sizes. |

---

## Understand the Problem

Since Manhattan distance is the sum of an absolute horizontal difference and an absolute vertical difference, the total distance summed across every house splits cleanly into a sum over horizontal coordinate differences plus a completely independent sum over vertical coordinate differences. Minimizing the total therefore means independently minimizing the horizontal sum and the vertical sum, since neither part affects the other. The set of horizontal coordinates achieving the minimum absolute difference sum is well known to be exactly the range between the 2 middle values of the sorted coordinates when the count is even, or the single middle value itself when the count is odd. The same rule applies independently to the vertical coordinates. The total count of optimal points is then the size of the optimal horizontal range multiplied by the size of the optimal vertical range.

> **A Simple Way to Picture This**
> 
> Picture solving 2 completely separate, simpler 1 dimensional problems, 1 for all the horizontal coordinates and 1 for all the vertical coordinates, each solved using the well known median minimizing property, then combining their individual optimal ranges by multiplying their sizes together.

---

## Understand with Examples

### Example: houses at (1,0), (0,2), (2,3), (3,1)

Sorting the horizontal coordinates gives 0, 1, 2, 3, an even count, so the optimal horizontal range spans from the 2nd sorted value to the 3rd sorted value, from 1 to 2, a range of size 2. Sorting the vertical coordinates gives 0, 1, 2, 3 as well, giving the exact same optimal range size of 2. Multiplying these 2 independent range sizes gives 2 times 2, which equals 4, matching the expected answer.

![Sorting horizontal and vertical coordinates independently and finding each one's median minimizing range, then multiplying their sizes, gives the total count of optimal exhibition points.](../images/cf-1486b-eastern-exhibition/1786312614937-524816595.png)

*Sorting horizontal and vertical coordinates independently and finding each one's median minimizing range, then multiplying their sizes, gives the total count of optimal exhibition points.*

### Example: houses at (0,0) and (2,0)

Sorting the horizontal coordinates gives 0 and 2, an even count of 2, so the optimal horizontal range spans from 0 to 2, a range of size 3. Sorting the vertical coordinates gives 0 and 0, giving an optimal range of size 1, since both values are already identical. Multiplying gives 3 times 1, which equals 3, matching the expected answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Manhattan distance splits exactly into an independent horizontal part and an independent vertical part, since it is simply the sum of 2 separate absolute differences.  
>   
> Observation 2: minimizing a sum of absolute differences to a set of 1 dimensional points is a classical result, solved by any point within the median range of the sorted values.  
>   
> Observation 3: for an odd count of values, this median range collapses to exactly 1 single point, the true middle value.  
>   
> Observation 4: for an even count of values, this median range spans every integer point between the 2 middle sorted values inclusive, since every point in that span achieves the exact same minimal sum.  
>   
> Observation 5: since the horizontal and vertical parts are fully independent, the total count of jointly optimal integer points is the product of the 2 independently computed optimal range sizes.

![Because horizontal and vertical distances never interact with each other in a Manhattan distance sum, the 2 dimensional counting problem reduces to 2 fully independent 1 dimensional median range problems.](../images/cf-1486b-eastern-exhibition/1786312616564-740876934.png)

*Because horizontal and vertical distances never interact with each other in a Manhattan distance sum, the 2 dimensional counting problem reduces to 2 fully independent 1 dimensional median range problems.*

This turns the 2 dimensional optimization problem into 2 separate, simple 1 dimensional median range computations, followed by a single multiplication to combine their results.

---

## Brute Force Solution

A more roundabout way to solve this is to test every candidate integer point within the bounding box spanned by all the houses, computing the total Manhattan distance to every house for each candidate, and counting how many candidates achieve the overall minimum.

### Step by step algorithm

- Determine the minimum and maximum horizontal and vertical coordinates across all the houses to form a bounding box of candidate points.
- For every integer point within this bounding box, compute the total Manhattan distance summed across every house.
- Track the overall minimum total distance found across every candidate point.
- Count how many candidate points achieve this exact overall minimum distance.

![Testing every integer point within the full bounding box and summing distances to every house works correctly but is far too slow given the potentially enormous coordinate range.](../images/cf-1486b-eastern-exhibition/1786312618099-615837769.png)

*Testing every integer point within the full bounding box and summing distances to every house works correctly but is far too slow given the potentially enormous coordinate range.*

**python**

```python
def brute_force(points):
    xs = [p[0] for p in points]
    ys = [p[1] for p in points]
    best = float('inf')
    count = 0
    for x in range(min(xs), max(xs) + 1):
        for y in range(min(ys), max(ys) + 1):
            total = sum(abs(x - px) + abs(y - py) for px, py in points)
            if total < best:
                best = total
                count = 1
            elif total == best:
                count += 1
    return count
```

**java**

```java
static int bruteForce(int[][] points) {
    // Test every integer point within the bounding box of all
    // houses, summing the Manhattan distance to every house.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<pair<int,int>>& points) {
    // Test every integer point within the bounding box of all
    // houses, summing the Manhattan distance to every house.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

### Why the code is written this way

- The bounding box is determined once from the minimum and maximum house coordinates.
- Every candidate point within this box is tested individually, summing its distance to every house.
- The overall best total distance and its matching candidate count are tracked together as candidates are processed.

---

## Analyze the Brute Force

This method is correct, but it is completely impractical given this problem's coordinate range of up to 1e9, since the bounding box alone could span an enormous number of candidate points, each requiring a full pass over every house to compute its total distance.

> **Time and Space Complexity**
> 
> Time: O(bounding box area times house count), astronomically large given the coordinate limits.  
> Space: O(house count) for storing the house coordinates.

Since the horizontal and vertical components of Manhattan distance are fully independent, there is no need to ever test any 2 dimensional candidate point directly.

---

## Optimize the Solution

Independently find the optimal median minimizing range for the sorted horizontal coordinates and for the sorted vertical coordinates, then multiply the sizes of these 2 independent ranges to get the total count of optimal points.

- Sort the horizontal coordinates of every house.
- Sort the vertical coordinates of every house.
- Find the optimal horizontal range, which is a single middle value for an odd count, or the span between the 2 middle values inclusive for an even count.
- Find the optimal vertical range using the exact same rule, then multiply the 2 range sizes together for the final answer.

---

## Optimized Solution

### Dry run for houses at (0,0), (0,1), (1,0), (1,1)

Sorting the horizontal coordinates gives 0, 0, 1, 1, an even count of 4, so the optimal horizontal range spans from the 2nd sorted value to the 3rd sorted value, from 0 to 1, a range of size 2. Sorting the vertical coordinates gives 0, 0, 1, 1 as well, giving the exact same optimal range size of 2. Multiplying these 2 range sizes gives 2 times 2, which equals 4, matching the expected answer exactly.

### Why This Works

Since the sum of absolute differences to a fixed set of 1 dimensional values is a well known convex function that reaches its exact minimum across an entire contiguous range bounded by the sorted values' median position, every integer point within that range achieves the identical minimal sum, while every point outside it achieves a strictly larger sum. Because the horizontal and vertical components of Manhattan distance never interact with each other, choosing any horizontal value from its own optimal range together with any vertical value from its own optimal range always produces a jointly optimal 2 dimensional point, and every jointly optimal point must be formed this way, making the total count exactly the product of the 2 independent range sizes.

![The convex nature of the absolute difference sum guarantees a full contiguous range of equally optimal values in each independent dimension, whose sizes multiply to give the final answer.](../images/cf-1486b-eastern-exhibition/1786312620554-676078919.png)

*The convex nature of the absolute difference sum guarantees a full contiguous range of equally optimal values in each independent dimension, whose sizes multiply to give the final answer.*

### Code walkthrough

**python**

```python
def solve(points):
    n = len(points)
    xs = sorted(p[0] for p in points)
    ys = sorted(p[1] for p in points)

    if n % 2 == 1:
        x_range = 1
        y_range = 1
    else:
        x_range = xs[n // 2] - xs[n // 2 - 1] + 1
        y_range = ys[n // 2] - ys[n // 2 - 1] + 1

    return x_range * y_range
```

**java**

```java
static long solve(int[][] points) {
    int n = points.length;
    int[] xs = new int[n], ys = new int[n];
    for (int i = 0; i < n; i++) {
        xs[i] = points[i][0];
        ys[i] = points[i][1];
    }
    Arrays.sort(xs);
    Arrays.sort(ys);

    long xRange, yRange;
    if (n % 2 == 1) {
        xRange = 1;
        yRange = 1;
    } else {
        xRange = xs[n / 2] - xs[n / 2 - 1] + 1;
        yRange = ys[n / 2] - ys[n / 2 - 1] + 1;
    }
    return xRange * yRange;
}
```

**cpp**

```cpp
long long solve(vector<pair<int,int>>& points) {
    int n = points.size();
    vector<int> xs, ys;
    for (auto& [x, y] : points) {
        xs.push_back(x);
        ys.push_back(y);
    }
    sort(xs.begin(), xs.end());
    sort(ys.begin(), ys.end());

    long long xRange, yRange;
    if (n % 2 == 1) {
        xRange = 1;
        yRange = 1;
    } else {
        xRange = xs[n / 2] - xs[n / 2 - 1] + 1;
        yRange = ys[n / 2] - ys[n / 2 - 1] + 1;
    }
    return xRange * yRange;
}
```

---

## Further Optimization (If Possible)

Since sorting the horizontal and vertical coordinates dominates the running time and every remaining step performs only constant time arithmetic afterward, this approach already runs in time proportional to the house count times the logarithm of the house count, which is essentially as fast as possible given that the coordinates must be compared against each other at least once to determine their relative order.

> **Why There Is Only One Real Rule Here**
> 
> Once the horizontal and vertical coordinates are each sorted, computing their individual optimal median ranges and multiplying the results is already the simplest and fastest possible way to reach the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (test every point in the bounding box) | O(bounding box area times house count) | O(house count) | Completely impractical given the problem's coordinate range. |
| Optimized (independent median ranges, multiplied) | O(house count log house count) | O(house count) | The expected answer, exploiting the independence of horizontal and vertical Manhattan distance. |

---

## Key Takeaways

The core idea is that Manhattan distance splits cleanly into independent horizontal and vertical components, each minimized separately using the classic median range property of absolute difference sums, with the final answer being the product of the 2 independently found optimal range sizes.

### Common Mistakes

- Attempting to search over 2 dimensional candidate points directly, which is far too slow given the large coordinate range.
- Forgetting that an even count of coordinates produces an entire range of optimal values, not just a single middle point.
- Incorrectly combining the horizontal and vertical results by adding the range sizes instead of multiplying them.
- Using 32 bit integer arithmetic for the final multiplication, risking overflow when both range sizes are large.

### Edge Cases

| Case | Detail |
|---|---|
| Only a single house present | Correctly gives an optimal range size of 1 in both dimensions, since the house's own location is the unique minimizing point. |
| An odd number of houses | Correctly collapses each dimension's optimal range to a single true median point. |
| Every house located at the exact same coordinates | Correctly gives an optimal range size of 1 in both dimensions, matching that single shared point. |
| Very large coordinate values near the given limit | Requires using a sufficiently wide integer type for the final multiplication to avoid overflow. |

### Interview Tips

This problem rewards recognizing that Manhattan distance's coordinate wise separability turns a seemingly 2 dimensional optimization into 2 independent 1 dimensional median problems. Clearly explaining why the median minimizes a sum of absolute differences, and why an even count of values yields an entire optimal range rather than a single point, demonstrates a solid grasp of this classical result.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if distance were measured using ordinary Euclidean distance instead, think about how the independence between horizontal and vertical components would be lost, requiring a fundamentally different geometric approach.  
>   
> If they say can you prove why the median minimizes the sum of absolute differences, think about how moving away from the median in either direction always increases the count of points on the far side more than it decreases the count on the near side.  
>   
> If they say what if the exhibition location were restricted to a specific sub-region of the plane, think about how the independent optimal ranges would need to be intersected with that region before multiplying their sizes.

### Interview Follow up Questions

- Can you prove why the median minimizes a sum of absolute differences to a fixed set of values?
- How would this approach change if distance were measured using ordinary Euclidean distance instead of Manhattan distance?
- What would you do if the exhibition location needed to lie within some smaller restricted region of the plane?
- Why does an even count of coordinate values produce an entire range of optimal points rather than a single one?

### Pattern Connections

- Median minimizing sum of absolute differences, a classical 1 dimensional optimization result reused across many distance minimization problems.
- Coordinate independence in Manhattan distance problems, a common technique for reducing 2 dimensional geometry problems into 2 separate 1 dimensional ones.
- Counting optimal solutions rather than just finding 1, a recurring theme whenever an optimization problem admits an entire range of equally good answers.

> **Complexity Summary**
> 
> The optimized method runs in O(house count log house count) time from sorting, with O(house count) additional space for the coordinate arrays.

---

## Final Summary

- Pattern: Manhattan distance decomposition into independent horizontal and vertical median range problems.
- Core Idea: minimize each coordinate dimension separately using the median range property, then multiply the 2 independent optimal range sizes.
- Time: O(house count log house count) for the optimized sort based method, compared to an astronomically large brute force search.
- Space: O(house count) for storing and sorting the coordinate arrays.
- Most Important Observation: Manhattan distance's horizontal and vertical components never interact, allowing full independence between the 2 dimensions.
- Interview Difficulty: intermediate, combining a classical median minimizing result with careful counting of an entire optimal range.
- One line memory trick: sort each coordinate axis, find its own median range size, then multiply the 2 range sizes together.

---

# Practice in the code editor

## Problem

You and your friends live in n houses. Each house is located on a 2D plane at a point with integer coordinates. Several houses may be located at the same point.

The mayor of the city is asking you for places to build the Eastern exhibition. You have to find the number of places (points with integer coordinates) such that the total distance from all the houses to the exhibition is minimal. The exhibition can be built at the same point as some house.

The distance between two points (x_1, y_1) and (x_2, y_2) is |x_1 - x_2| + |y_1 - y_2|, where |x| is the absolute value of x (the Manhattan distance).

Count every integer point whose total distance to all houses equals the smallest possible total distance.

Input format: The first line contains an integer t, the number of test cases. Each test case starts with a line containing n, followed by n lines, each with two integers x_i and y_i, the coordinates of a house.

Output format: For each test case print one integer on its own line, the number of integer points where the exhibition can be built with minimal total distance.

## Examples

**Example 1**

```
Input:  t = 6, houses: [(0,0),(2,0),(1,2)], [(1,0),(0,2),(2,3),(3,1)], [(0,0),(0,1),(1,0),(1,1)], [(0,0),(1,1)], [(0,0),(2,0)], [(0,0),(0,0)]
Output: 1
4
4
4
3
1
```

The x and y parts of the distance are independent, so the best x values are the medians of the x coordinates and the best y values are the medians of the y coordinates. Case 1: x in {0,1,2} gives median 1 and y in {0,0,2} gives median 0, so only (1,0): 1 point. Case 5: any x from 0 to 2 with y = 0 is optimal, so 3 points. Case 6: both houses are at (0,0), so only (0,0): 1 point. The other cases give 4 points each.

## Constraints

- `1 <= t <= 1000`
- `1 <= n <= 1000`
- `0 <= x_i, y_i <= 10^9`
- `The sum of n over all test cases does not exceed 1000`

## Hints

<details><summary>Hint 1</summary>

Manhattan distance splits into independent horizontal and vertical parts.

</details>

<details><summary>Hint 2</summary>

Sort each coordinate axis and find its optimal median range.

</details>

<details><summary>Hint 3</summary>

Multiply the two independent range sizes together.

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
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt();
            int[][] points = new int[n][2];
            for (int i = 0; i < n; i++) {
                points[i][0] = sc.nextInt();
                points[i][1] = sc.nextInt();
            }

            // Write your solution here.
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
}

```

## Sample test cases

**Test 1**

Input:

```
6
3
0 0
2 0
1 2
4
1 0
0 2
2 3
3 1
4
0 0
0 1
1 0
1 1
2
0 0
1 1
2
0 0
2 0
2
0 0
0 0
```

Expected output:

```
1
4
4
4
3
1
```

