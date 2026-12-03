# Copil Copac Draws Trees

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: graph-theory, bfs, trees · Category: Graph Theory Bfs Dfs

> Find the number of full passes needed to draw every vertex of a tree using a fixed edge scanning order, via a single BFS propagating pass numbers based on parent edge comparisons.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1830a-copil-copac-draws-trees  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1830a-copil-copac-draws-trees

## Problem Statement

A tree with a given number of vertices is described by a list of edges in a specific fixed order. Starting by drawing only the first vertex, a repeated scanning process examines every edge in the given list order during each pass, drawing any undrawn vertex whenever its edge connects it to an already drawn vertex. This scanning process repeats as many full passes as needed until every vertex has been drawn. Find the total number of full passes required.

![Every pass scans the entire edge list in its original given order, drawing any newly reachable vertex the moment its connecting edge is encountered.](../images/cf-1830a-copil-copac-draws-trees/1786342349150-164275901.png)

*Every pass scans the entire edge list in its original given order, drawing any newly reachable vertex the moment its connecting edge is encountered.*

| Field | Detail |
|---|---|
| Problem Summary | Find the number of full passes through a fixed edge order needed to draw every vertex of a tree, starting from a single vertex. |
| Input | The number of vertices and the tree's edges, given in a specific fixed order. |
| Output | A single integer, the total number of passes required. |
| Constraints | Up to 2e5 vertices per test case, with the sum of vertex counts across all test cases also bounded. |
| Requirements | Every pass scans the entire edge list in its original given order, and a vertex is drawn the instant its connecting edge is reached during any pass. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Breadth first search over the tree rooted at the starting vertex, propagating a computed pass number to every vertex based on comparing each edge's position in the original list against the position of the edge that drew its parent. |
| Difficulty | Intermediate |
| Tags | Graph Theory, BFS, Trees |
| Interview Focus | Recognizing that a vertex can be drawn in the exact same pass as its parent only when the edge connecting them appears later in the original list than the edge that drew the parent itself, and that this comparison can be propagated efficiently through the tree using a single breadth first traversal from the starting vertex. |

---

## Understand the Problem

Since the starting vertex is drawn before any pass even begins, every 1 of its directly connected neighbors can only first be drawn during the very first full pass, regardless of where their connecting edges appear in the list. For any other vertex, whether it can be drawn in the exact same pass as its parent depends entirely on whether the edge connecting it to its parent appears later in the original edge list than the edge that was used to draw the parent itself, since a later position means this edge would still be reached and processed within that very same ongoing pass. If the connecting edge appears earlier or at an equal position instead, the vertex must wait for an entirely new pass, one more than its parent's own pass number.

> **A Simple Way to Picture This**
> 
> Picture reading through the fixed edge list from the very beginning during every single pass. A newly drawn vertex only gets a chance to have its own children drawn within that same reading if their connecting edges happen to appear further along in the very same list, past the point where the vertex itself was just discovered.

---

## Understand with Examples

### Example: 6 vertices with edges 4 to 5, 1 to 3, 1 to 2, 3 to 4, 1 to 6

Vertex 1, the starting point, has its direct neighbors 3, 2, and 6 all drawn during the very first pass, since a starting vertex's neighbors always require at least 1 full pass regardless of edge position. Vertex 4 is connected to vertex 3 through the 4th edge in the list, which appears after the 2nd edge that originally drew vertex 3, so vertex 4 is also drawn during this same first pass. Vertex 5 is connected to vertex 4 through the very 1st edge in the list, which appears before the 4th edge that drew vertex 4, meaning vertex 5 must wait for an entirely new, second pass, giving a total of 2 passes required, matching the expected answer.

