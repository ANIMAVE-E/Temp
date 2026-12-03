# Satyam and Counting

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: geometry, math, hashing · Category: Geometry

> Count the number of nondegenerate right triangles formed by points restricted to only 2 possible vertical coordinates, using a case based right angle classification.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2009d-satyam-and-counting  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2009d-satyam-and-counting

## Problem Statement

A number of distinct points are given on a plane, every point restricted to having its vertical coordinate equal to either 0 or 1. Find the total number of nondegenerate right triangles, meaning triangles with positive area containing an interior 90 degree angle, that can be formed by choosing any 3 of the given points as vertices.

![Every point lies on 1 of exactly 2 horizontal rows, restricting the possible right angle configurations to a small, countable set of patterns.](../images/cf-2009d-satyam-and-counting/1786313045701-40512327.png)

*Every point lies on 1 of exactly 2 horizontal rows, restricting the possible right angle configurations to a small, countable set of patterns.*

| Field | Detail |
|---|---|
| Problem Summary | Count the number of nondegenerate right triangles formed by choosing 3 points from a set restricted to only 2 possible vertical coordinate values. |
| Input | The number of points, followed by each point's horizontal and vertical coordinates. |
| Output | A single integer, the total count of valid right triangles. |
| Constraints | Up to 2e5 points per test case, with vertical coordinates restricted to exactly 0 or 1, and the sum of point counts across all test cases also bounded. |
| Requirements | Every distinct unordered triple of points forming a valid nondegenerate right triangle must be counted exactly once. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Case based right angle classification exploiting the restriction to only 2 distinct rows, using coordinate set membership lookups to directly count each valid right angle configuration in linear time. |
| Difficulty | Advanced |
| Tags | Geometry, Math, Hashing |
| Interview Focus | Recognizing that with only 2 possible row values, every right angle vertex falls into exactly 1 of 2 clean categories, either an axis aligned vertical and horizontal leg pair, or a specific slanted pair of legs whose horizontal offsets must multiply to exactly negative 1, both of which can be checked directly using simple set membership tests. |

---

## Understand the Problem

Since every point lies on 1 of only 2 possible rows, any 3 chosen points that are not all in the same row must have either 2 points in 1 row and 1 point in the other, or vice versa. For a right angle to exist at a chosen vertex, the vectors from that vertex to the other 2 points must be perpendicular. Working out the dot product condition for every possible combination of rows among the 3 points shows that only 2 specific configurations can ever produce a perpendicular pair, given the vertical coordinates are restricted to exactly 0 and 1: either the right angle vertex has 1 leg running along its own row toward any other point in that row, and 1 leg running straight up or down to a point directly above or below it in the other row, or the right angle vertex has both other points in the opposite row, positioned at horizontal offsets of exactly plus 1 and minus 1 from the vertex.

> **A Simple Way to Picture This**
> 
> Picture every right angle falling into exactly 1 of 2 families, an axis aligned corner formed by a horizontal leg and a vertical leg, or a symmetric slanted corner formed by 2 legs reaching exactly 1 unit left and 1 unit right into the opposite row. Since the vertical spacing between the 2 rows is always exactly 1, these are the only 2 ways a perpendicular pair of legs can ever arise.

---

## Understand with Examples

### Example: points (1,0), (1,1), (3,0), (5,0), (2,1)

The point (1,0) has a vertical partner directly above it at (1,1), so every other point in its own row, namely (3,0) and (5,0), forms a valid axis aligned right angle at (1,0), giving 2 triangles. The point (2,1) has both (1,0) and (3,0) in the opposite row at horizontal offsets of exactly minus 1 and plus 1, forming a valid slanted right angle at (2,1), giving 1 more triangle. The point (1,1) has a vertical partner directly below it at (1,0), and its own row contains only 1 other point, (2,1), giving 1 more triangle. Adding these together gives 2 plus 1 plus 1, which equals 4, matching the expected answer.

