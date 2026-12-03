# Number of Connected Components in an Undirected Graph

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: graphs, union-find · Category: Graphs

> Adjacency list search versus Union-Find, merging groups directly from the edge list.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-connected-components-in-an-undirected-graph  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-connected-components-in-an-undirected-graph

## 1. Problem Statement

**Problem Summary:** Given n nodes labelled from 0 to n minus 1, and a list of undirected edges where each edge connects two nodes, return the total number of connected components in the graph.

![](../images/number-of-connected-components-in-an-undirected-graph/1786176320293-480512266.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | n, the number of nodes, and edges, a list of pairs describing undirected connections. |
| Output | An integer, the number of separate connected groups of nodes. |
| Constraint | A node with no edges at all still counts as its own separate connected component. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Union-Find, also called Disjoint Set Union, merging nodes into groups edge by edge and tracking how many distinct groups remain. |
| Difficulty | Intermediate |
| Tags | Graphs, Union Find |
| Interview Focus | Recognising that Union-Find answers this directly from the edge list, without needing to build a full adjacency list first. |

---

## 3. Understand the Problem

A connected component is a maximal group of nodes where every node can reach every other node in the same group through some sequence of edges, and no edge connects it to any node outside the group.

> **Imagine a list of pairs describing who is friends with whom. Two people belong to the same friend group if they are connected through some chain of friendships, even if not directly friends themselves. Counting the total number of separate friend groups, including people with no friends at all forming their own lonely group, is exactly this same problem.**
> 
> Analogy: Counting Separate Friend Groups From A List Of Friendships

![](../images/number-of-connected-components-in-an-undirected-graph/1786176320959-824649411.png)

*Two separate connected groups, so the answer is 2*

---

## 4. Understand with Examples

### Example: n equal to 5, edges 0 to 1, 1 to 2, 3 to 4

| Step | Result |
|---|---|
| Nodes 0, 1, 2 form one connected group | one component |
| Nodes 3, 4 form a second connected group | another component |
| Answer | 2 |

### Example: n equal to 5, edges 0 to 1, 1 to 2, 2 to 3, 3 to 4

| Step | Result |
|---|---|
| Every node connects into one long chain | a single connected group |
| Answer | 1 |

### Edge case: n nodes with no edges at all

With no edges connecting anything, every single node is its own separate component, so the answer equals n.

---

## 5. How Should We Think?

Searching outward from every unvisited node correctly counts components, but Union-Find offers a way to answer this by processing the edges directly, without ever building an adjacency list.

> 💡 **How Should We Think?**
> 
> Observation 1: Start by assuming every node is its own separate group, giving n groups initially.  
>   
> Observation 2: For each edge, check whether its two endpoints already belong to the same group. If they do not, merging their groups together reduces the total number of distinct groups by exactly one.  
>   
> Observation 3: If the two endpoints of an edge already belong to the same group, that edge does not reduce the group count at all, since it only adds an alternate connection within an already merged group.  
>   
> Observation 4: After processing every edge this way, the number of groups remaining is exactly the number of connected components in the graph.

![](../images/number-of-connected-components-in-an-undirected-graph/1786176321626-109229291.png)

*Union-Find merges groups edge by edge, tracking how many distinct groups remain*

Processing edges directly and merging groups as needed, rather than building a full graph structure first, is what makes Union-Find a natural fit for this problem.

---

## 6. Brute Force Solution

Build an adjacency list from the edges, then for every unvisited node, search outward marking every node reachable from it, counting one connected component per such search.

### Step by step algorithm

- Build an adjacency list representing every node's direct neighbours.
- For every node not yet visited, start a depth first or breadth first search, marking every reachable node as visited.
- Count one connected component for each such search started.

![](../images/number-of-connected-components-in-an-undirected-graph/1786176322409-950564055.png)

*Brute force, a fresh search from every unvisited node using an adjacency list*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void dfs(int node, vector<vector<int>>& adj, vector<bool>& visited) {
    visited[node] = true;
    for (int neighbor : adj[node]) {
        if (!visited[neighbor]) dfs(neighbor, adj, visited);
    }
}

int countComponents(int n, vector<vector<int>>& edges) {
    vector<vector<int>> adj(n);
    for (auto& e : edges) {
        adj[e[0]].push_back(e[1]);
        adj[e[1]].push_back(e[0]);
    }
    vector<bool> visited(n, false);
    int components = 0;
    for (int i = 0; i < n; i++) {
        if (!visited[i]) {
            dfs(i, adj, visited);           // one search discovers a whole component
            components++;
        }
    }
    return components;
}
```

**java**

```java
import java.util.*;

public class Main {
    void dfs(int node, List<List<Integer>> adj, boolean[] visited) {
        visited[node] = true;
        for (int neighbor : adj.get(node)) {
            if (!visited[neighbor]) dfs(neighbor, adj, visited);
        }
    }

    int countComponents(int n, int[][] edges) {
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
        for (int[] e : edges) {
            adj.get(e[0]).add(e[1]);
            adj.get(e[1]).add(e[0]);
        }
        boolean[] visited = new boolean[n];
        int components = 0;
        for (int i = 0; i < n; i++) {
            if (!visited[i]) {
                dfs(i, adj, visited);              // one search discovers a whole component
                components++;
            }
        }
        return components;
    }
}
```

**python**

```python
def dfs(node, adj, visited):
    visited[node] = True
    for neighbor in adj[node]:
        if not visited[neighbor]:
            dfs(neighbor, adj, visited)


def count_components(n, edges):
    adj = [[] for _ in range(n)]
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)
    visited = [False] * n
    components = 0
    for i in range(n):
        if not visited[i]:
            dfs(i, adj, visited)         # one search discovers a whole component
            components += 1
    return components