![A vertex only joins its parent's exact same pass when their connecting edge appears later in the original list than the edge that drew the parent itself.](../images/cf-1830a-copil-copac-draws-trees/1786342351449-178141578.png)

*A vertex only joins its parent's exact same pass when their connecting edge appears later in the original list than the edge that drew the parent itself.*

### Example: a 7 vertex tree requiring exactly 3 passes

Working through the tree level by level from the starting vertex, comparing each connecting edge's position against the edge that drew its own parent, correctly reveals that some branch of the tree requires 2 additional full passes beyond the first, giving a total of 3 passes overall.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the starting vertex is available before any pass begins, so every 1 of its direct neighbors always requires the very first full pass to be drawn, regardless of their connecting edge's position.  
>   
> Observation 2: for any other vertex, its connecting edge either appears after the edge that drew its own parent, letting it join the parent's exact same pass, or it appears earlier or at the same position, forcing it into an entirely new pass.  
>   
> Observation 3: this comparison only ever depends on the parent's own pass number and the position of the single edge that drew the parent, making it possible to propagate correctly through the tree using a straightforward traversal.  
>   
> Observation 4: performing a breadth first search or depth first search from the starting vertex, tracking both the computed pass number and the position of the edge used to reach every vertex, correctly computes this value for every single vertex in the tree.  
>   
> Observation 5: the final answer is simply the maximum computed pass number found across every vertex in the entire tree.

![Tracking both the computed pass number and the connecting edge's position while traversing the tree correctly propagates the exact pass requirement to every vertex.](../images/cf-1830a-copil-copac-draws-trees/1786342353198-276535425.png)

*Tracking both the computed pass number and the connecting edge's position while traversing the tree correctly propagates the exact pass requirement to every vertex.*

This turns the problem into a single tree traversal from the starting vertex, comparing each edge's original list position against its parent's own connecting edge position to determine whether a new pass is required.

---

## Brute Force Solution

A more roundabout way to solve this is to directly simulate the described process exactly as stated, repeatedly scanning the entire edge list in order during each pass and drawing newly reachable vertices, continuing until every vertex has been drawn.

### Step by step algorithm

- Mark only the starting vertex as drawn initially.
- Begin a new pass, scanning through the entire edge list in its original given order.
- During the scan, whenever an edge connects an already drawn vertex to an undrawn vertex, draw that undrawn vertex immediately.
- Repeat this scanning process as additional passes until every vertex has been drawn, counting the total number of passes performed.

![Directly simulating the described scanning process works correctly but can require scanning the full edge list repeatedly, leading to a running time that scales with the product of the vertex count and the number of passes needed.](../images/cf-1830a-copil-copac-draws-trees/1786342354857-426383823.png)

*Directly simulating the described scanning process works correctly but can require scanning the full edge list repeatedly, leading to a running time that scales with the product of the vertex count and the number of passes needed.*

**python**

```python
def brute_force(n, edges):
    drawn = [False] * (n + 1)
    drawn[1] = True
    total_drawn = 1
    passes = 0
    while total_drawn < n:
        passes += 1
        for u, v in edges:
            if drawn[u] and not drawn[v]:
                drawn[v] = True
                total_drawn += 1
            elif drawn[v] and not drawn[u]:
                drawn[u] = True
                total_drawn += 1
    return passes
```

**java**

```java
static int bruteForce(int n, int[][] edges) {
    // Repeatedly scan the entire edge list in order, drawing
    // newly reachable vertices, counting the total passes.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<pair<int,int>>& edges) {
    // Repeatedly scan the entire edge list in order, drawing
    // newly reachable vertices, counting the total passes.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

### Why the code is written this way

- The starting vertex is marked drawn immediately, before any pass begins.
- Every full pass rescans the entire edge list in its original order, checking each edge for a newly drawable vertex.
- The process repeats, incrementing the pass counter, until every vertex has finally been drawn.

---

## Analyze the Brute Force

This method is correct, but repeatedly rescanning the entire edge list during every pass can require a running time proportional to the product of the vertex count and the number of passes needed, which can become slow in the worst case given this problem's limit of up to 2e5 vertices.

> **Time and Space Complexity**
> 
> Time: O(vertex count times pass count) in the worst case, from repeatedly rescanning the full edge list.  
> Space: O(vertex count) for tracking which vertices have been drawn.

Since the exact pass number for every vertex can be computed directly through a single tree traversal, comparing each edge's position against its parent's connecting edge, there is no need to ever repeatedly rescan the full edge list.

---

## Optimize the Solution

Perform a single breadth first search from the starting vertex, computing for every vertex both its required pass number and the original list position of the edge used to reach it, then report the maximum pass number found across every vertex.

- Build an adjacency structure where each edge also records its original position in the given list.
- Starting from the starting vertex, treat its pass number as 0 and its connecting edge position as an artificial sentinel value larger than any real edge position.
- For every neighboring vertex, compare the connecting edge's position against the current vertex's own connecting edge position, setting the neighbor's pass number to the same value if the new edge appears later, or 1 more otherwise.
- Continue this traversal to every vertex in the tree, and report the maximum pass number found as the final answer.

---

## Optimized Solution

### Dry run for 6 vertices with edges 4 to 5, 1 to 3, 1 to 2, 3 to 4, 1 to 6

Starting at vertex 1 with pass number 0 and a sentinel connecting position, every direct neighbor, vertices 3, 2, and 6, receives pass number 1, since the sentinel value is always treated as smaller than any real edge position, forcing a new pass. Vertex 4, reached from vertex 3 through the 4th edge in the list, compares this position against vertex 3's own connecting edge position of 2, and since 4 is greater than 2, vertex 4 also receives pass number 1. Vertex 5, reached from vertex 4 through the 1st edge in the list, compares this position against vertex 4's own connecting edge position of 4, and since 1 is not greater than 4, vertex 5 receives pass number 2, matching the maximum pass number of 2 found across every vertex.

### Why This Works

Since every pass processes the entire edge list in the exact same fixed order every single time, whether a child vertex can be drawn within its parent's exact same pass depends purely on whether the connecting edge appears after the specific edge that drew the parent, letting this determination be made through a simple direct comparison. Propagating this pass number computation through a single tree traversal correctly captures the effect of every repeated pass without ever needing to actually simulate the repeated scanning process itself.

![A single tree traversal, comparing each edge's position against its parent's own connecting edge, correctly captures the effect of the entire repeated scanning process without any actual repeated simulation.](../images/cf-1830a-copil-copac-draws-trees/1786342356548-78866353.png)

*A single tree traversal, comparing each edge's position against its parent's own connecting edge, correctly captures the effect of the entire repeated scanning process without any actual repeated simulation.*

### Code walkthrough

**python**

```python
from collections import deque

def solve(n, edges):
    adj = [[] for _ in range(n + 1)]
    for idx, (u, v) in enumerate(edges):
        adj[u].append((v, idx))
        adj[v].append((u, idx))

    INF = float('inf')
    pass_num = [-1] * (n + 1)
    incoming_idx = [-1] * (n + 1)
    pass_num[1] = 0
    incoming_idx[1] = INF
    visited = [False] * (n + 1)
    visited[1] = True
    queue = deque([1])

    while queue:
        u = queue.popleft()
        for v, idx in adj[u]:
            if not visited[v]:
                visited[v] = True
                pass_num[v] = pass_num[u] if idx > incoming_idx[u] else pass_num[u] + 1
                incoming_idx[v] = idx
                queue.append(v)

    return max(pass_num[1:n + 1])
```

**java**

```java
static int solve(int n, int[][] edges) {
    List<int[]>[] adj = new List[n + 1];
    for (int i = 0; i <= n; i++) adj[i] = new ArrayList<>();
    for (int idx = 0; idx < edges.length; idx++) {
        int u = edges[idx][0], v = edges[idx][1];
        adj[u].add(new int[]{v, idx});
        adj[v].add(new int[]{u, idx});
    }

    int INF = Integer.MAX_VALUE;
    int[] passNum = new int[n + 1];
    int[] incomingIdx = new int[n + 1];
    boolean[] visited = new boolean[n + 1];
    passNum[1] = 0;
    incomingIdx[1] = INF;
    visited[1] = true;
    Deque<Integer> queue = new ArrayDeque<>();
    queue.add(1);

    int best = 0;
    while (!queue.isEmpty()) {
        int u = queue.poll();
        best = Math.max(best, passNum[u]);
        for (int[] edge : adj[u]) {
            int v = edge[0], idx = edge[1];
            if (!visited[v]) {
                visited[v] = true;
                passNum[v] = idx > incomingIdx[u] ? passNum[u] : passNum[u] + 1;
                incomingIdx[v] = idx;
                queue.add(v);
            }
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
        adj[u].push_back({v, idx});
        adj[v].push_back({u, idx});
    }

    const int INF = INT_MAX;
    vector<int> passNum(n + 1, -1), incomingIdx(n + 1, -1);
    vector<bool> visited(n + 1, false);
    passNum[1] = 0;
    incomingIdx[1] = INF;
    visited[1] = true;
    queue<int> q;
    q.push(1);

    int best = 0;
    while (!q.empty()) {
        int u = q.front(); q.pop();
        best = max(best, passNum[u]);
        for (auto& [v, idx] : adj[u]) {
            if (!visited[v]) {
                visited[v] = true;
                passNum[v] = idx > incomingIdx[u] ? passNum[u] : passNum[u] + 1;
                incomingIdx[v] = idx;
                q.push(v);
            }
        }
    }
    return best;
}
```

---

## Further Optimization (If Possible)

Since every vertex and every edge is examined only a constant number of times during the single traversal, this approach already runs in time directly proportional to the vertex count, matching the theoretical lower bound since every vertex and edge must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the pass number propagation rule is correctly derived, a single tree traversal computing it for every vertex is already the simplest and fastest possible way to reach the exact correct answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (repeatedly simulate the scanning process) | O(vertex count times pass count) | O(vertex count) | Correct but can be noticeably slower for trees requiring many passes. |
| Optimized (single traversal with pass number propagation) | O(vertex count) | O(vertex count) | The expected answer, avoiding any repeated simulation entirely. |

---

## Key Takeaways

The core idea is that a vertex joins its parent's exact same pass only when their connecting edge appears later in the original list than the edge that drew the parent, letting a single tree traversal correctly compute every vertex's required pass number without ever simulating the repeated scanning process directly.

### Common Mistakes

- Forgetting that the starting vertex's direct neighbors always require the first pass regardless of their connecting edge's position, since the starting vertex is available before any pass begins.
- Comparing an edge's position against the wrong reference point, instead of specifically the edge that drew the immediate parent.
- Actually simulating the repeated scanning process directly, leading to unnecessary extra running time compared to the single traversal approach.
- Forgetting to track the connecting edge's position separately from the pass number itself, since both pieces of information are needed for correct propagation.

### Edge Cases

| Case | Detail |
|---|---|
| A tree with only 2 vertices | Correctly requires exactly 1 pass, since the single edge connects the starting vertex directly to the only other vertex. |
| A tree shaped like a straight line, edges given in a favorable order | Correctly requires only 1 pass if every edge along the line appears in increasing order relative to its parent. |
| A tree shaped like a straight line, edges given in a maximally unfavorable order | Correctly requires many passes, up to close to the vertex count, if every edge appears before its parent's own connecting edge. |
| A star shaped tree with every vertex directly connected to the starting vertex | Correctly requires exactly 1 pass, since every direct neighbor is drawn together in the first pass regardless of edge order. |

### Interview Tips

This problem rewards recognizing that a seemingly procedural, repeated scanning simulation reduces directly to a single graph traversal once the underlying pass propagation rule is correctly identified. Clearly explaining why the starting vertex requires special handling, since it is available before any real pass begins, demonstrates careful attention to the problem's precise mechanics.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the starting vertex could be chosen differently, think about how the entire pass number computation would need to be rerun from that new starting vertex, since the underlying tree structure relative to the root changes.  
>   
> If they say can you solve this using depth first search instead of breadth first search, think about how the exact same pass number propagation rule applies identically regardless of traversal order, since each vertex's computation only depends on its own parent.  
>   
> If they say what if multiple starting vertices were drawn simultaneously at step 0, think about how every one of those starting vertices would need the same sentinel treatment for their own direct neighbors.

### Interview Follow up Questions

- How would this approach need to change if the starting vertex could be chosen differently?
- Can you solve this using depth first search instead of breadth first search, and would the result differ?
- What would happen if multiple vertices were drawn simultaneously at the very start instead of just 1?
- Why does the starting vertex require special sentinel handling compared to every other vertex in the tree?

### Pattern Connections

- Tree traversal with propagated auxiliary state, a common technique whenever a vertex's computed value depends on comparing its own edge against its parent's edge.
- Simulating a repeated process through a single traversal, a broadly reusable technique whenever a seemingly iterative process can be reduced to a direct structural computation.
- Rooted tree analysis using breadth first search, a foundational technique across countless tree based competitive programming problems.

> **Complexity Summary**
> 
> The optimized method runs in O(vertex count) time using a single breadth first traversal, with O(vertex count) additional space for the pass number and connecting edge tracking.

---

## Final Summary

- Pattern: single tree traversal propagating a pass number based on comparing each edge's original list position against its parent's connecting edge.
- Core Idea: a vertex joins its parent's exact same pass only when their connecting edge appears later in the original list than the edge that drew the parent.
- Time: O(vertex count) for the optimized single traversal, compared to O(vertex count times pass count) for directly simulating the repeated scanning process.
- Space: O(vertex count) for tracking every vertex's pass number and connecting edge position.
- Most Important Observation: the starting vertex requires special sentinel treatment, since it is available before any real pass begins, forcing its direct neighbors into the first pass unconditionally.
- Interview Difficulty: intermediate, requiring recognition that a repeated simulation reduces to a single traversal with a carefully derived propagation rule.
- One line memory trick: compare each edge's list position against its parent's connecting edge position, propagating the pass number accordingly through a single traversal.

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
Input:  t = 2
n = 6, edges = [[4, 5], [1, 3], [1, 2], [3, 4], [1, 6]]
n = 7, edges = [[5, 6], [2, 4], [2, 7], [1, 3], [1, 2], [4, 5]]
Output: 2
3
```

Test 1: Reading 1: edge (4, 5) is skipped because neither endpoint is drawn, then (1, 3) draws 3, (1, 2) draws 2, (3, 4) draws 4 and (1, 6) draws 6. Reading 2: (4, 5) now draws 5. All vertices are drawn after 2 readings.
Test 2: Reading 1: (1, 3) draws 3 and (1, 2) draws 2; the others are skipped. Reading 2: (2, 4) draws 4, (2, 7) draws 7 and (4, 5) draws 5, but (5, 6) came before 5 was drawn. Reading 3: (5, 6) draws 6. The answer is 3.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 2 * 10^5`
- `1 <= u_i, v_i <= n, u_i != v_i`
- `The given edges form a tree.`
- `The sum of n over all test cases does not exceed 2 * 10^5.`

## Hints

<details><summary>Hint 1</summary>

The starting vertex's direct neighbors always need the first pass.

</details>

<details><summary>Hint 2</summary>

A child joins its parent's same pass only if its edge appears later in the list than the edge that drew the parent.

</details>

<details><summary>Hint 3</summary>

Propagate this pass number through a single BFS or DFS from the starting vertex.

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
        vector<pair<int,int>> edges(n - 1);
        for (auto &e : edges) cin >> e.first >> e.second;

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
            int[][] edges = new int[n - 1][2];
            for (int i = 0; i < n - 1; i++) {
                edges[i][0] = sc.nextInt();
                edges[i][1] = sc.nextInt();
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
        edges = [tuple(map(int, input().split())) for _ in range(n - 1)]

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
  const edges = [];
  for (let i = 0; i < n - 1; i++) edges.push(lines[idx++].split(' ').map(Number));

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
2
6
4 5
1 3
1 2
3 4
1 6
7
5 6
2 4
2 7
1 3
1 2
4 5
```

Expected output:

```
2
3
```

