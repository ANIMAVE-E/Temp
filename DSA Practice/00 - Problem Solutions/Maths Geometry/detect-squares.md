# Detect Squares

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: hash-table, design, maths · Category: Maths Geometry

> Checking every triple of points directly versus a point count map with direct corner lookups.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/detect-squares  
Code editor: https://algorithmxlr8.io/solve-dsa/detect-squares

## 1. Problem Statement

**Problem Summary:** Design a data structure that supports adding points one at a time, and answering count queries, where a query returns the number of ways to choose three additional already added points that, together with the query point, form an axis aligned square with a positive side length.

![](../images/detect-squares/1786175591163-733199517.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Operations | add, which inserts a point, and count, which answers how many valid squares can be formed using a given query point plus three already added points. |
| Constraint | The square must be axis aligned, meaning its sides are parallel to the x and y axes, and it must have a positive side length, a single point does not count. |
| Repeats | The exact same point can be added more than once, and each occurrence counts separately when forming squares. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Hash map of point counts, using shared x or y coordinates to directly compute the two other required corners of a candidate square. |
| Difficulty | Intermediate |
| Tags | Hash Table, Design, Maths |
| Interview Focus | Realising that fixing one point sharing the query's x coordinate completely determines the square's side length and the positions of its other two corners. |

---

## 3. Understand the Problem

An axis aligned square with a given query corner is completely determined once one other corner sharing the query's x coordinate is chosen, since that immediately fixes the side length and the positions of the remaining two corners.

> **Imagine laying square tiles on a grid, where one corner of a tile and a second point directly above or below it, sharing the same x position, are already known. That pair alone completely determines where the other two corners of that specific square tile must sit, since a square has fixed proportions once one full side is known.**
> 
> Analogy: Completing A Square Tile Pattern From One Known Edge

![](../images/detect-squares/1786175591813-229667556.png)

*All four corners share x or y coordinates in pairs, and the side lengths must be equal*

---

## 4. Understand with Examples

### Example: points added at (3,10), (11,2), (3,2), then querying (11,10)

| Step | Result |
|---|---|
| (3,2) shares y with (11,2), and (3,10) with the query, forming one valid square | 1 square counted |
| Answer | 1 |

### Example: querying a point with no matching added points at all

| Step | Result |
|---|---|
| No points share the query's x coordinate | no candidate squares exist |
| Answer | 0 |

### Edge case: the same point added multiple times

If the same coordinate is added more than once, each occurrence is treated as a separate usable point, which can multiply the number of valid squares counted for a given query.

---

## 5. How Should We Think?

Checking every combination of four points directly for a valid square is straightforward but slow. Using the query point and simple coordinate relationships narrows the search dramatically.

> 💡 **How Should We Think?**
> 
> Observation 1: For a query point, any added point that shares its x coordinate but has a different y coordinate is a candidate to be the corner directly above or below the query in a square.  
>   
> Observation 2: The vertical distance between the query and this candidate point fixes the square's side length, which also fixes the x coordinate of the other two required corners, shifted left or right by that same distance.  
>   
> Observation 3: The number of times each of these other two required corners has actually been added, tracked using a hash map of point counts, directly gives how many ways this specific candidate can complete a full square.  
>   
> Observation 4: Summing this contribution over every point sharing the query's x coordinate gives the total count of valid squares for that query.

![](../images/detect-squares/1786175592430-698750878.png)

*One shared x coordinate point fixes the whole square, only the other two corners need checking*

Using one shared coordinate point to fix the entire square, then checking the other two corners with direct hash map lookups, avoids ever comparing unrelated groups of points.

---

## 6. Brute Force Solution

For a given query point, check every possible group of three added points together, testing whether they, combined with the query, form a valid axis aligned square.

### Step by step algorithm

- For every combination of three added points, check whether they together with the query point form four corners of a valid square.
- A valid square requires the correct pairing of shared x and y coordinates, and all four sides equal in length.
- Count every combination that passes this check.

![](../images/detect-squares/1786175593380-41686000.png)

*Brute force, check every combination of points for a valid square with the query point*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class DetectSquares {
public:
    vector<pair<int,int>> points;

    void add(vector<int> point) {
        points.push_back({point[0], point[1]});
    }

    bool isSquare(pair<int,int> a, pair<int,int> b, pair<int,int> c, pair<int,int> d) {
        vector<pair<int,int>> pts = {a, b, c, d};
        // check all combinations of side lengths for an axis aligned square (simplified brute check)
        sort(pts.begin(), pts.end());
        int x1 = pts[0].first, y1 = pts[0].second;
        int x2 = pts[3].first, y2 = pts[3].second;
        int side = x2 - x1;
        if (side <= 0 || side != y2 - y1) return false;
        set<pair<int,int>> need = {{x1,y1}, {x1,y2}, {x2,y1}, {x2,y2}};
        set<pair<int,int>> have(pts.begin(), pts.end());
        return need == have;
    }

    int count(vector<int> query) {
        pair<int,int> q = {query[0], query[1]};
        int total = 0;
        int n = (int)points.size();
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                for (int k = 0; k < n; k++) {
                    if (isSquare(q, points[i], points[j], points[k])) total++;   // checks every triple directly
                }
        return total / 8;    // each valid square gets counted multiple times due to ordering
    }
};
```

**java**

```java
import java.util.*;

public class Main {
    List<int[]> points = new ArrayList<>();

    void add(int[] point) {
        points.add(point);
    }

    boolean isSquare(int[] a, int[] b, int[] c, int[] d) {
        int[][] pts = {a, b, c, d};
        Arrays.sort(pts, (p, q) -> p[0] != q[0] ? p[0] - q[0] : p[1] - q[1]);
        int x1 = pts[0][0], y1 = pts[0][1];
        int x2 = pts[3][0], y2 = pts[3][1];
        int side = x2 - x1;
        if (side <= 0 || side != y2 - y1) return false;
        Set<String> need = new HashSet<>(Arrays.asList(x1+","+y1, x1+","+y2, x2+","+y1, x2+","+y2));
        Set<String> have = new HashSet<>();
        for (int[] p : pts) have.add(p[0] + "," + p[1]);
        return need.equals(have);
    }

    int count(int[] query) {
        int total = 0;
        int n = points.size();
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                for (int k = 0; k < n; k++) {
                    if (isSquare(query, points.get(i), points.get(j), points.get(k))) total++;   // checks every triple directly
                }
        return total / 8;      // each valid square gets counted multiple times due to ordering
    }
}
```

**python**

```python
class DetectSquares:
    def __init__(self):
        self.points = []

    def add(self, point):
        self.points.append(tuple(point))

    def is_square(self, a, b, c, d):
        pts = sorted([a, b, c, d])
        x1, y1 = pts[0]
        x2, y2 = pts[3]
        side = x2 - x1
        if side <= 0 or side != y2 - y1:
            return False
        need = {(x1, y1), (x1, y2), (x2, y1), (x2, y2)}
        have = set(pts)
        return need == have

    def count(self, query):
        q = tuple(query)
        total = 0
        n = len(self.points)
        for i in range(n):
            for j in range(n):
                for k in range(n):
                    if self.is_square(q, self.points[i], self.points[j], self.points[k]):
                        total += 1          # checks every triple directly
        return total // 8       # each valid square gets counted multiple times due to ordering
```

### Why the code is written this way

- Every possible triple of added points is combined with the query to check for a valid square, guaranteeing no valid square is missed.
- Dividing the final total accounts for the fact that the same valid square gets discovered multiple times through different orderings of the same three points.

---

## 7. Analyze the Brute Force

This checks every possible combination, so it always finds the correct count of valid squares for a query.

> **Note**
> 
> **Time:** O of n cubed per query, where n is the number of added points, since every triple is checked.  
> **Space:** O(n), for storing the added points.

**Limitation:** checking every triple of points is extremely slow whenever many points have been added, especially since most triples have no realistic chance of forming a square with the query at all.

---

## 8. Optimize the Solution

> 💡 **Why A Point Count Map Turns This Into Direct Lookups**
> 
> Why checking every triple is unnecessary: only points sharing the query's exact x coordinate could ever be the corner directly above or below it in a square, every other point can be ignored immediately.  
>   
> What changes: keep a hash map counting how many times each point has been added. For a query, only consider added points sharing its x coordinate, use each one to compute the required other two corners directly through simple coordinate arithmetic, and look up their counts instead of searching for them.

Maintain a hash map from point to how many times it has been added. For a count query, for every added point sharing the query's x coordinate and a different y coordinate, treat the vertical distance between them as the square's side length, compute the two other required corners using that side length, and multiply together the counts of the query sharing point and both required corners, adding this product to the running total.

---

## 9. Optimized Solution

Each candidate square is confirmed or ruled out using only a couple of hash map lookups, instead of comparing full sets of points.

### Dry run for added points (3,10), (11,2), (3,2), querying (11,10)

| Shared x Point | Side Length | Other Two Corners Needed | Contribution |
|---|---|---|---|
| (3,10) | 8, the y difference | (3,10) and (11,2) | both present, contributes 1 |

![](../images/detect-squares/1786175594196-770894347.png)

*Every point sharing the query's x coordinate is a candidate for one full square*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class DetectSquares {
public:
    map<pair<int,int>, int> pointCount;

    void add(vector<int> point) {
        pointCount[{point[0], point[1]}]++;
    }

    int count(vector<int> query) {
        int qx = query[0], qy = query[1];
        int total = 0;
        for (auto& [pt, cnt] : pointCount) {
            int px = pt.first, py = pt.second;
            if (px != qx || py == qy) continue;             // must share x, but be a different point
            int side = py - qy;
            pair<int,int> corner1 = {qx + side, qy};
            pair<int,int> corner2 = {qx + side, py};
            if (pointCount.count(corner1) && pointCount.count(corner2)) {
                total += cnt * pointCount[corner1] * pointCount[corner2];
            }
        }
        return total;
    }
};
```

**java**

```java
import java.util.*;

public class Main {
    Map<Long, Integer> pointCount = new HashMap<>();

    long key(int x, int y) {
        return ((long) x << 32) | (y & 0xffffffffL);
    }

    void add(int[] point) {
        long k = key(point[0], point[1]);
        pointCount.put(k, pointCount.getOrDefault(k, 0) + 1);
    }

    int count(int[] query) {
        int qx = query[0], qy = query[1];
        int total = 0;
        for (Map.Entry<Long, Integer> e : pointCount.entrySet()) {
            int px = (int) (e.getKey() >> 32);
            int py = (int) (long) e.getKey();
            if (px != qx || py == qy) continue;               // must share x, but be a different point
            int side = py - qy;
            long corner1 = key(qx + side, qy);
            long corner2 = key(qx + side, py);
            if (pointCount.containsKey(corner1) && pointCount.containsKey(corner2)) {
                total += e.getValue() * pointCount.get(corner1) * pointCount.get(corner2);
            }
        }
        return total;
    }
}
```

**python**

```python
from collections import defaultdict


class DetectSquares:
    def __init__(self):
        self.point_count = defaultdict(int)

    def add(self, point):
        self.point_count[tuple(point)] += 1

    def count(self, query):
        qx, qy = query
        total = 0
        for (px, py), cnt in list(self.point_count.items()):
            if px != qx or py == qy:
                continue                       # must share x, but be a different point
            side = py - qy
            corner1 = (qx + side, qy)
            corner2 = (qx + side, py)
            if corner1 in self.point_count and corner2 in self.point_count:
                total += cnt * self.point_count[corner1] * self.point_count[corner2]
        return total
```

### Why This Works

Any point sharing the query's x coordinate is, by definition, a candidate for the corner directly above or below the query in an axis aligned square. The vertical distance to it fixes the exact side length, and therefore the exact positions of the two remaining corners, which can be checked instantly through the point count map rather than searched for. Multiplying the three relevant counts together correctly accounts for repeated points contributing multiple distinct squares.

> **Note**
> 
> **Time:** O(n) per query in the worst case, checking every distinct added point sharing the query's x coordinate.  
> **Space:** O(n), for the point count map.

---

## 10. Complexity Comparison

![](../images/detect-squares/1786175594946-77606781.png)

*Storing point counts turns square counting into fast direct lookups instead of full combination checks*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every triple of points | O(n cubed) per query | O(n) | Correct but far too slow once many points have been added. |
| Point count map with direct corner lookups | O(n) per query | O(n) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a strong example of using one shared coordinate to fully determine a geometric shape, then confirming the rest of it through fast lookups rather than search.

### Common Mistakes

- Forgetting to exclude the query point itself when looking for points sharing its x coordinate.
- Not accounting for repeated points correctly, which requires multiplying counts together rather than just checking for presence.
- Only checking points sharing the x coordinate and forgetting that the same logic could also be applied using shared y coordinates, though one direction alone is sufficient if applied consistently.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No points added yet | Every query returns 0. |
| The exact same point added multiple times | Increases the multiplier for any square using that point as a corner. |
| A query point that was never actually added itself | Still works correctly, since the query only needs to combine with existing added points. |

### Interview Tips

Explain clearly why fixing one shared coordinate point determines the entire square, since this insight is what turns an expensive search into a handful of direct lookups.

> **Note**
> 
> If the interviewer asks **"how would you handle squares that are not axis aligned"**, think: this specific technique relies heavily on axis alignment to compute corners through simple coordinate shifts, a rotated square would need a fundamentally different, more general geometric approach.

### Interview Follow-up Questions

- How would you extend this to count rectangles instead of only squares?
- How would you support removing a point, not just adding one?
- What changes if points could have floating point coordinates instead of integers?

### Pattern Connections

- Two Sum, which uses a similar hash map lookup idea to avoid comparing every pair directly.
- Number of Boomerangs, another geometry counting problem that uses distance based hash map grouping to avoid brute force pairwise comparisons.

> **Note**
> 
> Brute force: O(n cubed) time per query, O(n) space. Optimized: O(n) time per query, O(n) space.

---

## 12. Final Summary

- **Pattern:** hash map of point counts, using one shared coordinate to fix an entire axis aligned square.
- **Core Idea:** a point sharing the query's x coordinate fixes the side length, and the other two required corners can be checked with direct lookups.
- **Time:** O(n cubed) per query for the brute force, O(n) per query for the optimized version.
- **Space:** O(n) for both solutions.
- **Most Important Observation:** repeated points must be handled by multiplying counts together, not just checking existence.
- **Interview Difficulty:** medium, the key insight is recognising how much one shared coordinate point actually determines.
- **One line memory trick:** a shared x coordinate point fixes the square, multiply the counts of all three needed corners.

---

# Practice in the code editor

## Problem

You are given a stream of points on the X-Y plane. Design an algorithm that:
- Adds new points from the stream into a data structure. Duplicate points are allowed and should be treated as different points.
- Given a query point, counts the number of ways to choose three points from the data structure such that the three points and the query point form an axis-aligned square with positive area.

An axis-aligned square is a square whose edges are all the same length and are either parallel or perpendicular to the x-axis and y-axis. Positive area means the side length must be greater than 0, so a query point never pairs with copies of itself.

Implement the DetectSquares class:
- add(point) adds a new point = [x, y] to the data structure.
- count(point) counts the number of ways to form axis-aligned squares with point = [x, y] as described above. The query point itself is not added.

Because duplicates count as different points, if a corner is stored twice it contributes two ways. In general, for a square whose other three corners are stored a, b and c times, the query adds a * b * c ways.

Input format: the first line is q, the number of calls. Each of the next q lines is "add x y" or "count x y".

Output format: print one line per call: null for add and the returned number for count.

## Examples

**Example 1**

```
Input:  ["add","add","add","count","count","add","count"] with [[3,10],[11,2],[3,2],[11,10],[14,8],[11,2],[11,10]]
Output: null
null
null
1
0
null
2
```

count([11,10]) finds the square with corners [3,10], [11,2] and [3,2], so it returns 1. count([14,8]) finds no square and returns 0. After [11,2] is added a second time, count([11,10]) can use either copy of [11,2], so it returns 2.
**Example 2**

```
Input:  ["add","add","add","count","count"] with [[0,0],[0,2],[2,0],[2,2],[1,1]]
Output: null
null
null
1
0
```

With [0,0], [0,2] and [2,0] stored, the query [2,2] completes one square of side 2. The query [1,1] shares no row or column with any stored point that could form a square, so it returns 0.
**Example 3**

```
Input:  ["count"] with [[5,5]]
Output: 0
```

No points are stored, so no square can be formed.

## Constraints

- `point.length == 2`
- `0 <= x, y <= 1000`
- `At most 3000 calls in total will be made to add and count`

## Hints

<details><summary>Hint 1</summary>

Store a count for every point.

</details>

<details><summary>Hint 2</summary>

For a query (x, y), try every stored point (px, py) as the diagonal corner.

</details>

<details><summary>Hint 3</summary>

It works when |px - x| == |py - y| != 0; multiply the counts of the other two corners.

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
7
add 3 10
add 11 2
add 3 2
count 11 10
count 14 8
add 11 2
count 11 10
```

Expected output:

```
null
null
null
1
0
null
2
```

