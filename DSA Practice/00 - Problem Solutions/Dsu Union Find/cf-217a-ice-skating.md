# Ice Skating

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: dsu, union-find, connected-components · Category: Dsu Union Find

> Find the minimum number of new snow drifts needed to make every drift mutually reachable, using union find to group drifts sharing a row or column and counting the total number of separate groups.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-217a-ice-skating  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-217a-ice-skating

## Problem Statement

A set of snow drifts sit at distinct integer coordinates. Sliding from any drift continues in a straight line, north, south, east, or west, until landing on another drift that shares the same row or the same column. Find the minimum number of additional snow drifts needed so that every drift becomes reachable from every other drift.

![Sliding only ever connects drifts that share the exact same row or the exact same column, forming separate reachable groups.](../images/cf-217a-ice-skating/1786302461543-41170196.png)

*Sliding only ever connects drifts that share the exact same row or the exact same column, forming separate reachable groups.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of extra snow drifts needed so all existing drifts become mutually reachable through row and column sliding. |
| Input | The number of snow drifts, followed by each drift's integer coordinates. |
| Output | A single integer, the minimum number of additional drifts required. |
| Constraints | Up to 100 drifts, with coordinates up to 1000, all drift positions distinct. |
| Requirements | 2 drifts are directly reachable only if they share the exact same x coordinate or the exact same y coordinate. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU or union find, grouping drifts that share a row or column into connected components, then counting how many separate components exist. |
| Difficulty | Beginner |
| Tags | DSU, Union-Find, Connected Components |
| Interview Focus | Recognizing that sharing a row or column defines a connectivity relationship between drifts, and that connecting separate groups together always only needs 1 new drift per extra group, not more. |

---

## Understand the Problem

2 drifts are directly reachable from each other exactly when they share the same row or the same column, and reachability continues to chain through any sequence of such shared rows or columns. This means the drifts naturally split into separate connected groups, where every drift within 1 group can already reach every other drift in that same group, but drifts in different groups cannot reach each other at all. Since placing exactly 1 new connecting drift can always merge any 2 separate groups into 1, the minimum number of new drifts needed is simply 1 less than the total number of separate groups.

> **A Simple Way to Picture This**
> 
> Picture several separate train networks that never intersect anywhere. Connecting all of these networks into 1 giant network only ever requires building exactly 1 new connecting track between each additional isolated network and the rest, never more than that.

---

## Understand with Examples

### Example: drifts at (2, 1) and (1, 2)

These 2 drifts share neither the same x coordinate nor the same y coordinate, so they form 2 completely separate groups, each containing exactly 1 drift. Connecting these 2 separate groups into 1 requires exactly 1 new drift, matching the expected answer.

![2 drifts sharing neither a row nor a column form 2 separate groups, requiring exactly 1 new drift to connect them.](../images/cf-217a-ice-skating/1786302464384-562619654.png)

*2 drifts sharing neither a row nor a column form 2 separate groups, requiring exactly 1 new drift to connect them.*

### Example: drifts at (2, 1) and (4, 1)

These 2 drifts share the exact same y coordinate of 1, so they are already directly reachable from each other, forming a single connected group. Since there is already only 1 group, no new drifts are needed at all, matching the expected answer of 0.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: 2 drifts are directly connected exactly when they share the same row or the same column, and this connectivity chains transitively through any sequence of such shared lines.  
>   
> Observation 2: grouping every drift using this row or column sharing relationship naturally partitions all the drifts into separate connected components.  
>   
> Observation 3: since a single new drift can always be placed to directly connect any 2 existing drifts from 2 different groups, exactly 1 new drift is enough to merge any 2 separate groups into 1.  
>   
> Observation 4: connecting every extra group beyond the first one this way means the total number of new drifts needed is exactly 1 less than the total number of separate groups.

![Grouping drifts by shared rows and columns using union find, then counting groups, directly gives the minimum number of new drifts needed.](../images/cf-217a-ice-skating/1786302466131-530136703.png)

