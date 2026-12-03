# Graph Valid Tree

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: graphs, union-find · Category: Graphs

> A separate cycle search and connectivity check versus Union-Find combining both in a single pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/graph-valid-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/graph-valid-tree

## 1. Problem Statement

**Problem Summary:** Given n nodes labelled from 0 to n minus 1, and a list of undirected edges, return true if these edges form a valid tree, meaning every node is connected, there is exactly one path between any pair of nodes, and there are no cycles.

![](../images/graph-valid-tree/1786176329843-834925577.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | n, the number of nodes, and edges, a list of pairs describing undirected connections. |
| Output | A boolean, true if the edges form a single valid tree covering all n nodes, false otherwise. |
| Constraint | A valid tree with n nodes always has exactly n minus 1 edges, never more, never fewer. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Union-Find, using it to simultaneously detect cycles and confirm full connectivity in a single pass over the edges. |
| Difficulty | Intermediate |
| Tags | Graphs, Union Find |
| Interview Focus | Recognising the two conditions that together define a valid tree, exactly n minus 1 edges, and no cycles, which combined guarantee full connectivity as well. |

---

## 3. Understand the Problem

A valid tree has a very specific structure, every node reachable from every other node, but with no redundant connections at all. This means the number of edges is tightly constrained, and no edge is allowed to create a cycle.

> **Imagine trying to verify a family tree diagram is drawn correctly, meaning every person connects back to a single shared ancestor with exactly one path, no person accidentally connected to two different ancestors forming a loop, and no isolated family group floating disconnected from the rest. Checking both of these properties together confirms a valid tree structure.**
> 
> Analogy: A Family Tree With No Loops And No Disconnected Branches

![](../images/graph-valid-tree/1786176330578-191574337.png)

*A valid tree connects every node with exactly one path between any pair, no cycles and no separate pieces*

---

## 4. Understand with Examples

### Example: n equal to 5, edges 0-1, 0-2, 0-3, 1-4

| Step | Result |
|---|---|
| Exactly 4 edges for 5 nodes, all connected, no cycles | valid tree |
| Answer | true |

### Example: n equal to 5, edges 0-1, 1-2, 2-3, 1-3, 1-4

| Step | Result |
|---|---|
| 5 edges for 5 nodes, already more than n minus 1 | a cycle must exist |
| Answer | false |

### Edge case: n equal to 1, no edges at all

A single node with no edges is trivially a valid tree by itself, so the answer is true.

---

## 5. How Should We Think?

Checking connectivity and checking for cycles separately both work, but they can be combined into a single efficient pass using Union-Find.

> 💡 **How Should We Think?**
> 
> Observation 1: A valid tree with n nodes must have exactly n minus 1 edges. If the given edge count differs from this at all, the graph can immediately be rejected without any further work.  
>   
> Observation 2: Assuming the edge count is correct, processing each edge with Union-Find and checking whether its two endpoints are already in the same group directly detects a cycle, since connecting two nodes already in the same group means an alternate path already existed.  
>   
> Observation 3: If no edge ever connects two nodes already in the same group, and the edge count is exactly n minus 1, then the graph must end up as a single connected group, since n minus 1 successful merges starting from n separate groups always produces exactly one group.  
>   
> Observation 4: This means the edge count check plus a cycle free pass through Union-Find together are enough to fully confirm a valid tree, without needing a separate connectivity search afterward.

![](../images/graph-valid-tree/1786176331509-979230656.png)

*Exactly n minus 1 edges plus full connectivity together guarantee a valid tree*

Combining the edge count check with cycle detection through Union-Find answers both required conditions for a valid tree in a single pass.

---

## 6. Brute Force Solution

Search the whole graph to check for any cycle, and separately perform a full connectivity search to confirm every node is reachable.

### Step by step algorithm

- Build an adjacency list from the edges.
- Perform a depth first search from node 0, tracking the parent used to reach each node, and reject immediately if a cycle is detected, meaning a neighbour is revisited that is not the direct parent.
- After the search, check whether every node was actually visited, confirming full connectivity.

![](../images/graph-valid-tree/1786176332206-810510876.png)

*Brute force, a full cycle detecting search plus a separate full connectivity search*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool hasCycleDfs(int node, int parent, vector<vector<int>>& adj, vector<bool>& visited) {
    visited[node] = true;
    for (int neighbor : adj[node]) {
        if (neighbor == parent) continue;
        if (visited[neighbor]) return true;             // found a cycle
        if (hasCycleDfs(neighbor, node, adj, visited)) return true;
    }
    return false;
}

bool validTree(int n, vector<vector<int>>& edges) {
    vector<vector<int>> adj(n);
    for (auto& e : edges) {
        adj[e[0]].push_back(e[1]);
        adj[e[1]].push_back(e[0]);
    }
    vector<bool> visited(n, false);
    if (hasCycleDfs(0, -1, adj, visited)) return false;
    for (bool v : visited) if (!v) return false;          // separate connectivity check
    return true;
}
```

**java**

```java
import java.util.*;

public class Main {
    boolean hasCycleDfs(int node, int parent, List<List<Integer>> adj, boolean[] visited) {
        visited[node] = true;
        for (int neighbor : adj.get(node)) {
            if (neighbor == parent) continue;
            if (visited[neighbor]) return true;              // found a cycle
            if (hasCycleDfs(neighbor, node, adj, visited)) return true;
        }
        return false;
    }

    boolean validTree(int n, int[][] edges) {
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
        for (int[] e : edges) {
            adj.get(e[0]).add(e[1]);
            adj.get(e[1]).add(e[0]);
        }
        boolean[] visited = new boolean[n];
        if (hasCycleDfs(0, -1, adj, visited)) return false;
        for (boolean v : visited) if (!v) return false;        // separate connectivity check
        return true;
    }
}
```

**python**

```python
def has_cycle_dfs(node, parent, adj, visited):
    visited[node] = True
    for neighbor in adj[node]:
        if neighbor == parent:
            continue
        if visited[neighbor]:
            return True             # found a cycle
        if has_cycle_dfs(neighbor, node, adj, visited):
            return True
    return False


def valid_tree(n, edges):
    adj = [[] for _ in range(n)]
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)
    visited = [False] * n
    if has_cycle_dfs(0, -1, adj, visited):
        return False
    return all(visited)          # separate connectivity check
