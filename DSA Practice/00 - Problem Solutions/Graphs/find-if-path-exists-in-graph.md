# Find if Path Exists in Graph

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: graph, union find, dfs, bfs · Category: Graphs

> Brute force to optimized: plain DFS/BFS from source versus Union-Find with path compression.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-if-path-exists-in-graph  
Code editor: https://algorithmxlr8.io/solve-dsa/find-if-path-exists-in-graph

## 1. Problem Statement

**Problem Summary:** Given n nodes labeled 0 to n-1, a list of undirected edges, and a source and destination node, return true if there is a valid path between source and destination.

![](../images/find-if-path-exists-in-graph/1785434448234-3824321.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n, edges, source, destination |
| Output | true if source and destination are connected |
| Goal | Union every edge's endpoints; check if source and destination end up in the same connected component |
| Constraints | Up to 2*10^5 nodes and edges |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Is there any path between two nodes in an undirected graph?" | A basic connectivity check, solvable directly via DFS/BFS, or efficiently via Union-Find (Disjoint Set Union) for repeated or large-scale connectivity queries |

---

## 3. Understand the Problem

This is a direct connectivity query: source and destination are connected exactly when they belong to the same connected component of the graph. Union-Find is a natural fit, since processing every edge as a "union" operation directly groups nodes into their connected components, and checking whether two nodes share the same "representative" (root) answers the connectivity query in nearly constant time.

> **Analogy: Checking If Two People Belong to the Same Friend Group**
> 
> Picture merging friend groups together every time two people are confirmed to know each other, then quickly checking if two specific people ended up in the exact same merged group, without needing to re-trace every individual connection each time.

![](../images/find-if-path-exists-in-graph/1785434450461-602180703.png)

*Union every edge's endpoints; source and destination are connected if they end up in the same set*

---

## 4. Understand with Examples

### Example: n=3, edges=[[0,1],[1,2],[2,0]], source=0, destination=2

Result: true (0-1-2 forms a connected triangle).

### Example: n=6, edges=[[0,1],[0,2],[3,5],[5,4],[4,3]], source=0, destination=5

Result: false (nodes 0,1,2 form one component; 3,4,5 form a separate component).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Every node starts as its own separate component (its own "parent" in a Union-Find structure).  
>   
> Observation 2: Processing every edge as a UNION operation merges the two endpoints' components together, directly building up the graph's actual connected components.  
>   
> Observation 3: After processing all edges, checking whether source and destination share the same ROOT (representative) in the Union-Find structure directly answers whether they are connected.  
>   
> Observation 4: Using path compression (flattening the tree structure during FIND operations) keeps each operation nearly constant time, even for large numbers of nodes and edges.

This leads to a straightforward Union-Find: union every edge, then check if source and destination share the same root.

---

## 6. Brute Force Solution

Perform a plain DFS or BFS starting from source, checking if destination is ever reached.

**python**

```python
def valid_path_brute(n, edges, source, destination):
    adj = [[] for _ in range(n)]
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)
    visited = [False] * n
    stack = [source]
    visited[source] = True
    while stack:
        node = stack.pop()
        if node == destination:
            return True
        for nxt in adj[node]:
            if not visited[nxt]:
                visited[nxt] = True
                stack.append(nxt)
    return False
```

**java**

```java
// Conceptually: build an adjacency list, then run a plain DFS or BFS
// starting from source, checking if destination is ever reached.
// Correct and efficient for a SINGLE query, but Union-Find is often
// preferred when many connectivity queries need to be answered
// efficiently after the graph is built once.
```

### Why the code is written this way

- A direct DFS/BFS from source correctly and efficiently answers a single connectivity query.
- For this specific problem (one single query), DFS/BFS is already efficient; Union-Find is demonstrated here since it generalizes better to scenarios with many repeated connectivity queries on the same evolving graph.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n plus edges) for a single DFS/BFS query.  
> **Space:** O(n plus edges) for the adjacency list.

**Limitation:** for a single query, DFS/BFS is already efficient; Union-Find shines when connectivity must be checked repeatedly, or built incrementally as edges are added over time.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Initialize a parent array where every node starts as its own parent. Define find(x) to follow parent pointers to the root, applying path compression along the way. Define union(a, b) to find both roots and merge them if different. Process every edge as a union operation. Finally, return true if find(source) equals find(destination).

Use Union-Find with path compression: union every edge, then check if source and destination share the same root.

---

## 9. Optimized Solution

### Dry run for n=3, edges=[[0,1],[1,2],[2,0]]

| Union processed | Effect |
|---|---|
| union(0,1) | merges components {0} and {1} |
| union(1,2) | merges {0,1} and {2} |
| union(2,0) | already in the same component, no change |
| find(0) vs find(2) | same root, connected |

**python**

```python
def valid_path(n, edges, source, destination):
    parent = list(range(n))
    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]                    # path compression
            x = parent[x]
        return x
    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb
    for a, b in edges:
        union(a, b)
    return find(source) == find(destination)
```

**java**

```java
public class Main {
    static int[] parent;

    static int find(int x) {
        while (parent[x] != x) {
            parent[x] = parent[parent[x]];                        // path compression
            x = parent[x];
        }
        return x;
    }

    static void union(int a, int b) {
        int ra = find(a), rb = find(b);
        if (ra != rb) parent[ra] = rb;
    }

    static boolean validPath(int n, int[][] edges, int source, int destination) {
        parent = new int[n];
        for (int i = 0; i < n; i++) parent[i] = i;
        for (int[] e : edges) union(e[0], e[1]);
        return find(source) == find(destination);
    }
}
```

