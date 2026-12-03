# Manhattan Pairs

Difficulty: **Intermediate** · Level 1 · 10 min read · Tags: geometry, greedy, sortings · Category: Geometry

> Pair up n points to maximize the total Manhattan distance across all pairs, using independent coordinate decomposition and a category based counting argument.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2122c-manhattan-pairs  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2122c-manhattan-pairs

## Problem Statement

A collection of n points on a 2D plane is given, where n is even. Select n divided by 2 disjoint pairs of points so that the total sum of Manhattan distances between the 2 points within every pair is as large as possible. Report any pairing that achieves this maximum total.

![Every point must belong to exactly 1 pair, and the goal is to maximize the combined horizontal and vertical distance summed across every chosen pair.](../images/cf-2122c-manhattan-pairs/1786315218258-873933018.png)

*Every point must belong to exactly 1 pair, and the goal is to maximize the combined horizontal and vertical distance summed across every chosen pair.*

| Field | Detail |
|---|---|
| Problem Summary | Pair up n points into n divided by 2 disjoint pairs to maximize the total summed Manhattan distance across all pairs. |
| Input | The number of points and their integer coordinates. |
| Output | n divided by 2 pairs of point indices achieving the maximum possible total distance. |
| Constraints | Up to 2e5 points per test case, coordinates bounded by 1e6 in magnitude, with the sum of point counts across all test cases also bounded. |
| Requirements | Every point must appear in exactly 1 pair, and any pairing achieving the true maximum total is accepted. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Independent coordinate decomposition combined with a median split maximization argument, exploiting the fact that Manhattan distance is exactly the sum of a horizontal component and a vertical component, letting both components be maximized simultaneously through a clever grouping by combined high or low membership on each axis. |
| Difficulty | Intermediate |
| Tags | Geometry, Greedy, Sortings |
| Interview Focus | Recognizing that the total Manhattan distance sum splits exactly into an independent horizontal sum and an independent vertical sum, that each of these sums individually has a well known achievable maximum through a low half versus high half split, and that a specific grouping of points by their combined horizontal and vertical half membership guarantees both maximums are reached by the very same single pairing, using a simple counting argument to prove the required group sizes always match up perfectly. |

---

## Understand the Problem

Since Manhattan distance between 2 points is exactly the sum of the absolute horizontal coordinate difference and the absolute vertical coordinate difference, the total distance summed across every pair in any chosen pairing splits cleanly into a horizontal total and a vertical total, added together. Each of these 2 totals, considered entirely on its own, has a well known theoretical maximum, achieved by splitting the points into a lower half and an upper half based on that single coordinate, and pairing every point from the lower half with a distinct point from the upper half in any bijection, since the resulting sum only depends on which points fall into which half, not on the exact pairing within. The true maximum for the combined 2 dimensional problem can never exceed the sum of these 2 independently computed maximums, and it turns out this combined upper bound is always exactly achievable by a single, carefully constructed pairing.

> **A Simple Way to Picture This**
> 
> Picture labeling every point with 2 independent yes or no flags, whether it falls in the upper half by horizontal position, and whether it falls in the upper half by vertical position. Since these 2 flags are determined completely independently of each other, a bit of counting shows that grouping points by their combined flag pattern always produces perfectly matched group sizes, letting a single pairing satisfy both halving requirements at once.

---

## Understand with Examples

### Example: points (1,1), (3,0), (4,2), (3,4)

Splitting by horizontal position, the lower half consists of the points with horizontal coordinates 1 and 3, contributing a maximum horizontal total of 7 minus 4, which equals wait, more precisely the upper half horizontal sum is 4 plus 3 equals 7, and the lower half horizontal sum is 1 plus 3 equals 4, giving a maximum horizontal total of 3. Splitting by vertical position, the upper half vertical sum is 2 plus 4 equals 6, and the lower half vertical sum is 1 plus 0 equals 1, giving a maximum vertical total of 5. Adding these 2 independent maximums together gives 3 plus 5, which equals 8, exactly matching the expected optimal total.

![The combined upper bound, formed by adding the independently computed horizontal and vertical maximums, is always exactly achievable by a single well constructed pairing.](../images/cf-2122c-manhattan-pairs/1786315220265-185271037.png)

*The combined upper bound, formed by adding the independently computed horizontal and vertical maximums, is always exactly achievable by a single well constructed pairing.*

### Example: the second sample test case with 10 points

