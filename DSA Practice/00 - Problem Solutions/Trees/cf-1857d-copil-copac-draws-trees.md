# Copil Copac Draws Trees

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: trees, bfs-dfs, simulation · Category: Trees

> Count how many full scans of a fixed edge list are needed to draw an entire tree from vertex 1, using a single guided tree walk comparing edge positions.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1857d-copil-copac-draws-trees  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1857d-copil-copac-draws-trees

## Problem Statement

A tree of n vertices is given as a fixed list of n minus 1 edges, in a specific order. Starting with vertex 1 already drawn, a reading scans through the entire edge list from beginning to end, drawing any vertex that is connected by an edge to an already drawn vertex the moment that edge is reached, and this vertex remains drawn for the rest of the process. This scanning is repeated as many times as needed, always continuing where the previous scan left the drawn set, until every vertex has been drawn. Find how many complete scans of the edge list are needed.

![Repeatedly scanning the full edge list from the start, drawing any newly reachable vertex along the way, continues until every vertex in the tree has been drawn.](../images/cf-1857d-copil-copac-draws-trees/1786434048363-930316260.png)

*Repeatedly scanning the full edge list from the start, drawing any newly reachable vertex along the way, continues until every vertex in the tree has been drawn.*

| Field | Detail |
|---|---|
| Problem Summary | Count how many full scans of a fixed edge list are needed to draw every vertex of a tree, starting from vertex 1. |
| Input | The number of vertices, followed by the tree's edges in a fixed given order. |
| Output | The number of full scans needed to draw the entire tree. |
| Constraints | The tree can be large enough that literally simulating every scan directly is far too slow. |
| Requirements | Within a single scan, a vertex drawn partway through can unlock a later edge in that same scan, but never an edge that already passed earlier. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Tree traversal with a positional comparison, recognizing that each vertex's scan number depends only on comparing its own connecting edge's position against its parent's, propagated through a single walk of the tree. |
| Difficulty | Intermediate |
| Tags | Trees, BFS/DFS, Simulation |
| Interview Focus | Recognizing that a repeated full pass process can often be reduced to a single tree walk by tracking, for each node, exactly which pass and position it becomes available at. |

---

## Understand the Problem

Since a scan processes the edge list strictly from beginning to end, drawing a vertex at some position in the list only ever affects edges appearing later in that very same scan, never edges that were already passed. This means a child vertex, connected to its already drawn parent through an edge at some fixed position, gets drawn during the very same scan as its parent exactly when its own edge's position comes after the position at which its parent itself became drawn, and otherwise it must wait for the next scan entirely.

> **A Simple Way to Picture This**
> 
> Picture reading down a numbered list of dominoes once from top to bottom, a domino you just knocked over can still topple a later domino in this same reading, but never 1 that you already walked past.

---

## Understand with Examples

### Example: 6 vertices

With edges listed in the order connecting 4 and 5, then 1 and 3, then 1 and 2, then 3 and 4, then 1 and 6, vertex 1 starts already drawn. During the first scan, the edge between 1 and 3 draws vertex 3, the edge between 1 and 2 draws vertex 2, and the edge between 1 and 6 draws vertex 6, but the edge between 4 and 5, appearing earlier in the list than vertex 3's own drawing, cannot yet draw vertex 4 or 5 during this same scan. A second scan is then needed, during which the edge between 3 and 4 finally draws vertex 4, and the edge between 4 and 5 draws vertex 5, finishing the tree in exactly 2 scans.