*Grouping drifts by shared rows and columns using union find, then counting groups, directly gives the minimum number of new drifts needed.*

This turns the whole problem into a union find construction, grouping drifts that share a row or column, then simply counting how many separate groups remain.

---

## Brute Force Solution

A more roundabout way to solve this is to build a direct graph connecting every pair of drifts that share a row or column, then run a separate traversal, such as depth first search, to discover and count every connected group.

### Step by step algorithm

- For every pair of drifts, check whether they share the same x coordinate or the same y coordinate.
- If they do, add a direct connection between them in a graph.
- Run a traversal, such as depth first search, starting from every unvisited drift to discover 1 complete connected group at a time.
- Count the total number of separate groups discovered, and subtract 1 to get the final answer.

![Checking every pair of drifts directly, then traversing the resulting graph, correctly finds every connected group, just less efficiently.](../images/cf-217a-ice-skating/1786302468407-298933581.png)

*Checking every pair of drifts directly, then traversing the resulting graph, correctly finds every connected group, just less efficiently.*

**python**

```python
def brute_force(n, pts):
    adj = [[] for _ in range(n)]
    for i in range(n):
        for j in range(i + 1, n):
            if pts[i][0] == pts[j][0] or pts[i][1] == pts[j][1]:
                adj[i].append(j)
                adj[j].append(i)

    visited = [False] * n
    groups = 0
    for start in range(n):
        if visited[start]:
            continue
        groups += 1
        stack = [start]
        visited[start] = True
        while stack:
            cur = stack.pop()
            for nxt in adj[cur]:
                if not visited[nxt]:
                    visited[nxt] = True
                    stack.append(nxt)
    return groups - 1
```

**java**

```java
static int bruteForce(int n, int[][] pts) {
    // Directly connect every pair sharing a row or column, then
    // traverse to count the separate groups.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<pair<int,int>>& pts) {
    // Directly connect every pair sharing a row or column, then
    // traverse to count the separate groups.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

### Why the code is written this way

- Every pair of drifts is directly compared to check for a shared row or column.
- A standard graph traversal discovers 1 complete connected group at a time, starting from any unvisited drift.
- The final answer subtracts 1 from the total group count, since connecting every extra group only needs 1 new drift each.

---

## Analyze the Brute Force

This method is correct, and since n is small here, at most 100, checking every pair directly is already fast enough in practice, giving a cost that grows quadratically with the number of drifts, which remains comfortably efficient at this problem's given constraints.

> **Time and Space Complexity**
> 
> Time: O(n squared) for checking every pair, plus O(n squared) for the traversal in the worst case.  
> Space: O(n squared) for storing every direct connection in the worst case.

Since this problem's constraints are small, the quadratic brute force approach runs quickly enough, but a union find based approach remains cleaner and scales far better if the number of drifts were much larger.

---

## Optimize the Solution

Use a union find structure, grouping every drift sharing the same x coordinate together, and separately grouping every drift sharing the same y coordinate together, then counting the total number of separate groups that remain.

- Initialize a union find structure with 1 node per drift.
- Group drifts by their x coordinate, and for every such group, union all its members together.
- Group drifts by their y coordinate, and for every such group, union all its members together as well.
- Count the total number of separate groups remaining, then subtract 1 to get the final answer.

---

## Optimized Solution

### Dry run for drifts at (2, 1) and (1, 2)

Grouping by x coordinate gives 2 separate groups, since 1 drift has x equal to 2 and the other has x equal to 1. Grouping by y coordinate also gives 2 separate groups, since 1 drift has y equal to 1 and the other has y equal to 2. No shared x or y values exist anywhere, so no unions ever happen, leaving 2 completely separate groups. Subtracting 1 gives a final answer of 1, matching the expected answer.

### Why This Works

Since union find correctly and efficiently merges drifts sharing any row or column into their true connected groups regardless of processing order, and connecting any 2 separate groups always only ever requires exactly 1 new drift placed to directly link them, counting the final number of groups and subtracting 1 exactly gives the minimum number of new drifts needed to make every single drift mutually reachable.

![Grouping drifts by shared x and y coordinates using union find directly reveals every true connected group in the layout.](../images/cf-217a-ice-skating/1786302470209-410249243.png)

*Grouping drifts by shared x and y coordinates using union find directly reveals every true connected group in the layout.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n):
        self.parent = list(range(n))
        self.rank = [0] * n

    def find(self, x):
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x

    def union(self, x, y):
        rx, ry = self.find(x), self.find(y)
        if rx == ry:
            return
        if self.rank[rx] < self.rank[ry]:
            rx, ry = ry, rx
        self.parent[ry] = rx
        if self.rank[rx] == self.rank[ry]:
            self.rank[rx] += 1


def solve(n, pts):
    dsu = DSU(n)
    from collections import defaultdict
    x_groups = defaultdict(list)
    y_groups = defaultdict(list)
    for i, (x, y) in enumerate(pts):
        x_groups[x].append(i)
        y_groups[y].append(i)

    for group in list(x_groups.values()) + list(y_groups.values()):
        for k in range(1, len(group)):
            dsu.union(group[0], group[k])

    roots = set(dsu.find(i) for i in range(n))
    return len(roots) - 1
```