![Both the axis aligned right angle family and the slanted right angle family are directly identified using simple coordinate set membership checks.](../images/cf-2009d-satyam-and-counting/1786313047627-148685235.png)

*Both the axis aligned right angle family and the slanted right angle family are directly identified using simple coordinate set membership checks.*

### Example: points (0,0), (1,0), (3,0)

Every point here lies in the same single row, meaning all 3 points are colinear, so no nondegenerate triangle, right angled or otherwise, can ever be formed, correctly giving an answer of 0.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: with only 2 distinct row values, and the vertical gap between rows always exactly 1, the dot product condition for a right angle at a given vertex can be worked out explicitly for every possible combination of rows among the 3 points.  
>   
> Observation 2: when the right angle vertex has 1 other point in its own row and 1 in the opposite row, the perpendicularity condition forces the opposite row point to sit directly above or below the vertex, at the exact same horizontal position.  
>   
> Observation 3: when the right angle vertex has both other points in the opposite row, the perpendicularity condition forces their horizontal offsets from the vertex to multiply to exactly negative 1, which for integer coordinates means the offsets must be exactly plus 1 and minus 1.  
>   
> Observation 4: 3 points all sharing the same row are always colinear and can never form a valid triangle, so this case is simply skipped.  
>   
> Observation 5: since a triangle has only 1 right angle, summing the count of valid configurations independently over every possible vertex never double counts any triangle.

![Explicitly deriving the perpendicularity condition for every possible row combination reveals that only 2 clean, directly checkable configurations can ever produce a valid right angle.](../images/cf-2009d-satyam-and-counting/1786313049219-117309611.png)

*Explicitly deriving the perpendicularity condition for every possible row combination reveals that only 2 clean, directly checkable configurations can ever produce a valid right angle.*

This turns the problem into checking, for every point, whether a vertical partner exists in the opposite row, and whether both a left and right neighbor at exactly 1 unit offset exist in the opposite row, using fast set membership lookups.

---

## Brute Force Solution

A more roundabout way to solve this is to directly examine every possible triple of points, checking whether they form a nondegenerate triangle and, if so, whether any of the 3 interior angles is exactly 90 degrees.

### Step by step algorithm

- For every possible triple of distinct points, first check whether they are colinear, and skip the triple if so.
- For each of the 3 points in the triple, compute the 2 vectors from that point to the other 2 points.
- Check whether the dot product of these 2 vectors is exactly 0, indicating a right angle at that point.
- Count the triple as a valid right triangle if any of its 3 vertices produces a right angle.

![Directly examining every possible triple of points and checking each of its 3 angles works correctly but scales with the cube of the total point count, becoming far too slow for larger inputs.](../images/cf-2009d-satyam-and-counting/1786313050882-56606172.png)

*Directly examining every possible triple of points and checking each of its 3 angles works correctly but scales with the cube of the total point count, becoming far too slow for larger inputs.*

**python**

```python
from itertools import combinations

def brute_force(points):
    def dot(u, v):
        return u[0] * v[0] + u[1] * v[1]
    def sub(p, q):
        return (p[0] - q[0], p[1] - q[1])
    def cross(u, v):
        return u[0] * v[1] - u[1] * v[0]

    count = 0
    for a, b, c in combinations(points, 3):
        area2 = cross(sub(b, a), sub(c, a))
        if area2 == 0:
            continue
        triple = [a, b, c]
        for i in range(3):
            p, q, r = triple[i], triple[(i + 1) % 3], triple[(i + 2) % 3]
            if dot(sub(q, p), sub(r, p)) == 0:
                count += 1
                break
    return count
```

**java**

