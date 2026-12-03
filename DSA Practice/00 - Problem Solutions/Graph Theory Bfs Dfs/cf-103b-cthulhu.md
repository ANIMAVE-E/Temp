# Cthulhu

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: graph-theory, dfs, union-find · Category: Graph Theory Bfs Dfs

> Determine whether a graph matches a shape of rooted trees connected by a single cycle, using a simple connectivity check combined with an exact edge-to-vertex count comparison.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-103b-cthulhu  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-103b-cthulhu

## Problem Statement

An undirected graph with a given number of vertices and edges, guaranteed to have no duplicate edges or self loops, is analyzed to determine whether it matches a specific structural shape, described as 3 or more rooted trees whose individual roots are connected together by a single simple cycle. Determine whether the given graph matches this exact structural description.

![The required shape consists of a single central cycle of connected roots, with tree shaped branches hanging off of each root.](../images/cf-103b-cthulhu/1786347605300-851297540.png)

*The required shape consists of a single central cycle of connected roots, with tree shaped branches hanging off of each root.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a given undirected graph matches a shape formed by several rooted trees whose roots are connected together by a single simple cycle. |
| Input | The number of vertices and edges, followed by the edges themselves. |
| Output | A specific confirmation message if the graph matches the required shape, or a rejection message otherwise. |
| Constraints | Up to 100 vertices, with the graph guaranteed to contain no duplicate edges or self loops. |
| Requirements | The required shape must consist of at least 3 rooted trees, whose roots together form exactly 1 simple cycle connecting them all. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Connectivity and edge count verification, since a graph matches the required shape exactly when it is fully connected and has precisely as many edges as it has vertices, guaranteeing exactly 1 unavoidable cycle exists somewhere within an otherwise tree like structure. |
| Difficulty | Beginner |
| Tags | Graph Theory, DFS, Union Find |
| Interview Focus | Recognizing that a connected graph with exactly as many edges as vertices always contains exactly 1 cycle, with every remaining vertex necessarily hanging off of that cycle through tree shaped branches, exactly matching the required structural description, and that this can be verified directly using a simple connectivity check combined with a straightforward edge count comparison. |

---

## Understand the Problem

A connected graph containing exactly as many edges as vertices is guaranteed to contain exactly 1 unavoidable cycle, since a connected graph with 1 fewer edge than vertices would instead be a plain tree with no cycle at all, and each additional edge beyond that count introduces exactly 1 new independent cycle. Since no duplicate edges or self loops are allowed, this single unavoidable cycle must naturally have a length of at least 3, satisfying the requirement of connecting 3 or more roots together, with every other vertex not part of this cycle hanging off of it through ordinary tree shaped branches, exactly matching the required overall shape.

> **A Simple Way to Picture This**
> 
> Picture a graph as matching the required shape exactly when it forms 1 single connected piece and has exactly enough extra rope, 1 extra edge beyond a plain tree's worth, to tie exactly 1 knot somewhere, with everything else naturally forming simple tree branches hanging off of that single knot.

---

## Understand with Examples

### Example: 6 vertices and 6 edges forming a connected graph

Since the number of edges exactly equals the number of vertices, and the graph is fully connected, exactly 1 unavoidable cycle exists somewhere within the structure, with the remaining vertices naturally forming tree shaped branches off of that cycle, correctly matching the required shape and giving the expected positive confirmation.

![A connected graph with exactly as many edges as vertices always contains exactly 1 unavoidable cycle, matching the required overall shape.](../images/cf-103b-cthulhu/1786347607213-164049153.png)

*A connected graph with exactly as many edges as vertices always contains exactly 1 unavoidable cycle, matching the required overall shape.*

### Example: 6 vertices and only 5 edges

Since the number of edges here is 1 less than the number of vertices, even if the graph were fully connected, it would only ever form a plain tree with absolutely no cycle at all, immediately failing to match the required shape, correctly giving the expected negative result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a connected graph with exactly 1 fewer edge than vertices always forms a plain tree, containing no cycle whatsoever.  
>   
> Observation 2: a connected graph with exactly as many edges as vertices always contains exactly 1 unavoidable cycle, since this represents precisely 1 edge beyond what a plain tree would require.  
>   
> Observation 3: since duplicate edges and self loops are explicitly disallowed, this single unavoidable cycle is always guaranteed to have a length of at least 3, automatically satisfying the requirement of 3 or more connected roots.  
>   
> Observation 4: every vertex not directly part of this cycle must naturally hang off of it through ordinary tree shaped branches, exactly matching the required rooted tree structure.  
>   
> Observation 5: therefore checking whether the graph is fully connected and has exactly as many edges as vertices completely and directly determines whether it matches the required overall shape.

![Checking connectivity together with an exact edge to vertex count match completely determines whether the graph matches the required overall shape.](../images/cf-103b-cthulhu/1786347608827-506965840.png)