```

### Why the code is written this way

- Building the adjacency list first makes the search step straightforward, since every node's neighbours are directly available.
- Counting a new component only when a node is reached through the outer unvisited check guarantees every component is counted exactly once.

---

## 7. Analyze the Brute Force

This correctly counts every connected component, since each search fully explores one component before the next unvisited node starts a new one.

> **Note**
> 
> **Time:** O of n plus e, where e is the number of edges, for building the adjacency list and performing the searches.  
> **Space:** O of n plus e, for the adjacency list, the visited array, and the recursion stack.

**Limitation:** building a full adjacency list is extra structure that is not strictly required, since the same answer can be reached by processing the edge list directly.

---

## 8. Optimize the Solution

> 💡 **Why Union-Find Processes Edges Directly**
> 
> Why building an adjacency list is more than necessary: the question only asks how many distinct groups the edges create, which can be tracked incrementally as each edge is processed, without ever needing to look up a node's full neighbour list.  
>   
> What changes: use a Union-Find structure, starting with n separate groups. For each edge, if its two endpoints are in different groups, merge them and reduce the group count by one, otherwise skip that edge entirely.

Initialize a parent array where every node starts as its own parent, representing n separate groups. For each edge, find the representative of each endpoint's group. If they differ, union the two groups together and decrease a running group count by one. After processing every edge, the running group count is the answer.

---

## 9. Optimized Solution

Each edge either merges two previously separate groups, reducing the count by one, or connects two nodes already in the same group, changing nothing.

### Dry run for n equal to 5, edges 0 to 1, 1 to 2, 3 to 4

| Edge Processed | Action | Groups Remaining |
|---|---|---|
| start | 5 separate groups | 5 |
| 0 to 1 | different groups, merge | 4 |
| 1 to 2 | different groups, merge | 3 |
| 3 to 4 | different groups, merge | 2 |

![](../images/number-of-connected-components-in-an-undirected-graph/1786176323076-540698455.png)

*Each edge that connects two different groups reduces the group count by one*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class UnionFind {
public:
    vector<int> parent;
    UnionFind(int n) {
        parent.resize(n);
        iota(parent.begin(), parent.end(), 0);
    }
    int find(int x) {
        if (parent[x] != x) parent[x] = find(parent[x]);   // path compression
        return parent[x];
    }
    bool unite(int a, int b) {
        int ra = find(a), rb = find(b);
        if (ra == rb) return false;
        parent[ra] = rb;
        return true;
    }
};

int countComponents(int n, vector<vector<int>>& edges) {
    UnionFind uf(n);
    int components = n;
    for (auto& e : edges) {
        if (uf.unite(e[0], e[1])) {
            components--;                       // this edge merged two previously separate groups
        }
    }
    return components;
}
```

**java**

```java
import java.util.*;

public class Main {
    int[] parent;

    int find(int x) {
        if (parent[x] != x) parent[x] = find(parent[x]);   // path compression
        return parent[x];
    }

    boolean unite(int a, int b) {
        int ra = find(a), rb = find(b);
        if (ra == rb) return false;
        parent[ra] = rb;
        return true;
    }

    int countComponents(int n, int[][] edges) {
        parent = new int[n];
        for (int i = 0; i < n; i++) parent[i] = i;
        int components = n;
        for (int[] e : edges) {
            if (unite(e[0], e[1])) {
                components--;                       // this edge merged two previously separate groups
            }
        }
        return components;
    }
}
```

**python**

```python
def find(parent, x):
    if parent[x] != x:
        parent[x] = find(parent, parent[x])   # path compression
    return parent[x]


def unite(parent, a, b):
    ra, rb = find(parent, a), find(parent, b)
    if ra == rb:
        return False
    parent[ra] = rb
    return True


def count_components(n, edges):
    parent = list(range(n))
    components = n
    for a, b in edges:
        if unite(parent, a, b):
            components -= 1              # this edge merged two previously separate groups
    return components
```

### Why This Works

Every node starts in its own group, correctly matching the case of no edges at all. Each edge either joins two groups that were previously separate, which must reduce the total group count by exactly one, or it connects two nodes already in the same group, in which case nothing about the grouping changes. Since this accounting is exact for every edge, the final group count correctly equals the number of connected components.