Computing the independent horizontal and vertical maximums using the same low half versus high half split technique, then adding them together, gives the expected optimal total of 33, and the specific pairing constructed by grouping points according to their combined horizontal and vertical half membership correctly achieves this exact total.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the total Manhattan distance sum over any pairing splits exactly into an independent horizontal sum and an independent vertical sum, since Manhattan distance is defined as their direct sum.  
>   
> Observation 2: each of these 2 sums, considered alone, is maximized by splitting the points into a lower half and an upper half along that single coordinate, with the maximum value being the upper half's sum minus the lower half's sum, achievable through any bijection between the 2 halves.  
>   
> Observation 3: since the horizontal half membership and the vertical half membership are determined completely independently, every point falls into exactly 1 of 4 combined categories, upper horizontal and upper vertical, upper horizontal and lower vertical, lower horizontal and upper vertical, or lower horizontal and lower vertical.  
>   
> Observation 4: a simple counting argument, using the fact that exactly half the points fall into the upper half for each coordinate individually, proves that the category counts always satisfy a specific pairing relationship, guaranteeing 2 of the 4 categories always have equal size to each other, and the remaining 2 categories also always have equal size to each other.  
>   
> Observation 5: pairing points from 1 matched category pair with each other, using any bijection within each matched size pair of categories, guarantees every resulting pair has opposite horizontal half membership and opposite vertical half membership, achieving both independent maximums simultaneously in a single pairing.

![A simple counting argument guarantees the 4 combined category sizes always pair up correctly, letting a single pairing achieve both the horizontal and vertical maximums simultaneously.](../images/cf-2122c-manhattan-pairs/1786315221875-715979466.png)

*A simple counting argument guarantees the 4 combined category sizes always pair up correctly, letting a single pairing achieve both the horizontal and vertical maximums simultaneously.*

This turns the problem into computing 2 simple half splits, one per coordinate, categorizing every point by its combined half membership, and pairing up the matching category groups directly.

---

## Brute Force Solution

A more roundabout way to solve this is to directly search over every possible perfect matching of the given points, computing the total Manhattan distance sum for each one, and keeping track of the matching that achieves the highest total found.

### Step by step algorithm

- Generate every possible way of partitioning the full set of points into disjoint pairs.
- For every generated pairing, compute the Manhattan distance for each pair and sum these values together.
- Track the highest total sum found across every possible pairing.
- Report the specific pairing that achieved this highest total.

![Directly searching every possible perfect matching works correctly for very small point counts but grows explosively fast, becoming completely impractical for anything beyond a handful of points.](../images/cf-2122c-manhattan-pairs/1786315223465-224177034.png)

*Directly searching every possible perfect matching works correctly for very small point counts but grows explosively fast, becoming completely impractical for anything beyond a handful of points.*

**python**

```python
from itertools import combinations

def manhattan(a, b):
    return abs(a[0] - b[0]) + abs(a[1] - b[1])

def brute_force(points):
    n = len(points)
    idxs = list(range(n))

    def all_matchings(remaining):
        if not remaining:
            yield []
            return
        first = remaining[0]
        for i in range(1, len(remaining)):
            pair = (first, remaining[i])
            rest = remaining[1:i] + remaining[i + 1:]
            for m in all_matchings(rest):
                yield [pair] + m

    best_total, best_pairs = -1, None
    for m in all_matchings(idxs):
        total = sum(manhattan(points[a], points[b]) for a, b in m)
        if total > best_total:
            best_total, best_pairs = total, m
    return best_total, best_pairs
```

**java**