*Checking connectivity together with an exact edge to vertex count match completely determines whether the graph matches the required overall shape.*

This turns the problem into a simple 2 part check, verifying the graph is fully connected using a standard traversal or union find structure, and directly comparing the total edge count against the total vertex count.

---

## Brute Force Solution

A more roundabout way to solve this is to explicitly search for the graph's actual cycle structure, attempting to directly identify a single simple cycle and verify that every remaining vertex forms a proper tree shaped branch hanging off of it.

### Step by step algorithm

- Search the graph directly for the presence of any cycle using a traversal that tracks visited edges and back edges.
- Once a cycle is found, verify that it forms exactly 1 single simple cycle, with no additional independent cycles present elsewhere in the graph.
- Verify that every vertex not part of this identified cycle connects back to it through a proper, non cyclic tree shaped path.
- Report the graph as matching the required shape only if every one of these detailed structural checks passes.

![Explicitly searching for and verifying the exact cycle and tree branch structure works correctly but requires significantly more detailed bookkeeping than the simple connectivity and edge count check achieves directly.](../images/cf-103b-cthulhu/1786347610462-806744880.png)

*Explicitly searching for and verifying the exact cycle and tree branch structure works correctly but requires significantly more detailed bookkeeping than the simple connectivity and edge count check achieves directly.*

**python**

```python
def brute_force(n, m, edges):
    adj = [[] for _ in range(n + 1)]
    for u, v in edges:
        adj[u].append(v)
        adj[v].append(u)

    visited = [False] * (n + 1)
    has_cycle = [False]

    def dfs(u, parent):
        visited[u] = True
        for v in adj[u]:
            if not visited[v]:
                dfs(v, u)
            elif v != parent:
                has_cycle[0] = True

    dfs(1, -1)
    connected = all(visited[1:])
    return connected and has_cycle[0] and m == n
```

**java**

```java
static boolean bruteForce(int n, int m, int[][] edges) {
    // Explicitly search for the graph's cycle structure and
    // verify every remaining vertex forms a proper tree branch.
    // Omitted here for brevity, mirrors the approach above.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(int n, int m, vector<pair<int,int>>& edges) {
    // Explicitly search for the graph's cycle structure and
    // verify every remaining vertex forms a proper tree branch.
    // Omitted here for brevity, mirrors the approach above.
    return false;
}
```

### Why the code is written this way

- A depth first search traversal explores the entire graph starting from an arbitrary vertex, tracking which vertices have already been visited.
- Encountering an already visited neighbor other than the immediate parent directly reveals the presence of a cycle.
- The graph is only considered a match if it is fully connected, contains at least 1 detected cycle, and has exactly as many edges as vertices.

---

## Analyze the Brute Force

This method is correct, but explicitly searching for and verifying the detailed cycle and tree branch structure performs unnecessary additional bookkeeping, when a simple connectivity check combined with a direct edge count comparison already fully and correctly determines the answer.

> **Time and Space Complexity**
> 
> Time: O(vertex count plus edge count), from the traversal itself.  
> Space: O(vertex count plus edge count) for the adjacency structure.

Since a connected graph with exactly as many edges as vertices is mathematically guaranteed to contain exactly 1 unavoidable cycle, there is no need to ever explicitly search for or verify the cycle's precise structure.

---

## Optimize the Solution

Directly check whether the graph is fully connected using a standard traversal or union find structure, and separately verify whether the total number of edges exactly equals the total number of vertices.

- Build a union find structure or adjacency structure representing every given edge.
- Determine whether every vertex in the graph belongs to a single fully connected group.
- Separately compare the total given edge count directly against the total vertex count.
- Report the graph as matching the required shape only if both the connectivity check and the exact edge count match succeed simultaneously.

---

## Optimized Solution

### Dry run for 6 vertices and 6 edges forming a connected graph

Processing every given edge through a union find structure merges every vertex into a single connected group, confirming full connectivity. Comparing the given edge count of 6 directly against the vertex count of 6 confirms an exact match, correctly satisfying both required conditions and producing the expected positive confirmation.

### Why This Works

Since a connected graph with exactly as many edges as vertices is mathematically guaranteed to contain exactly 1 unavoidable cycle of length at least 3, given the explicit prohibition on duplicate edges and self loops, with every remaining vertex necessarily forming tree shaped branches hanging off of that single cycle, directly verifying full connectivity alongside this exact edge count match completely and correctly determines whether the graph matches the required overall shape, without ever needing to explicitly locate or verify the cycle's precise structure.

![Directly verifying full connectivity alongside an exact edge count match completely and correctly determines whether the graph matches the required overall shape.](../images/cf-103b-cthulhu/1786347612159-736351773.png)