> **Note**
> 
> **Time:** O of n plus e times the inverse Ackermann function, which behaves like a small constant in practice, thanks to path compression.  
> **Space:** O(n), for the parent array.

---

## 10. Complexity Comparison

![](../images/number-of-connected-components-in-an-undirected-graph/1786176323742-903146460.png)

*Union-Find answers this using only the edge list, without building a separate graph structure*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Adjacency list plus search | O of n plus e | O of n plus e | Correct and intuitive, a solid first answer. |
| Union-Find over the edge list | O of n plus e, nearly constant per operation | O(n) | This is the expected solution, especially for this problem's phrasing. |

---

## 11. Key Takeaways

This problem is the standard introduction to Union-Find, a technique built specifically around efficiently tracking and merging groups as connections are discovered.

### Common Mistakes

- Forgetting path compression in find, which can make repeated find calls slower than necessary on a long chain of parents.
- Not decreasing the component count only when a genuine merge happens, accidentally decreasing it even when both endpoints were already in the same group.
- Forgetting to initialize every node as its own separate parent at the start.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No edges at all | Every node is its own component, the answer equals n. |
| A single edge connecting all remaining isolated nodes indirectly through a chain | Correctly reduces the component count edge by edge as the chain is processed. |
| Duplicate edges between the same two nodes | The second occurrence simply does not reduce the component count further, since the nodes are already merged. |

### Interview Tips

Mention Union-Find by name early, since interviewers often specifically want to see this technique for connectivity questions phrased directly in terms of an edge list rather than an adjacency structure.

> **Note**
> 
> If the interviewer asks **"why is path compression important here"**, think: without it, repeated find calls on a long chain of merged nodes can become slow, path compression flattens that chain so future lookups are almost instant.

### Interview Follow-up Questions

- How would you also return the size of the largest connected component?
- How would you support removing an edge, not just adding one?
- Can you solve this using depth first search instead, and how would the complexity compare?

### Pattern Connections

- Redundant Connection, which uses this exact same Union-Find technique to detect the one edge that creates a cycle.
- Graph Valid Tree, which also uses Union-Find, combined with an edge count check, to verify a graph is a valid tree.

> **Note**
> 
> Brute force: O of n plus e time, O of n plus e space. Optimized: O of n plus e time with Union-Find, O(n) space.

---

## 12. Final Summary

- **Pattern:** Union-Find, merging nodes into groups as edges are processed and tracking the remaining group count.
- **Core Idea:** start with n separate groups, and every edge that merges two different groups reduces the total group count by one.
- **Time:** O of n plus e for both, though Union-Find with path compression is effectively faster per operation.
- **Space:** O of n plus e for the adjacency list approach, O(n) for Union-Find.
- **Most Important Observation:** the number of components can be tracked incrementally from the edge list alone, no adjacency structure is required.
- **Interview Difficulty:** medium, mainly a matter of knowing and correctly implementing Union-Find.
- **One line memory trick:** start with n groups, each successful merge lowers the count by one.

---

# Practice in the code editor

## Problem

You have a graph of n nodes, labeled from 0 to n - 1. You are given an integer n and an array edges where edges[i] = [ai, bi] indicates that there is an edge between ai and bi in the graph.

Return the number of connected components in the graph.

The graph is undirected, so every edge can be travelled in both directions. A connected component is a maximal group of nodes in which every node can reach every other node of the group through edges. A node that has no edges forms a component by itself, so every node belongs to exactly one component.

Input format: The first line contains the integer n. The second line contains the integer m, the number of edges. Each of the next m lines contains two integers a and b, describing an undirected edge between nodes a and b.

Output format: Print a single integer: the number of connected components in the graph.

## Examples

**Example 1**

```
Input:  n = 5, edges = [[0,1],[1,2],[3,4]]
Output: 2
```

Nodes 0, 1 and 2 are connected through the edges 0-1 and 1-2, forming one component. Nodes 3 and 4 form a second component.
**Example 2**

```
Input:  n = 5, edges = [[0,1],[1,2],[2,3],[3,4]]
Output: 1
```

The edges form a single chain 0-1-2-3-4, so all five nodes are in one component.
**Example 3**

```
Input:  n = 6, edges = [[0,1],[2,3],[4,5]]
Output: 3
```

The three edges join the nodes into three separate pairs: {0, 1}, {2, 3} and {4, 5}.

## Constraints

- `1 <= n <= 2000`
- `1 <= edges.length <= 5000`
- `edges[i].length == 2`
- `0 <= ai <= bi < n`
- `ai != bi`
- `There are no repeated edges`

## Hints

<details><summary>Hint 1</summary>

Start with n components.

</details>

<details><summary>Hint 2</summary>

Use Union-Find: each successful union merges two components.

</details>

<details><summary>Hint 3</summary>

Or count how many DFS runs you need to visit every node.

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
3
0 1
1 2
3 4
```

Expected output:

```
2
```

