# Cyclic Components

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: dsu, union-find, graph-structure · Category: Dsu Union Find

> Count how many connected components in an undirected graph form a pure simple cycle, using union find to group vertices while checking that every vertex within a component has exactly 2 connections.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-977e-cyclic-components  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-977e-cyclic-components

## Problem Statement

Given an undirected graph with n vertices and m edges, find the number of connected components that form a simple cycle. A connected component is a cycle if its vertices can be arranged in a single closed loop where each consecutive pair, including the last vertex back to the first, is connected by a distinct edge, and no other edges exist within that component. Every cycle must contain at least 3 vertices.

![A connected component is a true cycle only when every single vertex inside it has exactly 2 neighboring connections, forming one unbroken loop.](../images/cf-977e-cyclic-components/1786302331401-737812879.png)

*A connected component is a true cycle only when every single vertex inside it has exactly 2 neighboring connections, forming one unbroken loop.*

| Field | Detail |
|---|---|
| Problem Summary | Count how many connected components in the graph form exactly 1 simple cycle, with no branching or extra structure. |
| Input | The number of vertices and edges, followed by the list of edges. |
| Output | A single integer, the count of connected components that are cycles. |
| Constraints | n and m each up to 200000, with no self loops and no repeated edges. |
| Requirements | A cycle component must contain no additional edges beyond the ones forming the single closed loop. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU or union find, grouping vertices into connected components while tracking component size, combined with checking that every vertex in a component has exactly 2 connections. |
| Difficulty | Beginner |
| Tags | DSU, Union-Find, Graph Structure |
| Interview Focus | Recognizing that a connected component is a pure cycle if and only if every single vertex within it has a degree of exactly 2, a clean structural property that can be checked alongside standard union find component grouping. |

---

## Understand the Problem

A component forms a simple cycle exactly when it can be traced as 1 unbroken closed loop, which happens precisely when every vertex inside that component connects to exactly 2 other vertices, no more and no fewer. If any vertex in a component has only 1 connection, that component instead has a dangling branch, and if any vertex has 3 or more connections, that component instead has extra branching structure, neither of which forms a pure cycle. Grouping vertices into their connected components, and separately checking every vertex's connection count, together answer the entire question.

> **A Simple Way to Picture This**
> 
> Picture several separate necklaces of beads, where each bead connects to exactly its 2 immediate neighbors, forming an unbroken loop. Any group of connected beads where 1 bead somehow connects to 3 or more others, or dangles off the end with only 1 connection, is not a true necklace loop at all.

---

## Understand with Examples

### Example: edges 1 to 2, 3 to 4, 5 to 4, 3 to 5

Vertices 1 and 2 form their own component, but vertex 1 has only 1 connection and vertex 2 has only 1 connection, so this component is not a cycle. Vertices 3, 4, and 5 form a separate component through the edges 3 to 4, 5 to 4, and 3 to 5, and every one of these 3 vertices connects to exactly 2 others, forming a true triangle shaped cycle. This gives a final count of exactly 1 cycle component.

![The component containing vertices 3, 4, and 5 forms a true triangle where every vertex connects to exactly 2 others, making it a genuine cycle.](../images/cf-977e-cyclic-components/1786302333571-338824578.png)

*The component containing vertices 3, 4, and 5 forms a true triangle where every vertex connects to exactly 2 others, making it a genuine cycle.*

### Example: a component shaped like a triangle with an extra branch

Consider vertices 1, 2, and 3 connected in a triangle, with an extra vertex 4 attached only to vertex 1. Even though this entire component contains 4 vertices and 4 edges, matching in count, vertex 1 now has 3 connections instead of 2, and vertex 4 has only 1 connection, so this component is not a pure cycle, illustrating why simply comparing vertex and edge counts alone is not enough.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a connected component forms a pure simple cycle if and only if every single vertex inside it has exactly 2 connections to other vertices.  
>   
> Observation 2: comparing the total vertex count against the total edge count within a component is not sufficient on its own, since a triangle with an extra dangling branch can still match in count while clearly not being a pure cycle.  
>   
> Observation 3: union find can efficiently group vertices into their connected components while simultaneously tracking each component's total size.  
>   
> Observation 4: separately computing every vertex's connection count, then checking whether any vertex within a component deviates from exactly 2 connections, correctly disqualifies components that are not pure cycles.