```

### Why the code is written this way

- Tracking the parent during the search is what allows distinguishing a genuine cycle from simply walking back along the edge just used.
- Checking full connectivity as a separate step after the cycle check keeps the two concerns clearly distinct, at the cost of iterating the visited array once more.

---

## 7. Analyze the Brute Force

This correctly identifies both cycles and disconnected pieces, since the search explicitly tracks both properties.

> **Note**
> 
> **Time:** O of n plus e, for building the adjacency list and performing the single search.  
> **Space:** O of n plus e, for the adjacency list, the visited array, and the recursion stack.

**Limitation:** this is already reasonably efficient, though the edge count is not checked upfront, which is actually a fast and simple early rejection that this version misses entirely.

---

## 8. Optimize the Solution

> 💡 **Why Union-Find Handles Both Checks Together**
> 
> What is missed by not checking the edge count first: a graph with too many or too few edges can be rejected immediately, without doing any traversal at all, which is a cheap, instant shortcut.  
>   
> What changes: first check that the edge count is exactly n minus 1. Then process every edge with Union-Find, rejecting immediately if any edge connects two nodes already in the same group, which is a direct cycle detection with no separate connectivity check needed afterward.

First confirm the edge count equals n minus 1, rejecting immediately otherwise. Then, using Union-Find, process every edge, and if any edge connects two nodes that are already in the same group, reject immediately, since that means a cycle exists. If every edge is processed without ever finding two nodes already in the same group, the graph is a valid tree.

---

## 9. Optimized Solution

The edge count check alone eliminates a large class of invalid inputs instantly, and Union-Find then confirms the rest in a single pass with no separate connectivity search needed.

### Dry run for n equal to 5, edges 0-1, 0-2, 0-3, 1-4

| Check | Result |
|---|---|
| Edge count equals n minus 1, that is 4 | passes |
| Process 0-1, 0-2, 0-3, 1-4 with Union-Find | no edge ever connects two already merged nodes |
| Conclusion | valid tree |

![](../images/graph-valid-tree/1786176333061-475066221.png)

*No edge ever connects two already merged nodes, and everything ends up in one group*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class UnionFind {
public:
    vector<int> parent;
    UnionFind(int n) { parent.resize(n); iota(parent.begin(), parent.end(), 0); }
    int find(int x) { if (parent[x] != x) parent[x] = find(parent[x]); return parent[x]; }
    bool unite(int a, int b) {
        int ra = find(a), rb = find(b);
        if (ra == rb) return false;
        parent[ra] = rb;
        return true;
    }
};

bool validTree(int n, vector<vector<int>>& edges) {
    if ((int)edges.size() != n - 1) return false;      // an instant, cheap rejection
    UnionFind uf(n);
    for (auto& e : edges) {
        if (!uf.unite(e[0], e[1])) return false;          // this edge would create a cycle
    }
    return true;
}
```