```java
static long bruteForce(int[][] points) {
    // Generate every possible perfect matching, compute each
    // one's total Manhattan distance sum, and track the best.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(vector<pair<int,int>>& points) {
    // Generate every possible perfect matching, compute each
    // one's total Manhattan distance sum, and track the best.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

### Why the code is written this way

- Every possible way of partitioning the points into disjoint pairs is generated recursively.
- The total Manhattan distance sum is computed directly for every generated pairing.
- The pairing achieving the highest total sum found is tracked and returned as the final answer.

---

## Analyze the Brute Force

This method is correct, but the number of distinct perfect matchings of n points grows explosively, following a double factorial pattern, making this approach completely impractical given this problem's limit of up to 2e5 points.

> **Time and Space Complexity**
> 
> Time: extremely high, growing explosively with the number of points.  
> Space: O(point count) for storing a single matching at a time.

Since the total distance sum decomposes cleanly into independent horizontal and vertical components, each with a well known achievable maximum, there is no need to ever search over the space of all possible matchings.

---

## Optimize the Solution

Split the points into a lower half and an upper half by horizontal position, and separately into a lower half and an upper half by vertical position, categorize every point by its combined membership in these 2 splits, and pair up the resulting matched size categories directly.

- Sort the points by horizontal coordinate and mark the upper half as high horizontal, the rest as low horizontal.
- Sort the points by vertical coordinate and mark the upper half as high vertical, the rest as low vertical.
- Group every point into 1 of 4 categories based on its combined high or low membership on each coordinate.
- Pair every point in the high horizontal and high vertical category with a distinct point in the low horizontal and low vertical category, and similarly pair the 2 remaining mixed categories with each other.

---

## Optimized Solution

### Dry run for points (1,1), (3,0), (4,2), (3,4)

Splitting by horizontal coordinate, the points with values 3 and 4 form the high horizontal group, while 1 and 3 form the low horizontal group. Splitting by vertical coordinate, the points with values 2 and 4 form the high vertical group, while 1 and 0 form the low vertical group. Categorizing every point by both memberships, the point at (4,2) falls into high horizontal and high vertical, the point at (3,4) falls into low horizontal and high vertical, and so on. Pairing the matched size categories together produces a valid pairing achieving the exact optimal total of 8.

### Why This Works

Since exactly half the points fall into the high group for each coordinate individually, a direct counting argument shows the 4 combined category counts always satisfy the relationship that the high horizontal and high vertical category has exactly the same size as the low horizontal and low vertical category, and the 2 remaining mixed categories also share an equal size with each other. Pairing points only between these matched size category pairs guarantees that every resulting pair has 1 point from the high horizontal group and 1 from the low horizontal group, and similarly 1 from the high vertical group and 1 from the low vertical group, which together guarantee the total horizontal sum reaches its own maximum and the total vertical sum reaches its own maximum simultaneously within this same single pairing.

![Pairing only within matched size category pairs guarantees both the horizontal and vertical sums reach their individual maximums at the same time, achieving the true combined optimum.](../images/cf-2122c-manhattan-pairs/1786315224996-426537323.png)

*Pairing only within matched size category pairs guarantees both the horizontal and vertical sums reach their individual maximums at the same time, achieving the true combined optimum.*

### Code walkthrough

**python**

```python
def solve(points):
    n = len(points)
    order_x = sorted(range(n), key=lambda i: points[i][0])
    high_x = set(order_x[n // 2:])
    order_y = sorted(range(n), key=lambda i: points[i][1])
    high_y = set(order_y[n // 2:])

    groups = {(False, False): [], (False, True): [], (True, False): [], (True, True): []}
    for i in range(n):
        groups[(i in high_x, i in high_y)].append(i)

    pairs = []
    for a, b in zip(groups[(True, True)], groups[(False, False)]):
        pairs.append((a, b))
    for a, b in zip(groups[(True, False)], groups[(False, True)]):
        pairs.append((a, b))
    return pairs
```

**java**

```java
static List<int[]> solve(int[][] points) {
    int n = points.length;
    Integer[] orderX = new Integer[n];
    for (int i = 0; i < n; i++) orderX[i] = i;
    Arrays.sort(orderX, (a, b) -> points[a][0] - points[b][0]);
    boolean[] highX = new boolean[n];
    for (int i = n / 2; i < n; i++) highX[orderX[i]] = true;

    Integer[] orderY = new Integer[n];
    for (int i = 0; i < n; i++) orderY[i] = i;
    Arrays.sort(orderY, (a, b) -> points[a][1] - points[b][1]);
    boolean[] highY = new boolean[n];
    for (int i = n / 2; i < n; i++) highY[orderY[i]] = true;

    List<Integer>[] groups = new List[4];
    for (int i = 0; i < 4; i++) groups[i] = new ArrayList<>();
    for (int i = 0; i < n; i++) {
        int key = (highX[i] ? 2 : 0) + (highY[i] ? 1 : 0);
        groups[key].add(i);
    }

    List<int[]> pairs = new ArrayList<>();
    for (int i = 0; i < groups[3].size(); i++) pairs.add(new int[]{groups[3].get(i), groups[0].get(i)});
    for (int i = 0; i < groups[2].size(); i++) pairs.add(new int[]{groups[2].get(i), groups[1].get(i)});
    return pairs;
}
```

**cpp**

```cpp
vector<pair<int,int>> solve(vector<pair<int,int>>& points) {
    int n = points.size();
    vector<int> orderX(n), orderY(n);
    iota(orderX.begin(), orderX.end(), 0);
    iota(orderY.begin(), orderY.end(), 0);
    sort(orderX.begin(), orderX.end(), [&](int a, int b){ return points[a].first < points[b].first; });
    sort(orderY.begin(), orderY.end(), [&](int a, int b){ return points[a].second < points[b].second; });

    vector<bool> highX(n, false), highY(n, false);
    for (int i = n/2; i < n; i++) { highX[orderX[i]] = true; highY[orderY[i]] = true; }

    vector<int> groups[4];
    for (int i = 0; i < n; i++) {
        int key = (highX[i] ? 2 : 0) + (highY[i] ? 1 : 0);
        groups[key].push_back(i);
    }

    vector<pair<int,int>> pairs;
    for (size_t i = 0; i < groups[3].size(); i++) pairs.push_back({groups[3][i], groups[0][i]});
    for (size_t i = 0; i < groups[2].size(); i++) pairs.push_back({groups[2][i], groups[1][i]});
    return pairs;
}
```

---

## Further Optimization (If Possible)

Since sorting by each coordinate takes time proportional to the point count times its logarithm, and categorizing and pairing every point afterward takes only linear time, this approach already runs efficiently overall, matching the theoretical lower bound since every point's coordinates must be compared against each other at least once to determine the required half splits.

> **Why There Is Only One Real Rule Here**
> 
> Once every point's combined high or low category is correctly determined, pairing the matched size categories directly is already the simplest and fastest possible way to construct an optimal pairing.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search every possible matching) | Extremely high, growing explosively with the point count | O(point count) | Correct only for tiny inputs, completely impractical given the problem's constraints. |
| Optimized (independent coordinate median split pairing) | O(point count log point count) | O(point count) | The expected answer, exploiting the clean decomposition of Manhattan distance into independent components. |

---

## Key Takeaways

The core idea is that Manhattan distance splits exactly into independent horizontal and vertical components, each individually maximized through a low half versus high half split, and a simple counting argument guarantees these 2 independent maximums can always be achieved simultaneously by a single carefully constructed pairing based on combined category membership.

### Common Mistakes

- Assuming a single coordinate based sort and direct half pairing alone achieves the true optimum, without accounting for the other coordinate's contribution.
- Forgetting to verify why the 4 combined category sizes always pair up correctly, and instead assuming this without the underlying counting proof.
- Pairing across mismatched categories, which fails to guarantee both the horizontal and vertical sums reach their individual maximums simultaneously.
- Attempting an expensive general bipartite matching approach when the simpler category based pairing already achieves the exact optimum.

### Edge Cases

| Case | Detail |
|---|---|
| The smallest possible input of exactly 2 points | Correctly handled by the same general approach, trivially pairing the only 2 available points together. |
| Many points sharing the exact same horizontal or vertical coordinate | Still correctly handled, since the half split only depends on relative sorted order, not on strictly distinct values. |
| All points lying on a single horizontal or vertical line | Still correctly handled, since the coordinate decomposition naturally accounts for a zero contribution along the degenerate axis. |
| Points already forming an extreme, spread out arrangement | Still correctly handled, since the median split and category pairing approach works identically regardless of the specific point distribution. |

### Interview Tips

This problem rewards recognizing that Manhattan distance's clean separability into independent axis components turns a seemingly complex 2 dimensional matching optimization into 2 much simpler 1 dimensional problems, combined through a clever counting argument. Clearly explaining why the 4 combined category sizes are always guaranteed to pair up correctly, using only the fact that each individual half split contains exactly half the points, demonstrates a rigorous, proof backed constructive approach.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if distance were measured using ordinary Euclidean distance instead, think about how the clean additive separability into independent horizontal and vertical components would be lost, requiring a fundamentally different optimization approach.  
>   
> If they say can you prove why the 4 category sizes always pair up correctly, think about writing out the counting relationships between the high and low group sizes for each coordinate and combining them algebraically.  
>   
> If they say what if pairs needed to satisfy an additional constraint, such as a maximum allowed distance, think about how the clean category based pairing might need to be replaced with a more general constrained matching approach.

### Interview Follow up Questions

- Can you prove algebraically why the 4 combined category sizes are always guaranteed to pair up correctly?
- How would this approach change if distance were measured using ordinary Euclidean distance instead of Manhattan distance?
- What would you do if the pairing also needed to satisfy some additional constraint on which points can be paired together?
- Why does achieving both independent coordinate maximums simultaneously guarantee the true global optimum for the combined problem?

### Pattern Connections

- Median split maximization for sums of absolute differences, a classical 1 dimensional optimization result reused across many distance related problems.
- Independent coordinate decomposition, a common technique for reducing 2 dimensional Manhattan distance problems into 2 separate 1 dimensional ones.
- Counting argument based matching construction, a recurring technique whenever a combinatorial matching problem can be solved by proving group sizes always align correctly.

> **Complexity Summary**
> 
> The optimized method runs in O(point count log point count) time from the 2 coordinate sorts, with O(point count) additional space for the category groupings.

---

## Final Summary

- Pattern: independent coordinate decomposition combined with a median split maximization and a category based counting argument.
- Core Idea: Manhattan distance splits into independent horizontal and vertical sums, each maximized by a low half versus high half split, and a counting argument guarantees both maximums are achievable by a single pairing.
- Time: O(point count log point count) for the optimized sort based method, compared to an explosively large brute force search.
- Space: O(point count) for storing the sorted orders and category groupings.
- Most Important Observation: the 4 combined high or low category sizes always pair up correctly, guaranteed purely by the fact that each individual coordinate split contains exactly half the points.
- Interview Difficulty: intermediate, combining a classical median maximization result with a clean counting based construction proof.
- One line memory trick: split by each coordinate independently, categorize by combined membership, and pair matched size categories directly.

---

# Practice in the code editor

## Problem

You are given n points (x_i, y_i) on the plane, where n is even. The points are numbered from 1 to n in input order.

Select n / 2 pairs (a_1, b_1), (a_2, b_2), ..., (a_(n/2), b_(n/2)) such that every point index appears in exactly one pair, so the pairs are disjoint and cover all points. The goal is to maximize the total Manhattan distance over all pairs:

|x_(a_1) - x_(b_1)| + |y_(a_1) - y_(b_1)| + |x_(a_2) - x_(b_2)| + |y_(a_2) - y_(b_2)| + ... + |x_(a_(n/2)) - x_(b_(n/2))| + |y_(a_(n/2)) - y_(b_(n/2))|.

Points may coincide (two points can have the same coordinates); they are still different points with different indices.

Input format: The first line contains an integer t, the number of test cases. The first line of each test case contains an even integer n, the number of points. Each of the next n lines contains two integers x_i and y_i, the coordinates of point i.

Output format: for each test case print n / 2 lines, each with the two indices of one pair, smaller index first, and the lines sorted by their first index. Codeforces accepts any optimal pairing; on this website print this one: the left group is the n / 2 points with the smallest x (ties broken by smaller index) and the lower group is the n / 2 points with the smallest y (same tie rule). In index order, pair the points that are left and lower with the points that are right and upper, and the points that are left and upper with the points that are right and lower. Both groups always have matching sizes, and this pairing is optimal.

## Examples

**Example 1**

```
Input:  t = 1, points = (1,1), (3,0), (4,2), (3,4)
Output: 1 3
2 4
```

By x the left group is points 1 (x = 1) and 2 (x = 3, smaller index than point 4). By y the lower group is points 2 (y = 0) and 1 (y = 1). Points 1 and 2 are left and lower, points 3 and 4 are right and upper, so the pairs are (1, 3) and (2, 4). Their distances are 3 + 1 = 4 and 0 + 4 = 4, a total of 8, which is the maximum.
**Example 2**

```
Input:  t = 1, points = (0,0), (10,0), (0,10), (10,10), (5,5), (2,8)
Output: 1 4
2 3
5 6
```

The left group is points 1, 3 and 6 (x = 0, 0, 2) and the lower group is points 1, 2 and 5 (y = 0, 0, 5). Point 1 is left and lower, point 4 is right and upper, so they pair. Points 3 and 6 are left and upper, points 2 and 5 are right and lower, so 3 pairs with 2 and 6 pairs with 5. Sorted, the lines are 1 4, 2 3 and 5 6.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 2 * 10^5`
- `n is even`
- `-10^6 <= x_i, y_i <= 10^6`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Manhattan distance splits into independent horizontal and vertical sums.

</details>

<details><summary>Hint 2</summary>

Each sum alone is maximized by a low half versus high half split on that coordinate.

</details>

<details><summary>Hint 3</summary>

Categorize points by combined high/low membership on both coordinates; matched-size categories always pair up.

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
1
4
1 1
3 0
4 2
3 4
```

Expected output:

```
1 3
2 4
```