**cpp**

```cpp
vector<int> parent;

int find(int x) {
    while (parent[x] != x) {
        parent[x] = parent[parent[x]];                              // path compression
        x = parent[x];
    }
    return x;
}

void unite(int a, int b) {
    int ra = find(a), rb = find(b);
    if (ra != rb) parent[ra] = rb;
}

bool validPath(int n, vector<vector<int>>& edges, int source, int destination) {
    parent.resize(n);
    for (int i = 0; i < n; i++) parent[i] = i;
    for (auto& e : edges) unite(e[0], e[1]);
    return find(source) == find(destination);
}
```

### Why This Works

Processing every edge as a union operation correctly and progressively merges nodes into groups that exactly reflect the graph's true connected components; once all edges are processed, two nodes belong to the same connected component if and only if they share the same root in the Union-Find structure, which find(source) and find(destination) directly check, with path compression keeping every operation close to constant time.

> **Time and Space Complexity**
> 
> **Time:** O((n plus edges) times inverse Ackermann function), effectively linear.  
> **Space:** O(n) for the parent array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Plain DFS/BFS from source | O(n plus edges) | O(n plus edges) | Correct and efficient for a single query. |
| Union-Find with path compression | O((n plus edges) times inverse Ackermann) | O(n) | Preferred for repeated or incremental connectivity queries. |

---

## 11. Key Takeaways

Find if Path Exists in Graph is the foundational Union-Find introduction problem, directly demonstrating the union-then-query pattern.

### Common Mistakes

- Forgetting path compression in find(), which can degrade Union-Find to linear time per operation in the worst case.
- Comparing parent[source] and parent[destination] directly instead of find(source) and find(destination), missing that a node's direct parent may not yet be the true root.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| source equals destination | Trivially true, a node is always connected to itself. |
| No edges at all | True only if source equals destination. |

### Interview Tips

Explicitly stating "process every edge as a union, then check if source and destination share a root" demonstrates the Union-Find pattern clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"check connectivity between two nodes, possibly with repeated queries"**, think: Union-Find (Disjoint Set Union) with path compression.

### Interview Follow-up Questions

- How would you also support UNION BY RANK or SIZE, to further optimize the tree structure and keep it balanced?

### Pattern Connections

- Number of Provinces and Accounts Merge, both classic Union-Find applications building on this same technique.

> **Complexity Summary**
> 
> Plain DFS/BFS costs O(n plus edges) for a single query; Union-Find costs effectively linear time overall and generalizes better to repeated queries.

---

## 12. Final Summary

- **Pattern:** Union-Find (Disjoint Set Union) with path compression.
- **Core Idea:** union every edge's endpoints; two nodes are connected exactly when they share the same root.
- **Time:** O(n plus edges) for DFS/BFS, effectively linear for Union-Find.
- **Space:** O(n plus edges) for DFS/BFS, O(n) for Union-Find.
- **Most Important Observation:** path compression keeps Union-Find operations nearly constant time.
- **Interview Difficulty:** a foundational, easy Union-Find introduction problem.
- **One line memory trick:** union every edge, then compare roots.

---

# Practice in the code editor

## Problem

There is a bi-directional graph with n vertices, where each vertex is labeled from 0 to n - 1 (inclusive). The edges in the graph are represented as a 2D integer array edges, where each edges[i] = [u_i, v_i] denotes a bi-directional edge between vertex u_i and vertex v_i. Every vertex pair is connected by at most one edge, and no vertex has an edge to itself.

You want to determine if there is a valid path that exists from vertex source to vertex destination.

Given edges and the integers n, source, and destination, return true if there is a valid path from source to destination, or false otherwise. A path may pass through any number of vertices. If source equals destination, the answer is true.

Input format: the first line has two integers n and m, where m is the number of edges. Each of the next m lines has two integers u and v, one edge. The last line has two integers source and destination.

Output format: print true if a path exists, otherwise print false.

## Examples

**Example 1**

```
Input:  n = 3, edges = [[0,1],[1,2],[2,0]], source = 0, destination = 2
Output: true
```

There are two paths from vertex 0 to vertex 2: 0 -> 1 -> 2 and 0 -> 2.
**Example 2**

```
Input:  n = 6, edges = [[0,1],[0,2],[3,5],[5,4],[4,3]], source = 0, destination = 5
Output: false
```

Vertices 0, 1 and 2 form one component and vertices 3, 4 and 5 form another. No edge joins them, so there is no path from 0 to 5.

## Constraints

- `1 <= n <= 2 * 10^5`
- `0 <= edges.length <= 2 * 10^5`
- `edges[i].length == 2`
- `0 <= u_i, v_i <= n - 1`
- `u_i != v_i`
- `0 <= source, destination <= n - 1`
- `There are no duplicate edges`
- `There are no self edges`

## Hints

<details><summary>Hint 1</summary>

Union every edge's two endpoints.

</details>

<details><summary>Hint 2</summary>

Use path compression in the find operation.

</details>

<details><summary>Hint 3</summary>

source and destination are connected exactly when they share the same root.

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
3 3
0 1
1 2
2 0
0 2
```

Expected output:

```
true
```