**java**

```java
import java.util.*;

public class Main {
    int[] parent;
    int find(int x) { if (parent[x] != x) parent[x] = find(parent[x]); return parent[x]; }
    boolean unite(int a, int b) {
        int ra = find(a), rb = find(b);
        if (ra == rb) return false;
        parent[ra] = rb;
        return true;
    }

    boolean validTree(int n, int[][] edges) {
        if (edges.length != n - 1) return false;         // an instant, cheap rejection
        parent = new int[n];
        for (int i = 0; i < n; i++) parent[i] = i;
        for (int[] e : edges) {
            if (!unite(e[0], e[1])) return false;            // this edge would create a cycle
        }
        return true;
    }
}
```

**python**

```python
def find(parent, x):
    if parent[x] != x:
        parent[x] = find(parent, parent[x])
    return parent[x]


def unite(parent, a, b):
    ra, rb = find(parent, a), find(parent, b)
    if ra == rb:
        return False
    parent[ra] = rb
    return True


def valid_tree(n, edges):
    if len(edges) != n - 1:
        return False                # an instant, cheap rejection
    parent = list(range(n))
    for a, b in edges:
        if not unite(parent, a, b):
            return False            # this edge would create a cycle
    return True
```

### Why This Works

The edge count check alone rules out graphs with too many edges, which must contain a cycle, and too few edges, which cannot possibly be fully connected. Once the count is confirmed correct, Union-Find guarantees that if no edge ever merges two already connected nodes, meaning no cycle forms, then exactly n minus 1 successful merges must have occurred, which starting from n separate groups always collapses down to exactly one single connected group, satisfying full connectivity automatically.

> **Note**
> 
> **Time:** O of n plus e, nearly linear thanks to path compression in Union-Find.  
> **Space:** O(n), for the parent array.

---

## 10. Complexity Comparison

![](../images/graph-valid-tree/1786176333808-480247831.png)

*Union-Find naturally detects cycles and tracks connectivity at the same time, in one pass*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Separate cycle search and connectivity check | O of n plus e | O of n plus e | Correct, but does two logically separate passes. |
| Edge count check plus Union-Find | O of n plus e, nearly constant per operation | O(n) | This is the expected solution, cleaner and combines both checks. |

---

## 11. Key Takeaways

This problem reinforces the exact numeric and structural properties that define a valid tree, and shows how Union-Find naturally captures both cycle detection and connectivity in one pass.

### Common Mistakes

- Forgetting the edge count check entirely, which is a cheap early rejection that avoids unnecessary work.
- Only checking for cycles without confirming full connectivity, missing graphs that are cycle free but split into multiple disconnected pieces.
- In the depth first search version, forgetting to exclude the direct parent when checking for already visited neighbours, incorrectly flagging every edge as a cycle.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equal to 1, no edges | Trivially a valid tree, a single node by itself. |
| Exactly n minus 1 edges, but disconnected | Impossible in practice, since if no cycle forms, n minus 1 edges automatically guarantee full connectivity. |
| More edges than n minus 1 | Immediately rejected, since a cycle must exist. |