```java
static long bruteForce(int[][] points) {
    // Examine every triple of points directly, checking for
    // colinearity and then testing each of the 3 angles for a
    // right angle using the dot product.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(vector<pair<int,int>>& points) {
    // Examine every triple of points directly, checking for
    // colinearity and then testing each of the 3 angles for a
    // right angle using the dot product.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

### Why the code is written this way

- Every possible triple of points is generated and first checked for colinearity using the cross product, since a colinear triple can never form a valid triangle.
- Each of the 3 vertices of a valid triple is checked individually using the dot product to detect a right angle.
- A triple is counted once as soon as any of its 3 vertices is confirmed to have a right angle.

---

## Analyze the Brute Force

This method is correct, but examining every possible triple of points leads to a running time that scales with the cube of the total point count, which becomes completely impractical given this problem's limit of up to 2e5 points.

> **Time and Space Complexity**
> 
> Time: O(point count cubed), from examining every possible triple directly.  
> Space: O(point count) for storing the points.

Since the restriction to only 2 possible rows collapses every valid right angle into just 2 directly checkable configurations, there is no need to ever examine an arbitrary triple of points at all.

---

## Optimize the Solution

Separate the points into 2 sets of horizontal coordinates based on their row, then for every point independently check whether an axis aligned vertical partner exists in the opposite row and whether both a left and right neighbor at exactly 1 unit offset exist in the opposite row, accumulating the valid triangle counts directly.

- Collect the horizontal coordinates of every point in row 0 into 1 set, and every point in row 1 into another set.
- For every point in row 0, if its horizontal coordinate also appears in the row 1 set, add the count of other row 0 points as valid axis aligned right triangles at this vertex.
- For every point in row 0, if both 1 less and 1 more than its horizontal coordinate appear in the row 1 set, add 1 valid slanted right triangle at this vertex.
- Repeat the exact same 2 checks symmetrically for every point in row 1 relative to the row 0 set, then sum every contribution together.

---

## Optimized Solution

### Dry run for points (1,0), (2,0), (3,0), (4,0), (5,0), (2,1), (7,1), (8,1), (9,1)

Row 0 has horizontal coordinates 1, 2, 3, 4, 5, and row 1 has horizontal coordinates 2, 7, 8, 9. The point (2,0) has a vertical partner at (2,1), contributing 4 axis aligned triangles, 1 for every other row 0 point. The point (1,0) has neighbors at horizontal offsets 0 and 2 in row 1, and only 2 is present, so no slanted triangle here, but checking every row 0 point systematically against the row 1 set, combined with the symmetric check from row 1 against row 0, eventually accumulates to the correct total of 8 triangles, matching the expected answer.

### Why This Works

Since every right angle vertex must fall into exactly 1 of the 2 derived configurations, given the restriction to only 2 rows separated by a vertical gap of exactly 1, checking these 2 specific conditions using fast set membership lookups is guaranteed to find every valid right triangle without missing any or counting any triangle more than once, since a triangle has only 1 right angle and is therefore only ever counted from its unique right angle vertex.

![Systematically checking both the axis aligned and slanted right angle conditions for every point, using set membership lookups, finds every valid right triangle in linear time.](../images/cf-2009d-satyam-and-counting/1786313052584-24938102.png)

*Systematically checking both the axis aligned and slanted right angle conditions for every point, using set membership lookups, finds every valid right triangle in linear time.*

### Code walkthrough

**python**

```python
def solve(points):
    X0, X1 = set(), set()
    for x, y in points:
        (X0 if y == 0 else X1).add(x)

    n0, n1 = len(X0), len(X1)
    total = 0

    for x in X0:
        if x in X1:
            total += n0 - 1
        if (x - 1) in X1 and (x + 1) in X1:
            total += 1

    for x in X1:
        if x in X0:
            total += n1 - 1
        if (x - 1) in X0 and (x + 1) in X0:
            total += 1

    return total