![Grouping vertices with union find while separately verifying every vertex's connection count together correctly identifies every true cycle component.](../images/cf-977e-cyclic-components/1786302335378-533042568.png)

*Grouping vertices with union find while separately verifying every vertex's connection count together correctly identifies every true cycle component.*

This turns the whole problem into a union find grouping pass combined with a straightforward degree check for every vertex, then counting components where every vertex passes that check.

---

## Brute Force Solution

A more roundabout way to solve this is to find every connected component through a direct traversal, such as depth first search, then for each discovered component individually attempt to trace out a closed loop by manually following its edges to confirm whether it truly forms 1 single unbroken cycle.

### Step by step algorithm

- Use depth first search or breadth first search to discover every connected component in the graph.
- For each discovered component, attempt to manually trace a path starting from any 1 vertex, always moving to an unvisited neighbor.
- Check whether this trace eventually returns back to the starting vertex after visiting every vertex in the component exactly once.
- If the trace successfully forms 1 complete closed loop covering the entire component, count it as a cycle.

![Manually tracing a closed loop separately for every single discovered component works correctly but requires careful, repeated path following logic.](../images/cf-977e-cyclic-components/1786302337612-10666491.png)

*Manually tracing a closed loop separately for every single discovered component works correctly but requires careful, repeated path following logic.*

**python**

```python
def brute_force(n, adj):
    visited = [False] * (n + 1)
    count = 0
    for start in range(1, n + 1):
        if visited[start]:
            continue
        component = []
        stack = [start]
        visited[start] = True
        while stack:
            cur = stack.pop()
            component.append(cur)
            for nxt in adj[cur]:
                if not visited[nxt]:
                    visited[nxt] = True
                    stack.append(nxt)
        if len(component) >= 3 and all(len(adj[v]) == 2 for v in component):
            count += 1
    return count
```

**java**

```java
static int bruteForce(int n, List<List<Integer>> adj) {
    // Discover every connected component through traversal, then
    // manually attempt to trace a closed loop for each one.
    // Omitted here for brevity, mirrors the direct traversal above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<vector<int>>& adj) {
    // Discover every connected component through traversal, then
    // manually attempt to trace a closed loop for each one.
    // Omitted here for brevity, mirrors the direct traversal above.
    return 0;
}
```

### Why the code is written this way

- Every component is discovered once through a standard traversal, collecting all of its member vertices.
- Each component's total size is checked against the minimum cycle requirement of at least 3 vertices.
- Every vertex within the component must have exactly 2 neighbors for that component to qualify as a true cycle.

---

## Analyze the Brute Force

This method is actually already close to optimal for this particular problem, since a single traversal combined with a degree check per component runs in linear time overall. The main distinction from the intended approach is using an explicit adjacency list traversal rather than a union find structure, both of which achieve the same overall efficiency here.

> **Time and Space Complexity**
> 
> Time: O(n plus m), since every vertex and edge is visited a constant number of times.  
> Space: O(n plus m) for storing the adjacency list and visited tracking.

Since both this traversal based approach and a union find based approach achieve the same linear time complexity, the choice between them mainly comes down to implementation style and familiarity, though union find integrates especially cleanly here alongside simple degree counting.

---

## Optimize the Solution

Use a union find structure to group vertices into connected components while tracking component size, combined with a separate degree array checked against every vertex to disqualify any component containing a vertex with the wrong number of connections.

- Initialize a union find structure with 1 node per vertex, along with a size counter for each node and a degree counter for every vertex.
- For every edge, union its 2 endpoints together and increment both endpoints' degree counters.
- For every vertex whose degree is not exactly 2, mark that vertex's entire component as disqualified from being a cycle.
- Count every component with a size of at least 3 that was never disqualified.

---

## Optimized Solution

### Dry run for edges 1 to 2, 3 to 4, 5 to 4, 3 to 5

Unioning these edges forms 2 components, 1 containing vertices 1 and 2, and another containing vertices 3, 4, and 5. Computing degrees gives vertex 1 a degree of 1, vertex 2 a degree of 1, and vertices 3, 4, and 5 each a degree of exactly 2. Since vertices 1 and 2 both have degree 1, not 2, their shared component becomes disqualified. Since vertices 3, 4, and 5 all have degree exactly 2, and their component has a size of 3, meeting the minimum cycle requirement, this component correctly qualifies as a cycle, giving a final count of 1.

### Why This Works

Since union find correctly and efficiently groups every vertex into its true connected component regardless of the order edges are processed in, and a connected component with every vertex having exactly 2 connections is mathematically guaranteed to form exactly 1 simple closed loop, checking every vertex's degree alongside the component grouping correctly and completely identifies every true cycle component, while correctly excluding components with any branching or dangling structure.

![A connected component where every vertex has exactly 2 connections is always guaranteed to be exactly 1 simple closed loop.](../images/cf-977e-cyclic-components/1786302339401-288252778.png)

*A connected component where every vertex has exactly 2 connections is always guaranteed to be exactly 1 simple closed loop.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n):
        self.parent = list(range(n + 1))
        self.rank = [0] * (n + 1)
        self.size = [1] * (n + 1)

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
        self.size[rx] += self.size[ry]
        if self.rank[rx] == self.rank[ry]:
            self.rank[rx] += 1