*Directly verifying full connectivity alongside an exact edge count match completely and correctly determines whether the graph matches the required overall shape.*

### Code walkthrough

**python**

```python
def solve(n, m, edges):
    if m != n:
        return "NO"

    parent = list(range(n + 1))

    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb

    for u, v in edges:
        union(u, v)

    roots = set(find(i) for i in range(1, n + 1))
    return "FHTAGN!" if len(roots) == 1 else "NO"
```

**java**

```java
static String solve(int n, int m, int[][] edges) {
    if (m != n) return "NO";

    int[] parent = new int[n + 1];
    for (int i = 0; i <= n; i++) parent[i] = i;

    for (int[] e : edges) union(parent, e[0], e[1]);

    int root = find(parent, 1);
    for (int i = 2; i <= n; i++) {
        if (find(parent, i) != root) return "NO";
    }
    return "FHTAGN!";
}

static int find(int[] parent, int x) {
    while (parent[x] != x) { parent[x] = parent[parent[x]]; x = parent[x]; }
    return x;
}

static void union(int[] parent, int a, int b) {
    int ra = find(parent, a), rb = find(parent, b);
    if (ra != rb) parent[ra] = rb;
}
```

**cpp**

```cpp
vector<int> parent;

int find(int x) {
    while (parent[x] != x) { parent[x] = parent[parent[x]]; x = parent[x]; }
    return x;
}

void unite(int a, int b) {
    int ra = find(a), rb = find(b);
    if (ra != rb) parent[ra] = rb;
}

string solve(int n, int m, vector<pair<int,int>>& edges) {
    if (m != n) return "NO";

    parent.resize(n + 1);
    iota(parent.begin(), parent.end(), 0);
    for (auto& [u, v] : edges) unite(u, v);

    int root = find(1);
    for (int i = 2; i <= n; i++) {
        if (find(i) != root) return "NO";
    }
    return "FHTAGN!";
}
```

---

## Further Optimization (If Possible)

Since determining connectivity using a union find structure with path compression takes time very close to linear in the vertex and edge count, and comparing the edge count against the vertex count takes only constant time, this approach already runs in nearly linear time, matching the theoretical lower bound since every vertex and edge must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the mathematical guarantee connecting connectivity, edge count, and cycle structure is correctly understood, a simple connectivity check combined with a direct edge count comparison is already the simplest and fastest possible way to reach the exact correct answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (explicitly search for and verify the cycle structure) | O(vertex count plus edge count) | O(vertex count plus edge count) | Correct but performs unnecessary extra structural verification. |
| Optimized (connectivity check with a direct edge count comparison) | O((vertex count plus edge count) times inverse Ackermann) | O(vertex count) | The expected answer, exploiting the guaranteed relationship between connectivity, edge count, and cycle structure. |

---

## Key Takeaways

The core idea is that a connected graph with exactly as many edges as vertices is mathematically guaranteed to contain exactly 1 unavoidable cycle of length at least 3, with every remaining vertex forming tree shaped branches off of it, exactly matching the required shape, letting the entire check reduce to simple connectivity verification combined with a direct edge count comparison.

### Common Mistakes

- Forgetting to check connectivity at all, incorrectly assuming an exact edge count match alone is sufficient regardless of whether the graph is fully connected.
- Forgetting that duplicate edges and self loops are already explicitly disallowed, unnecessarily adding extra checks for a minimum cycle length that is already guaranteed.
- Attempting to explicitly locate and verify the exact cycle structure when a simple connectivity and edge count check already suffices completely.
- Using an inefficient connectivity check without path compression, risking a slower running time on larger graphs.

### Edge Cases

| Case | Detail |
|---|---|
| A graph with exactly as many edges as vertices but not fully connected | Correctly rejected, since multiple separate connected pieces cannot form the required single unified shape. |
| A fully connected graph forming a plain tree with 1 fewer edge than vertices | Correctly rejected, since a plain tree contains no cycle at all. |
| A fully connected graph with more than 1 extra edge beyond a plain tree's worth | Correctly rejected, since this would introduce more than 1 independent cycle, violating the single cycle requirement. |
| The smallest possible valid case, exactly 3 vertices forming a simple triangle | Correctly accepted, since this exactly matches the minimum required cycle length with no additional tree branches needed. |

### Interview Tips

This problem rewards recognizing that an elaborately described structural shape, rooted trees connected by a single cycle, reduces directly to a simple, well known relationship between a graph's connectivity, its edge count, and its vertex count. Clearly explaining why exactly 1 extra edge beyond a plain tree's worth always guarantees exactly 1 unavoidable cycle demonstrates a solid grasp of fundamental graph theory principles.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if duplicate edges or self loops were allowed instead of explicitly disallowed, think about how the guarantee of a minimum cycle length of at least 3 would no longer automatically hold, requiring an additional explicit check.  
>   
> If they say can you also identify which specific vertices form the actual cycle, think about how a depth first search tracking back edges could directly reveal the exact cycle membership once the overall shape has already been confirmed.  
>   
> If they say what if more than 1 independent cycle needed to be allowed instead of exactly 1, think about how the simple edge count comparison would need to be relaxed into an inequality rather than an exact match.