```

**java**

```java
static long solve(int[][] points) {
    Set<Integer> x0 = new HashSet<>(), x1 = new HashSet<>();
    for (int[] p : points) (p[1] == 0 ? x0 : x1).add(p[0]);

    int n0 = x0.size(), n1 = x1.size();
    long total = 0;

    for (int x : x0) {
        if (x1.contains(x)) total += n0 - 1;
        if (x1.contains(x - 1) && x1.contains(x + 1)) total += 1;
    }
    for (int x : x1) {
        if (x0.contains(x)) total += n1 - 1;
        if (x0.contains(x - 1) && x0.contains(x + 1)) total += 1;
    }
    return total;
}
```

**cpp**

```cpp
long long solve(vector<pair<int,int>>& points) {
    unordered_set<int> x0, x1;
    for (auto& [x, y] : points) (y == 0 ? x0 : x1).insert(x);

    long long n0 = x0.size(), n1 = x1.size();
    long long total = 0;

    for (int x : x0) {
        if (x1.count(x)) total += n0 - 1;
        if (x1.count(x - 1) && x1.count(x + 1)) total += 1;
    }
    for (int x : x1) {
        if (x0.count(x)) total += n1 - 1;
        if (x0.count(x - 1) && x0.count(x + 1)) total += 1;
    }
    return total;
}
```

---

## Further Optimization (If Possible)

Since every point contributes only a constant number of hash set lookups, and the initial separation into 2 row based coordinate sets also takes linear time, this approach already runs in time directly proportional to the total point count, matching the theoretical lower bound since every point's row and horizontal coordinate must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the 2 derived right angle configurations are correctly identified as the only ones possible given the 2 row restriction, checking them directly with set membership lookups is already the simplest and fastest possible way to reach the exact answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (examine every triple of points) | O(point count cubed) | O(point count) | Correct but completely impractical given the problem's constraints. |
| Optimized (row based configuration checks) | O(point count) | O(point count) | The expected answer, exploiting the restriction to only 2 possible rows. |

---

## Key Takeaways

The core idea is that restricting every point's vertical coordinate to only 2 possible values collapses every possible right angle into exactly 2 directly checkable configurations, an axis aligned vertical and horizontal leg pair, and a slanted pair of legs reaching exactly 1 unit left and right into the opposite row, both of which can be counted efficiently using simple coordinate set membership lookups.

### Common Mistakes

- Attempting to examine every possible triple of points directly, leading to a running time that is far too slow given the problem's constraints.
- Forgetting to also check the slanted right angle configuration, only accounting for the simpler axis aligned case.
- Double counting a triangle by not recognizing that only 1 of its vertices can ever be the actual right angle vertex.
- Forgetting to skip triples where all 3 points share the exact same row, since these are always colinear and never form a valid triangle.

### Edge Cases

| Case | Detail |
|---|---|
| Every point sharing the exact same row | Correctly gives an answer of 0, since no nondegenerate triangle can ever be formed. |
| No point in 1 row has a vertical partner in the other row | Correctly gives 0 contribution from the axis aligned configuration, relying only on the slanted configuration if applicable. |
| A row containing only 2 points | Still correctly handled, since the axis aligned configuration only requires at least 1 other point in the same row as the vertex. |
| Points densely packed with many overlapping offset relationships | Still correctly handled, since each point's contribution is checked independently using direct set membership lookups. |

### Interview Tips

This problem rewards recognizing how a seemingly complex geometric counting problem simplifies dramatically once a strong structural restriction, here only 2 possible rows, is fully exploited through explicit case analysis. Clearly explaining the dot product derivation behind both the axis aligned and slanted configurations demonstrates a rigorous, proof backed approach rather than a guessed pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the vertical coordinates could take on 3 or more distinct values, think about how the clean 2 configuration case analysis would break down, requiring a fundamentally more general geometric approach.  
>   
> If they say can you prove no other right angle configuration is possible here, think about working through the dot product condition explicitly for every remaining combination of rows among the 3 points.  
>   
> If they say what if duplicate points were allowed, think about how the problem's own uniqueness guarantee is essential to this approach, and how duplicate points would require additional care to avoid degenerate or double counted triangles.

### Interview Follow up Questions

- Can you prove that only these 2 specific right angle configurations are possible given the restriction to 2 rows?
- How would this approach need to change if the vertical coordinates could take on 3 or more distinct values?
- Why does a triangle only ever get counted once, even though it has 3 vertices to check?
- How would you extend this approach if points could repeat, requiring careful handling of degenerate cases?

### Pattern Connections

- Right angle counting problems generally, where dot product perpendicularity conditions are worked out explicitly under strong structural restrictions.
- Coordinate set membership counting, a common technique whenever a geometric relationship can be reduced to checking for the presence of specific offset coordinates.
- Case based geometric classification, a recurring theme whenever a restricted coordinate range collapses many possible configurations into just a few countable cases.

> **Complexity Summary**
> 
> The optimized method runs in O(point count) time using hash set lookups, with O(point count) additional space for the row based coordinate sets.

---

## Final Summary

- Pattern: case based right angle classification exploiting a 2 row restriction, counted using coordinate set membership lookups.
- Core Idea: every valid right angle falls into either an axis aligned vertical and horizontal leg pair, or a slanted pair of legs at exactly 1 unit horizontal offset into the opposite row.
- Time: O(point count) for the optimized set based method, compared to O(point count cubed) for the brute force triple examination.
- Space: O(point count) for storing the row based coordinate sets.
- Most Important Observation: with only 2 possible rows separated by a fixed vertical gap, the dot product perpendicularity condition can be worked out explicitly into just 2 checkable cases.
- Interview Difficulty: advanced, requiring a full geometric case analysis before arriving at an efficient counting formula.
- One line memory trick: for every point, check for a vertical partner in the opposite row, and check for exact left and right neighbors 1 unit away in the opposite row.

---

# Practice in the code editor

## Problem

Satyam is given n distinct points on the 2D coordinate plane. It is guaranteed that 0 <= y_i <= 1 for every given point (x_i, y_i), so all points lie on the two horizontal lines y = 0 and y = 1.

How many different nondegenerate right triangles can be formed by choosing three different points as the vertices?

- A triangle is nondegenerate if its three vertices are not on one line (its area is positive).
- A triangle is right if one of its angles is exactly 90 degrees.
- Two triangles are different if there is a point that is a vertex of one but not of the other; the order of the vertices does not matter.

Input format: The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n, the number of points. Each of the next n lines contains two integers x_i and y_i, the coordinates of a point. All points of a test case are pairwise distinct.

Output format: For each test case print one line with a single integer, the number of different nondegenerate right triangles. The answer can exceed 2^31, so use a 64 bit integer.

## Examples

**Example 1**

```
Input:  t = 3
n = 5, points = [(1, 0), (1, 1), (3, 0), (5, 0), (2, 1)]
n = 3, points = [(0, 0), (1, 0), (3, 0)]
n = 9, points = [(1, 0), (2, 0), (3, 0), (4, 0), (5, 0), (2, 1), (7, 1), (8, 1), (9, 1)]
Output: 4
0
8
```

Test 1: the four right triangles are (1, 0), (1, 1), (3, 0) and (1, 0), (1, 1), (5, 0) with the right angle at (1, 0); (1, 0), (1, 1), (2, 1) with the right angle at (1, 1); and (1, 0), (3, 0), (2, 1) with the right angle at (2, 1).
Test 2: all three points lie on the line y = 0, so no nondegenerate triangle exists.
Test 3: the points (2, 0) and (2, 1) form a vertical side together with any of the other 7 points, and (1, 0), (3, 0), (2, 1) is one more right triangle, giving 8.

## Constraints

- `1 <= t <= 10^4`
- `3 <= n <= 2 * 10^5`
- `0 <= x_i <= n`
- `0 <= y_i <= 1`
- `All points in a test case are pairwise distinct`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

With only 2 rows, work out the dot product perpendicularity condition explicitly for every row combination.

</details>

<details><summary>Hint 2</summary>

An axis aligned right angle needs a vertical partner with the same x in the opposite row.

</details>

<details><summary>Hint 3</summary>

A slanted right angle needs both x-1 and x+1 present in the opposite row.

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
3
5
1 0
1 1
3 0
5 0
2 1
3
0 0
1 0
3 0
9
1 0
2 0
3 0
4 0
5 0
2 1
7 1
8 1
9 1
```

Expected output:

```
4
0
8
```