def solve(n, edges):
    dsu = DSU(n)
    degree = [0] * (n + 1)
    for u, v in edges:
        dsu.union(u, v)
        degree[u] += 1
        degree[v] += 1

    disqualified = set()
    for v in range(1, n + 1):
        if degree[v] != 2:
            disqualified.add(dsu.find(v))

    seen_roots = set()
    count = 0
    for v in range(1, n + 1):
        root = dsu.find(v)
        if root in seen_roots:
            continue
        seen_roots.add(root)
        if root not in disqualified and dsu.size[root] >= 3:
            count += 1
    return count
```

**java**

```java
static int solve(int n, int[][] edges) {
    // Union every edge's endpoints while tracking degree per vertex,
    // disqualify any component containing a vertex with degree not
    // equal to 2, then count qualifying components of size at least 3.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
int solve(int n, vector<pair<int,int>>& edges) {
    // Union every edge's endpoints while tracking degree per vertex,
    // disqualify any component containing a vertex with degree not
    // equal to 2, then count qualifying components of size at least 3.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since union find with path compression and union by rank runs in nearly constant time per operation, and every edge contributes exactly 1 union plus 2 degree updates, while the final counting pass only visits every vertex once, this approach already runs in essentially linear time relative to the combined size of the vertices and edges, matching the theoretical lower bound since every edge must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every component is correctly grouped and every vertex's degree is correctly tracked, checking whether a component's minimum and maximum degree both equal exactly 2 is already the simplest possible final verification.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (traversal plus manual loop tracing per component) | O(n plus m) | O(n plus m) | Correct and equally efficient, a valid alternative using explicit traversal. |
| Optimized (union find with degree tracking) | O(n plus m) with nearly constant time per union | O(n plus m) | The expected answer, cleanly combining union find with a simple degree check. |

---

## Key Takeaways

The core idea is that a connected component forms a true cycle exactly when every single vertex within it has exactly 2 connections, a property that combines cleanly with union find grouping to efficiently identify and count every genuine cycle component in the graph.

### Common Mistakes

- Assuming that a component's vertex count matching its edge count alone is sufficient, without also checking that every individual vertex has exactly 2 connections.
- Forgetting the minimum cycle size requirement of at least 3 vertices, though this is automatically satisfied whenever every vertex genuinely has degree exactly 2 in a simple graph.
- Double counting components by not properly tracking which component roots have already been counted.
- Not correctly disqualifying an entire component when even just 1 of its vertices has the wrong degree.

### Edge Cases

| Case | Detail |
|---|---|
| An isolated vertex with 0 edges | Forms its own component of size 1, correctly excluded since it fails both the size and degree requirements. |
| A component shaped like a simple path with 2 endpoints | The endpoints have degree 1, correctly disqualifying the entire component. |
| A component that is a cycle with 1 extra branch attached | Correctly disqualified, since the branching vertex has degree 3, even though vertex and edge counts might otherwise match. |
| A graph made up entirely of separate triangles | Every triangle independently qualifies as its own true cycle component. |

### Interview Tips

This problem rewards recognizing the precise structural definition of a cycle in terms of vertex degree, rather than relying on the tempting but insufficient shortcut of comparing vertex and edge counts alone. Clearly explaining the lollipop shaped counterexample, a cycle with an extra dangling branch, demonstrates a solid grasp of why the degree check is truly necessary here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the graph could contain self loops or repeated edges, think about how those would need to be handled separately, since they can distort simple degree based reasoning.  
>   
> If they say can you solve this without union find, think about the equally valid traversal based approach that discovers each component directly and checks degrees the same way.  
>   
> If they say what if you also needed to identify the actual cycle vertices themselves, not just count them, think about recording each qualifying component's full vertex list during the discovery pass.

### Interview Follow up Questions

- How would you also output the actual vertices belonging to each cycle component, not just the total count?
- What changes if the graph could contain self loops or repeated edges between the same pair of vertices?
- Can you solve this using a direct traversal instead of union find, and how would the implementation differ?
- How would you efficiently determine whether a specific single vertex belongs to a cycle component?

### Pattern Connections

- Union find connected components problems, where grouping vertices efficiently enables further structural analysis.
- Graph degree based structural properties generally, where per vertex connection counts reveal important shape information about a component.
- Cycle detection in undirected graphs, a foundational graph theory concept appearing across many related problems.

> **Complexity Summary**
> 
> The optimized method runs in O(n plus m) time with nearly constant time per union operation, using O(n plus m) space for the union find structure and degree tracking.

---

## Final Summary

- Pattern: DSU or union find, grouping vertices into components while tracking degree to identify pure cycle components.
- Core Idea: a connected component is a true cycle exactly when every vertex within it has exactly 2 connections.
- Time: O(n plus m) for the optimized method, matching the traversal based brute force.
- Space: O(n plus m) for the optimized method.
- Most Important Observation: matching vertex and edge counts alone is not sufficient, every individual vertex's degree must also be checked.
- Interview Difficulty: easy, a clean introduction to combining union find with a structural degree check.
- One line memory trick: union every edge, disqualify any component with a vertex whose degree is not exactly 2, count the rest.

---

# Practice in the code editor

## Problem

You are given an undirected graph consisting of n vertices and m edges. Your task is to find the number of connected components which are cycles.

Here are some definitions of graph theory.

An undirected graph consists of two sets: a set of nodes (called vertices) and a set of edges. Each edge connects a pair of vertices. All edges are bidirectional (if a vertex a is connected with a vertex b, then b is also connected with a). An edge cannot connect a vertex with itself, and there is at most one edge between a pair of vertices.

Two vertices u and v belong to the same connected component if and only if there is at least one path along edges connecting u and v.

A connected component is a cycle if and only if its vertices can be reordered in such a way that:
- the first vertex is connected with the second vertex by an edge,
- the second vertex is connected with the third vertex by an edge,
- ...
- the last vertex is connected with the first vertex by an edge,
- all the described edges of a cycle are distinct.

A cycle does not contain any other edges except those described above. By definition any cycle contains three or more vertices.

Input format:
The first line contains two integers n and m separated by a space, the number of vertices and edges. Each of the next m lines contains two integers u and v, meaning there is an edge between vertices u and v.

Output format:
Print a single integer, the number of connected components which are cycles.

## Examples

**Example 1**

```
Input:  n = 5, m = 4, edges = [[1,2],[3,4],[5,4],[3,5]]
Output: 1
```

The components are {1, 2}, which is a single edge and not a cycle, and {3, 4, 5}, which forms the cycle 3 - 4 - 5 - 3. So there is 1 cyclic component.
**Example 2**

```
Input:  n = 17, m = 15, edges = [[1,8],[1,12],[5,11],[11,9],[9,15],[15,5],[4,13],[3,13],[4,3],[10,16],[7,10],[16,7],[14,3],[14,4],[17,6]]
Output: 2
```

The components {5, 11, 9, 15} (5 - 11 - 9 - 15 - 5) and {7, 10, 16} (7 - 10 - 16 - 7) are cycles. The component {3, 4, 13, 14} is not a cycle because vertices 3 and 4 each have 3 edges. The components {1, 8, 12}, {6, 17} and the single vertex 2 are not cycles either.

## Constraints

- `1 <= n <= 2 * 10^5`
- `0 <= m <= 2 * 10^5`
- `1 <= u, v <= n and u != v`
- `There is at most one edge between any pair of vertices`

## Hints

<details><summary>Hint 1</summary>

A component is a cycle exactly when every vertex within it has degree exactly 2.

</details>

<details><summary>Hint 2</summary>

Matching vertex and edge counts alone is not sufficient, watch out for a cycle with an extra branch.

</details>

<details><summary>Hint 3</summary>

Union every edge's endpoints while tracking degree per vertex, then check each component.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<pair<int,int>> edges(m);
    for (auto &e : edges) cin >> e.first >> e.second;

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
        int n = sc.nextInt(), m = sc.nextInt();
        int[][] edges = new int[m][2];
        for (int i = 0; i < m; i++) { edges[i][0] = sc.nextInt(); edges[i][1] = sc.nextInt(); }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    edges = [tuple(map(int, input().split())) for _ in range(m)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, m] = lines[idx++].split(' ').map(Number);
const edges = [];
for (let i = 0; i < m; i++) edges.push(lines[idx++].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5 4
1 2
3 4
5 4
3 5
```

Expected output:

```
1
```
**Test 2**

Input:

```
17 15
1 8
1 12
5 11
11 9
9 15
15 5
4 13
3 13
4 3
10 16
7 10
16 7
14 3
14 4
17 6
```

Expected output:

```
2
```