![A vertex's connecting edge position, compared against the position at which its own parent became drawn, decides whether it draws in the same scan or needs to wait for the next one.](../images/cf-1857d-copil-copac-draws-trees/1786434050654-503453934.png)

*A vertex's connecting edge position, compared against the position at which its own parent became drawn, decides whether it draws in the same scan or needs to wait for the next one.*

### Example: why order within the list matters

The edge connecting 4 and 5 sits earlier in the list than the edge that eventually draws vertex 3, which is itself needed before vertex 4 can be drawn through the edge connecting 3 and 4, so even though vertex 4 and vertex 5's connecting edge appears early in the list, it genuinely cannot activate until a later scan, since its necessary prerequisite has not yet been drawn by the time that early position is reached.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: within a single scan, drawing a vertex only ever affects edges appearing later in the list during that same scan, never earlier ones.  
>   
> Observation 2: this means a child vertex, connected to a parent through an edge at some fixed position, draws in the same scan as its parent exactly when its own edge's position comes strictly after the position at which the parent itself was drawn.  
>   
> Observation 3: otherwise, the child must wait until the very next scan, since its edge's position was already passed by the time the parent became available.  
>   
> Observation 4: since vertex 1 starts already drawn before any scan begins, every 1 of its direct children always draws during the very first scan, regardless of their edge's position.  
>   
> Observation 5: walking the tree once from vertex 1, propagating each vertex's own scan number and edge position forward to its children, directly computes when every vertex gets drawn, and the largest scan number found anywhere is the final answer.

![Walking the tree once, propagating each vertex's scan number and edge position to its children, computes the answer without ever simulating a single actual scan.](../images/cf-1857d-copil-copac-draws-trees/1786434052390-232843523.png)

*Walking the tree once, propagating each vertex's scan number and edge position to its children, computes the answer without ever simulating a single actual scan.*

This turns the problem into 1 tree walk, comparing edge positions along the way instead of repeatedly rescanning the entire list.

---

## Brute Force Solution

A brute force approach might literally simulate the process exactly as described, repeatedly scanning the full edge list from start to end, drawing newly reachable vertices each time, and counting how many full scans this actually takes.

### Step by step algorithm

- Mark vertex 1 as drawn, and every other vertex as not yet drawn.
- Start a count of scans at 0.
- Repeatedly scan through the entire edge list from beginning to end, drawing any vertex connected by an edge to an already drawn vertex the moment that edge is reached.
- Increase the scan count by 1 after each full pass through the list.
- Stop once every vertex has been drawn, and report the total scan count.

![Literally rescanning the entire edge list over and over repeats work that a single guided tree walk would avoid entirely.](../images/cf-1857d-copil-copac-draws-trees/1786434054129-353640934.png)

*Literally rescanning the entire edge list over and over repeats work that a single guided tree walk would avoid entirely.*

**python**

```python
def brute_force(n, edges):
    drawn = [False] * (n + 1)
    drawn[1] = True
    scans = 0

    while not all(drawn[1:]):
        scans += 1
        for u, v in edges:
            if drawn[u] and not drawn[v]:
                drawn[v] = True
            elif drawn[v] and not drawn[u]:
                drawn[u] = True

    return scans
```

**java**

```java
static int bruteForce(int n, int[][] edges) {
    // Literally rescan the entire edge list repeatedly,
    // far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<pair<int,int>>& edges) {
    // Literally rescan the entire edge list repeatedly,
    // far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every scan is simulated directly, guaranteeing correctness by exactly following the process described.
- Rechecking the drawn status of both endpoints of every edge matches the problem's own rule exactly.
- This approach works correctly, but repeating a full scan of the list over and over becomes far too slow once both the tree and the number of scans needed grow large.

---

## Analyze the Brute Force

Repeating a full scan of the edge list means the total work grows with the length of the list multiplied by the number of scans needed, which becomes impractical once both grow large, especially since every vertex's own scan number can already be computed directly through a single guided walk of the tree, without ever needing to rescan the list at all.

> **Time and Space Complexity**
> 
> Time: O(number of edges times number of scans needed), from repeating full passes.  
> Space: O(number of vertices), for tracking drawn status.

This motivates walking the tree once, propagating each vertex's scan number and edge position to its children directly.

---

## Optimize the Solution

Walk the tree once starting from vertex 1, which is treated as available before any scan begins. For each child vertex, compare its connecting edge's position against the position at which its parent became drawn. If the child's edge position comes after, the child draws in the same scan as its parent, otherwise it draws in the next scan. Track the largest scan number reached across every vertex.

![Comparing each child's edge position against its parent's, during a single tree walk, replaces repeatedly rescanning the entire edge list.](../images/cf-1857d-copil-copac-draws-trees/1786434055884-651508249.png)

*Comparing each child's edge position against its parent's, during a single tree walk, replaces repeatedly rescanning the entire edge list.*

- Build the tree's adjacency information, remembering each edge's position in the given list.
- Start vertex 1 with a scan number treated as the first scan, and an edge position treated as coming before the entire list begins.
- Walk through the tree, and for each child vertex, compare its own edge's position against its parent's recorded edge position.
- If the child's edge position comes after the parent's, assign the child the same scan number as its parent, otherwise assign it 1 more than the parent's scan number.
- Track the largest scan number assigned to any vertex, and report it as the final answer.

---

## Optimized Solution

### Dry run for the earlier 6 vertex example

Vertex 1 starts at scan 1 with a position treated as before the list. Its children, vertices 3, 2, and 6, all connect through edges positioned after this starting point, so all 3 also get scan 1. Vertex 3's own edge sits at position 2 in the list. Vertex 4, connected to vertex 3 through the edge at position 4, comes after position 2, so vertex 4 also gets scan 1. However, vertex 5, connected to vertex 4 through the edge at position 1, does not come after vertex 4's own edge position of 4, so vertex 5 must wait for scan 2, giving a final answer of 2, matching the earlier walkthrough exactly.

### Why This Works

Since a scan only ever moves forward through the edge list, a vertex can only be drawn in the same scan as its parent if its own connecting edge sits later in the list than the position at which the parent itself became drawn, and otherwise the scan has already moved past that position by the time the parent becomes available, forcing the child to wait for the entire next scan, so propagating this same comparison through a single walk of the tree correctly computes exactly when every vertex becomes drawn, matching the true simulation exactly.

### Code walkthrough

**python**

```python
from collections import deque

def solve(n, edges):
    adj = {i: [] for i in range(1, n + 1)}
    for idx, (u, v) in enumerate(edges, start=1):
        adj[u].append((v, idx))
        adj[v].append((u, idx))

    scan_of = {1: 1}
    pos_of = {1: 0}
    visited = {1}
    queue = deque([1])

    while queue:
        u = queue.popleft()
        for v, pos in adj[u]:
            if v in visited:
                continue
            if pos > pos_of[u]:
                scan_of[v] = scan_of[u]
            else:
                scan_of[v] = scan_of[u] + 1
            pos_of[v] = pos
            visited.add(v)
            queue.append(v)

    return max(scan_of.values())
```

**java**

```java
static int solve(int n, int[][] edges) {
    List<List<int[]>> adj = new ArrayList<>();
    for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
    for (int idx = 0; idx < edges.length; idx++) {
        int u = edges[idx][0], v = edges[idx][1];
        adj.get(u).add(new int[]{v, idx + 1});
        adj.get(v).add(new int[]{u, idx + 1});
    }

    int[] scanOf = new int[n + 1];
    int[] posOf = new int[n + 1];
    boolean[] visited = new boolean[n + 1];
    scanOf[1] = 1;
    posOf[1] = 0;
    visited[1] = true;

    Deque<Integer> queue = new ArrayDeque<>();
    queue.add(1);
    int best = 1;
    while (!queue.isEmpty()) {
        int u = queue.poll();
        for (int[] edge : adj.get(u)) {
            int v = edge[0], pos = edge[1];
            if (visited[v]) continue;
            scanOf[v] = pos > posOf[u] ? scanOf[u] : scanOf[u] + 1;
            posOf[v] = pos;
            visited[v] = true;
            best = Math.max(best, scanOf[v]);
            queue.add(v);
        }
    }
    return best;
}
```

**cpp**

```cpp
int solve(int n, vector<pair<int,int>>& edges) {
    vector<vector<pair<int,int>>> adj(n + 1);
    for (int idx = 0; idx < (int)edges.size(); idx++) {
        auto [u, v] = edges[idx];
        adj[u].push_back({v, idx + 1});
        adj[v].push_back({u, idx + 1});
    }

    vector<int> scanOf(n + 1), posOf(n + 1);
    vector<bool> visited(n + 1, false);
    scanOf[1] = 1;
    posOf[1] = 0;
    visited[1] = true;

    queue<int> q;
    q.push(1);
    int best = 1;
    while (!q.empty()) {
        int u = q.front(); q.pop();
        for (auto& [v, pos] : adj[u]) {
            if (visited[v]) continue;
            scanOf[v] = pos > posOf[u] ? scanOf[u] : scanOf[u] + 1;
            posOf[v] = pos;
            visited[v] = true;
            best = max(best, scanOf[v]);
            q.push(v);
        }
    }
    return best;
}
```

---

## Further Optimization (If Possible)

Since every vertex is visited exactly once during the single tree walk, and each visit only performs a simple comparison, this approach already runs in time proportional to the number of vertices, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every vertex must be visited at least once to determine its own scan number, so no approach can do better than 1 full pass over the tree.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (repeatedly rescan the list) | O(number of edges times number of scans needed) | O(number of vertices) | Correct but far too slow once both the tree and scan count grow large. |
| Single guided tree walk | O(number of vertices) | O(number of vertices), for the adjacency and tracking arrays | The expected and correct approach, computing every vertex's scan number directly. |

---

## Key Takeaways

The core idea is that a repeated full pass process over a fixed list can often be reduced to a single tree walk, by tracking, for each node, exactly which pass and list position it becomes available at, and comparing that against its parent's own values.

### Common Mistakes

- Forgetting that vertex 1 starts available before any scan begins, and mishandling its children's scan assignment as a result.
- Using a strict versus non strict comparison incorrectly when checking whether a child's edge position comes after its parent's.
- Actually simulating repeated scans instead of recognizing the single tree walk shortcut.
- Forgetting to record each edge's original position in the list before building the tree's adjacency structure.

### Edge Cases

| Case | Detail |
|---|---|
| A tree with only 2 vertices | Correctly results in exactly 1 scan, since the single edge always draws the second vertex immediately. |
| Edges listed in perfect parent before child order throughout | Correctly results in exactly 1 scan, since every vertex becomes available during the very first pass. |
| Edges listed in the worst possible reversed order | Correctly results in as many scans as the tree's depth, since each level must wait for its own separate pass. |
| A star shaped tree with vertex 1 at the center | Correctly results in exactly 1 scan, since every child connects directly to the already available root. |

### Interview Tips

This problem rewards recognizing that a repeated scanning process can be collapsed into a single traversal by tracking positional information alongside each node's own dependency. Clearly explaining why comparing a child's edge position against its parent's own drawing position exactly captures whether they share a scan demonstrates a strong grasp of translating a simulated process into a direct computation.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if multiple starting vertices were already drawn instead of just 1, think about how the tree walk would simply need to begin from each of them simultaneously, all starting at scan 1.  
>   
> If they say what if the edge list could change between queries, think about which parts of this computation would need to be redone versus which could be reused.  
>   
> If they say can you also report the specific scan in which each individual vertex gets drawn, think about how the same tree walk already computes exactly that for every vertex along the way.

### Interview Follow up Questions

- How would this approach change if several vertices, not just vertex 1, started out already drawn?
- How would you also report the exact scan number at which every individual vertex gets drawn, not just the maximum?
- What would change if the edge list could be modified between repeated queries on the same tree?
- How would you adapt this approach if the structure were a general graph rather than a tree?

### Pattern Connections

- Collapsing a repeated simulation into a single traversal, a powerful technique whenever a process repeats over the same fixed structure multiple times.
- Positional dependency tracking, a recurring idea whenever the order of operations within a fixed list determines how information propagates.
- Tree traversal with propagated state, a foundational pattern across many problems computing a value for every node based on its parent's own value.

> **Complexity Summary**
> 
> The single guided tree walk approach runs in O(number of vertices) time, using O(number of vertices) space for the adjacency and tracking arrays.

---

## Final Summary

- Pattern: collapsing a repeated full pass simulation into a single guided tree walk.
- Core Idea: a child draws in the same scan as its parent exactly when its own edge position comes after the parent's own drawing position.
- Time: O(number of vertices), from 1 tree walk.
- Space: O(number of vertices), for the adjacency and tracking structures.
- Most Important Observation: within a single scan, drawing a vertex can only unlock later edges in that same scan, never earlier ones.
- Interview Difficulty: intermediate, a clean introduction to reducing repeated simulation into direct traversal computation.
- One line memory trick: a child shares its parent's scan only if its own edge comes later in the list than the parent's.

---

# Practice in the code editor

## Problem

Copil Copac is given a list of n - 1 edges describing a tree of n vertices. He decides to draw it using the following algorithm:
- Step 0: draw the first vertex (vertex 1). Go to step 1.
- Step 1: for every edge in the input, in order: if the edge connects an already drawn vertex u to an undrawn vertex v, draw the undrawn vertex v and the edge. After checking every edge, go to step 2.
- Step 2: if all the vertices are drawn, terminate the algorithm. Otherwise, go to step 1.

The number of readings is defined as the number of times Copil Copac performs step 1.

Find the number of readings needed by Copil Copac to draw the tree.

A vertex drawn earlier in the same reading already counts as drawn for the edges that come later in that reading. An edge whose two endpoints are both undrawn when it is checked is skipped and will be checked again in the next reading.

Input format: The first line contains an integer t, the number of test cases. Each test case starts with a line containing an integer n, the number of vertices. Each of the next n - 1 lines contains two integers u_i and v_i, the endpoints of the i-th edge, given in the order Copil Copac reads them. The edges form a tree.

Output format: For each test case print one line with a single integer: the number of readings needed to draw the whole tree.

## Examples

**Example 1**

```
Input:  n = 6, edges = [[4, 5], [1, 3], [1, 2], [3, 4], [1, 6]]
Output: 2
```

Reading 1: edge (4, 5) is skipped because neither endpoint is drawn, then (1, 3) draws 3, (1, 2) draws 2, (3, 4) draws 4 and (1, 6) draws 6. Reading 2: (4, 5) now draws 5. All vertices are drawn after 2 readings.
**Example 2**

```
Input:  n = 7, edges = [[5, 6], [2, 4], [2, 7], [1, 3], [1, 2], [4, 5]]
Output: 3
```

Reading 1: (1, 3) draws 3 and (1, 2) draws 2; the others are skipped. Reading 2: (2, 4) draws 4, (2, 7) draws 7 and (4, 5) draws 5, but (5, 6) came before 5 was drawn. Reading 3: (5, 6) draws 6. The answer is 3.
**Example 3**

```
Input:  n = 2, edges = [[1, 2]]
Output: 1
```

The single edge (1, 2) draws vertex 2 in the first reading, so the answer is 1.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 2 * 10^5`
- `1 <= u_i, v_i <= n, u_i != v_i`
- `The given edges form a tree.`
- `The sum of n over all test cases does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

Within 1 scan, drawing a vertex only unlocks later edges in that same scan, never earlier ones.

</details>

<details><summary>Hint 2</summary>

A child draws in the same scan as its parent exactly when its own edge position comes after the parent's drawing position.

</details>

<details><summary>Hint 3</summary>

Walk the tree once from vertex 1, propagating each vertex's scan number to its children.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<pair<int,int>> edges(n - 1);
    for (auto &[u, v] : edges) cin >> u >> v;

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
        int[][] edges = new int[n - 1][2];
        for (int i = 0; i < n - 1; i++) {
            edges[i][0] = sc.nextInt();
            edges[i][1] = sc.nextInt();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    edges = [tuple(map(int, input().split())) for _ in range(n - 1)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const edges = [];
for (let i = 1; i <= n - 1; i++) edges.push(lines[i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
1
6
4 5
1 3
1 2
3 4
1 6
```

Expected output:

```
2
```