### Interview Tips

Mention the edge count shortcut early, since interviewers appreciate seeing that cheap check made explicit before diving into cycle detection.

> **Note**
> 
> If the interviewer asks **"why does n minus 1 edges with no cycle imply full connectivity"**, think: starting from n separate groups, every successful merge that avoids a cycle reduces the group count by exactly one, so n minus 1 successful merges must reduce n groups down to exactly one single group.

### Interview Follow-up Questions

- How would you count the number of edges that would need to be removed to turn a general graph into a forest?
- How would you check if a directed graph forms a valid tree, rather than an undirected one?
- Can you solve this without Union-Find, using only depth first search, and what would the tradeoffs be?

### Pattern Connections

- Number of Connected Components in an Undirected Graph, which uses the same Union-Find merging idea without the added tree specific checks.
- Redundant Connection, which uses Union-Find to find the single extra edge that turns a valid tree into a graph with a cycle.

> **Note**
> 
> Brute force: O of n plus e time, O of n plus e space. Optimized: O of n plus e time with Union-Find, O(n) space.

---

## 12. Final Summary

- **Pattern:** Union-Find, combined with an edge count check, to confirm both cycle freedom and full connectivity together.
- **Core Idea:** a valid tree has exactly n minus 1 edges and no cycles, and Union-Find detects a cycle directly whenever an edge connects two already merged nodes.
- **Time:** O of n plus e for both approaches.
- **Space:** O of n plus e for the search based approach, O(n) for Union-Find.
- **Most Important Observation:** n minus 1 cycle free edges among n nodes automatically guarantees full connectivity, no separate check is needed.
- **Interview Difficulty:** medium, mostly about correctly combining the edge count shortcut with Union-Find based cycle detection.
- **One line memory trick:** exactly n minus 1 edges, and no edge should ever connect two nodes already in the same group.

---

# Practice in the code editor

## Problem

You have a graph of n nodes labeled from 0 to n - 1. You are given an integer n and a list of edges where edges[i] = [a_i, b_i] indicates that there is an undirected edge between nodes a_i and b_i in the graph.

Return true if the edges of the given graph make up a valid tree, and false otherwise.

A valid tree is connected (every node can reach every other node) and has no cycles. Equivalently, the graph has exactly n - 1 edges and is connected. A single node with no edges is a valid tree, while a graph with more than one connected component is not.

Input format: the first line contains n. The second line contains m, the number of edges. Each of the next m lines contains an edge as two integers a and b separated by a space.

Output format: print true if the edges form a valid tree, otherwise print false.

## Examples

**Example 1**

```
Input:  n = 5, edges = [[0,1],[0,2],[0,3],[1,4]]
Output: true
```

There are 4 = n - 1 edges, every node is reachable from node 0, and there is no cycle, so the graph is a tree.
**Example 2**

```
Input:  n = 5, edges = [[0,1],[1,2],[2,3],[1,3],[1,4]]
Output: false
```

The edges 1-2, 2-3 and 1-3 form a cycle, so the graph is not a tree.
**Example 3**

```
Input:  n = 4, edges = [[0,1],[2,3]]
Output: false
```

There is no cycle, but nodes 0 and 1 cannot reach nodes 2 and 3, so the graph is not connected.

## Constraints

- `1 <= n <= 2000`
- `0 <= edges.length <= 5000`
- `edges[i].length == 2`
- `0 <= a_i, b_i < n`
- `a_i != b_i`
- `There are no self-loops or repeated edges`

## Hints

<details><summary>Hint 1</summary>

A tree with n nodes has exactly n - 1 edges.

</details>

<details><summary>Hint 2</summary>

It must also be connected (no cycles follow from those two facts).

</details>

<details><summary>Hint 3</summary>

Union-Find: if an edge joins two nodes already connected, there is a cycle.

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
5
4
0 1
0 2
0 3
1 4
```

Expected output:

```
true
```