### Interview Follow up Questions

- How would this approach need to change if duplicate edges or self loops were allowed instead of explicitly disallowed?
- Can you also identify which specific vertices form the actual cycle within a matching graph?
- What would happen to this approach if more than 1 independent cycle needed to be allowed instead of exactly 1?
- Why does exactly 1 extra edge beyond a plain tree's worth always guarantee exactly 1 unavoidable cycle?

### Pattern Connections

- Connectivity verification using union find or graph traversal, a foundational technique across countless graph theory problems.
- Edge count versus vertex count relationships, a classical technique for reasoning about a graph's cycle structure without needing to explicitly locate any specific cycle.
- Structural shape verification through simple counting arguments, a recurring theme whenever an elaborately described graph shape reduces to a simple mathematical relationship.

> **Complexity Summary**
> 
> The optimized method runs in nearly linear time using union find with path compression, with O(vertex count) additional space for the parent structure.

---

## Final Summary

- Pattern: connectivity verification combined with a direct edge count comparison against the vertex count.
- Core Idea: a connected graph with exactly as many edges as vertices always contains exactly 1 unavoidable cycle of length at least 3, matching the required shape.
- Time: O((vertex count plus edge count) times inverse Ackermann) for the optimized union find approach, compared to an equally efficient but more complex explicit cycle search.
- Space: O(vertex count) for the union find parent structure.
- Most Important Observation: the mathematical guarantee connecting connectivity, exact edge count, and cycle structure eliminates any need to explicitly locate or verify the cycle itself.
- Interview Difficulty: beginner, a clean introduction to fundamental graph theory relationships between connectivity, edges, and cycles.
- One line memory trick: check that the graph is fully connected and has exactly as many edges as vertices.

---

# Practice in the code editor

## Problem

Once upon a time a man came to the sea and called for the little mermaid, but he only woke up Cthulhu. Satellites took a shot of the monster, and the analysis of the shot resulted in an undirected graph with n vertices and m edges. Now the world's best minds want to determine whether this graph can be regarded as Cthulhu.

Cthulhu looks from space like a spherical body with tentacles attached to it. Formally, an undirected graph is Cthulhu if it can be represented as a set of three or more rooted trees whose roots are connected by a simple cycle.

A rooted tree may consist of its root alone. A simple cycle passes through each of its vertices exactly once and contains at least three vertices. Every vertex and every edge of the graph must belong to this structure.

It is guaranteed that the graph contains no multiple edges and no self loops.

Input format: The first line contains two integers n and m, the number of vertices and edges. Each of the next m lines contains two integers x and y, an edge between vertices x and y.

Output format: Print FHTAGN! if the graph is Cthulhu, otherwise print NO.

## Examples

**Example 1**

```
Input:  n = 6, m = 6, edges = [[6,3],[6,4],[5,1],[2,5],[1,4],[5,4]]
Output: FHTAGN!
```

Vertices 5, 1 and 4 form the cycle 5 - 1 - 4 - 5. Vertex 2 hangs on root 5, the chain 4 - 6 - 3 hangs on root 4, and root 1 has no other vertices. These are three rooted trees joined by a simple cycle.
**Example 2**

```
Input:  n = 6, m = 5, edges = [[5,6],[4,6],[3,1],[5,1],[1,2]]
Output: NO
```

The graph has no cycle at all, so it cannot be Cthulhu.

## Constraints

- `1 <= n <= 100`
- `0 <= m <= n * (n - 1) / 2`
- `1 <= x, y <= n, x != y`
- `No multiple edges and no self loops`

## Hints

<details><summary>Hint 1</summary>

A connected graph with exactly as many edges as vertices always has exactly one cycle.

</details>

<details><summary>Hint 2</summary>

No duplicate edges or self-loops guarantees that cycle has length at least 3.

</details>

<details><summary>Hint 3</summary>

Check connectivity with union find, and compare m against n directly.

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
        for (int i = 0; i < m; i++) {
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
    n, m = map(int, input().split())
    edges = [tuple(map(int, input().split())) for _ in range(m)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = lines[0].split(' ').map(Number);
const edges = [];
for (let i = 1; i <= m; i++) edges.push(lines[i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
6 6
6 3
6 4
5 1
2 5
1 4
5 4
```

Expected output:

```
FHTAGN!
```
**Test 2**

Input:

```
6 5
5 6
4 6
3 1
5 1
1 2
```

Expected output:

```
NO
```