**java**

```java
static int solve(int n, int[][] pts) {
    // Group drifts sharing an x coordinate, and separately group
    // drifts sharing a y coordinate, unioning each group together,
    // then count the total number of separate groups minus 1.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
int solve(int n, vector<pair<int,int>>& pts) {
    // Group drifts sharing an x coordinate, and separately group
    // drifts sharing a y coordinate, unioning each group together,
    // then count the total number of separate groups minus 1.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since union find with path compression and union by rank runs in nearly constant time per operation, and grouping drifts by coordinate value through a hash map avoids ever needing to compare every pair directly, this approach already runs in essentially linear time relative to the number of drifts, a clear improvement over the quadratic brute force even though both are fast enough at this problem's small scale.

> **Why There Is Only One Real Rule Here**
> 
> Once every drift is correctly grouped by shared rows and columns, counting the final number of separate groups and subtracting 1 is already the simplest possible way to compute the answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair, then traverse) | O(n squared) | O(n squared) | Correct and fast enough at this problem's small scale. |
| Optimized (union find grouped by coordinate) | O(n) with nearly constant time per union | O(n) | The expected answer, cleanly demonstrating grouping by shared attribute. |

---

## Key Takeaways

The core idea is that sharing a row or column defines connectivity between drifts, and since connecting any 2 separate groups always only needs exactly 1 new drift, the final answer is simply the total number of connected groups minus 1.

### Common Mistakes

- Forgetting to check both shared x coordinates and shared y coordinates when grouping drifts together.
- Assuming more than 1 new drift might be needed to connect 2 separate groups, when exactly 1 always suffices.
- Comparing every pair of drifts directly instead of grouping by coordinate value through a hash map, which becomes unnecessarily slow at larger scales.
- Off by one errors when converting the total group count into the final answer, forgetting to subtract exactly 1.

### Edge Cases

| Case | Detail |
|---|---|
| Only 1 single snow drift exists | It forms its own single group, and no new drifts are needed at all, giving an answer of 0. |
| Every drift already shares a row or column with at least 1 other | All drifts merge into 1 single group, requiring 0 new drifts. |
| Every drift has a completely unique row and column | Each remains entirely isolated, requiring exactly 1 fewer new drift than the total drift count. |
| A mix of several small groups of various sizes | The answer only depends on the total number of separate groups, never on their individual sizes. |

### Interview Tips

This problem rewards recognizing that grouping by a shared attribute, here rows and columns, is a natural fit for union find, and clearly explaining why the final answer reduces to simply 1 less than the total group count, since exactly 1 new connection always suffices between any 2 separate groups. Demonstrating the more efficient coordinate based grouping technique over a naive pairwise comparison also shows strong technique awareness.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if drifts could also connect diagonally, think about how the grouping rule itself would need to change, though the overall union find approach would remain the same.  
>   
> If they say can you solve this without union find, think about the equally valid graph traversal approach that discovers groups directly.  
>   
> If they say what if placing a new drift had a cost that depended on its location, think about how this would turn the problem into a full minimum spanning tree style problem instead of a simple group counting problem.

### Interview Follow up Questions

- How would this change if drifts could also connect diagonally, not just through shared rows or columns?
- Can you solve this using a direct graph traversal instead of union find, and how would the implementation differ?
- What if placing each new connecting drift had a different cost depending on its location, how would the problem change?
- How would you also report which specific drifts should be chosen to place the new connecting drifts?

### Pattern Connections

- Union find connected components problems, where grouping elements by a shared attribute reveals the true underlying structure.
- Minimum connections to fully connect a graph, a common theme related to spanning trees and component counting.
- Coordinate based grouping problems generally, where sharing a row, column, or other simple attribute defines connectivity.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time with nearly constant time per union operation, using O(n) space for the union find structure and coordinate grouping.

---

## Final Summary

- Pattern: DSU or union find, grouping drifts that share a row or column to count separate connected components.
- Core Idea: connecting any 2 separate groups always needs exactly 1 new drift, so the answer is the total group count minus 1.
- Time: O(n) for the optimized method, compared to O(n squared) for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: exactly 1 new drift is always enough to merge any 2 separate groups, never more.
- Interview Difficulty: easy, a clean introduction to union find grouping by a shared coordinate attribute.
- One line memory trick: group by shared row or column, count the groups, subtract 1.

---

# Practice in the code editor

## Problem

Bajtek is learning to skate on ice. He is a beginner, so his only way of moving is to push off from a snow drift to the north, east, south or west and slide until he lands in another snow drift. He cannot stop in the middle of the ice.

He has noticed that in this way it is impossible to get from some snow drifts to some others by any sequence of moves. Directly, he can move from one drift to another only if both have the same x coordinate or the same y coordinate. He now wants to heap up some additional snow drifts so that he can get from any snow drift to any other one, possibly through intermediate drifts.

Find the minimum number of snow drifts that need to be created. New drifts can only be placed at points with integer coordinates.

Input format: The first line contains an integer n, the number of snow drifts. Each of the next n lines contains two integers x_i and y_i, the coordinates of the i-th snow drift. All snow drifts are at distinct points.

Output format: Print a single integer, the minimum number of new snow drifts needed so that every drift can be reached from every other.

## Examples

**Example 1**

```
Input:  n = 2, drifts = [(2, 1), (1, 2)]
Output: 1
```

The drifts share neither an x nor a y coordinate, so Bajtek cannot slide between them. Adding one drift at (1, 1) (or (2, 2)) connects them: from (2, 1) he slides west to (1, 1) and then north to (1, 2). The answer is 1.
**Example 2**

```
Input:  n = 2, drifts = [(2, 1), (4, 1)]
Output: 0
```

Both drifts lie on the line y = 1, so Bajtek can slide directly between them and no new drift is needed. The answer is 0.

## Constraints

- `1 <= n <= 100`
- `1 <= x_i, y_i <= 1000`
- `All snow drifts are at distinct points`

## Hints

<details><summary>Hint 1</summary>

2 drifts are connected if they share the same x or the same y coordinate.

</details>

<details><summary>Hint 2</summary>

Group drifts by shared x coordinate, then separately by shared y coordinate, unioning each group.

</details>

<details><summary>Hint 3</summary>

The answer is the total number of separate groups minus 1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<pair<int,int>> pts(n);
    for (auto &p : pts) cin >> p.first >> p.second;

    // Write your solution here.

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
        int[][] pts = new int[n][2];
        for (int i = 0; i < n; i++) { pts[i][0] = sc.nextInt(); pts[i][1] = sc.nextInt(); }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    pts = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(lines[idx++]);
const pts = [];
for (let i = 0; i < n; i++) pts.push(lines[idx++].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2
2 1
1 2
```

Expected output:

```
1
```
**Test 2**

Input:

```
2
2 1
4 1
```

Expected output:

```
0
```

