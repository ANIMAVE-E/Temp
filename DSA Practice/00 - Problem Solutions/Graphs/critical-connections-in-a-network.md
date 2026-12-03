# Critical Connections in a Network

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: graph, dfs, bridges · Category: Graphs

> Brute force to optimized: removing each edge and checking connectivity from scratch versus a single DFS with discovery times and low-link values.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/critical-connections-in-a-network  
Code editor: https://algorithmxlr8.io/solve-dsa/critical-connections-in-a-network

## 1. Problem Statement

**Problem Summary:** Given n servers connected by undirected connections, forming a network, return all critical connections: edges (bridges) whose removal would disconnect part of the network from the rest.

![](../images/critical-connections-in-a-network/1785435712979-870975112.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n, connections (undirected edges) |
| Output | All bridges: edges whose removal disconnects the graph |
| Key Insight | A single DFS tracking discovery time and "low-link" value per node identifies every bridge in one pass |
| Constraints | Up to 10^5 servers |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Find edges whose removal disconnects the graph" | The classic bridge-finding algorithm (Tarjan's), using DFS discovery times and low-link values |

---

## 3. Understand the Problem

An edge (u, v), where v is discovered as a DFS child of u, is a bridge exactly when v's subtree has NO way to reach back to u or any of u's ancestors through some OTHER path (a "back edge"). Tracking, for every node, its DFS discovery time (disc) and the EARLIEST discovery time reachable from its subtree via back edges (low), an edge is a bridge precisely when the child's low value is STRICTLY GREATER than the parent's discovery time, meaning the child's subtree is entirely cut off from the rest of the graph if this one edge is removed.

> **Analogy: Finding Single Rope Bridges Connecting Otherwise Separate Mountain Villages**
> 
> Picture a network of mountain villages connected by paths, some of which are simple single rope bridges. A rope bridge is critical exactly when its village on the far side has absolutely NO other path back to the near side, meaning cutting that one rope bridge would truly isolate that village and everything beyond it.

![](../images/critical-connections-in-a-network/1785435715085-848949739.png)

*An edge is a bridge if the child subtree cannot reach back to or above the parent via any other path*

---

## 4. Understand with Examples

### Example: n=4, connections=[[0,1],[1,2],[2,0],[1,3]]

Result: [[1,3]] (nodes 0,1,2 form a triangle with two paths between any pair, so no edge among them is critical; but the single edge to node 3 is the only way to reach it).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Perform a DFS, assigning every node a discovery time (disc), the order it was first visited.  
>   
> Observation 2: Also track a low-link value (low) for every node: the EARLIEST discovery time reachable from that node's subtree, including via "back edges" to already-visited ancestors (not just tree edges).  
>   
> Observation 3: For a tree edge from parent u to child v, after fully exploring v's subtree, update low[u] to be at most low[v] (u can reach whatever v's subtree can reach).  
>   
> Observation 4: If low[v] is STRICTLY GREATER than disc[u], it means v's subtree has NO back edge reaching u or higher, so the edge (u, v) is the ONLY connection for that entire subtree, making it a bridge.  
>   
> Observation 5: For a "back edge" encountered (to an already-visited node that is not the immediate parent), update low[u] using the ANCESTOR's discovery time directly (not its low value), since a back edge reaches exactly that ancestor's position in the DFS tree.

This leads to a single DFS computing discovery times and low-link values, identifying every bridge via the low[child] greater than disc[parent] condition.

---

## 6. Brute Force Solution

For each edge, temporarily remove it and run a full connectivity check (DFS/BFS or Union-Find) from scratch to see if the graph becomes disconnected.

**python**

```python
def critical_connections_brute(n, connections):
    def is_connected(skip_edge):
        adj = [[] for _ in range(n)]
        for u, v in connections:
            if [u, v] == skip_edge or [v, u] == skip_edge:
                continue
            adj[u].append(v)
            adj[v].append(u)
        visited = [False] * n
        stack = [0]
        visited[0] = True
        count = 1
        while stack:
            node = stack.pop()
            for nxt in adj[node]:
                if not visited[nxt]:
                    visited[nxt] = True
                    count += 1
                    stack.append(nxt)
        return count == n
    result = []
    for edge in connections:
        if not is_connected(edge):                              # FULL traversal per edge
            result.append(edge)
    return result
```

**java**

```java
// Conceptually: for each edge, temporarily remove it and run a full
// connectivity check (DFS/BFS) from scratch to see if the graph becomes
// disconnected. Correct, but this repeats a full O(nodes plus edges)
// traversal for EVERY edge, costing O(edges times (nodes plus edges))
// overall, far slower than a single combined DFS.
```

### Why the code is written this way

- Removing each edge and checking connectivity directly implements the definition of a bridge.
- This repeats a full graph traversal for EVERY edge, costing O(edges times (nodes plus edges)) overall; a single combined DFS with low-link values identifies every bridge in one pass.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(edges times (nodes plus edges)).  
> **Space:** O(nodes plus edges) per check.

**Limitation:** a single DFS computing discovery times and low-link values identifies every bridge simultaneously, without needing a separate traversal per edge.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build an adjacency list. Maintain disc and low arrays, both initially -1 (unvisited), and a running timer. Define dfs(u, parent): assign disc[u] = low[u] = the current timer value, incrementing it. For each neighbor v of u (skipping the immediate parent, to avoid trivially treating the tree edge back to the parent as a back edge): if v is unvisited, recursively dfs(v, u), then update low[u] = min(low[u], low[v]), and if low[v] is greater than disc[u], record (u, v) as a bridge. If v is already visited (a back edge), update low[u] = min(low[u], disc[v]) directly.

Use a single DFS computing discovery times and low-link values, identifying bridges via the low[child] greater than disc[parent] condition.

---

## 9. Optimized Solution

### Dry run for n=4, connections=[[0,1],[1,2],[2,0],[1,3]]

| Node visited | disc, low | Bridge check |
|---|---|---|
| 0 | disc=0, low=0 |  |
| 1 (child of 0) | disc=1, low=1 |  |
| 2 (child of 1) | disc=2, low=2, then back edge to 0 updates low=0 | edge (1,2): low[2]=0 not > disc[1]=1, not a bridge |
| 3 (child of 1) | disc=3, low=3, no back edges | edge (1,3): low[3]=3 > disc[1]=1, BRIDGE |

**python**

```python
def critical_connections(n, connections):
    adj = [[] for _ in range(n)]
    for u, v in connections:
        adj[u].append(v)
        adj[v].append(u)
    disc = [-1] * n
    low = [-1] * n
    bridges = []
    timer = [0]
    def dfs(u, parent):
        disc[u] = low[u] = timer[0]
        timer[0] += 1
        for v in adj[u]:
            if v == parent:
                continue                                          # skip the trivial parent edge
            if disc[v] == -1:
                dfs(v, u)
                low[u] = min(low[u], low[v])
                if low[v] > disc[u]:
                    bridges.append([u, v])                            # a BRIDGE found
            else:
                low[u] = min(low[u], disc[v])                        # back edge
    for i in range(n):
        if disc[i] == -1:
            dfs(i, -1)
    return bridges
```

**java**

```java
// Conceptually identical to Python: build an adjacency list, then run a
// single DFS tracking disc[] and low[] arrays and a global timer,
// identifying bridges wherever low[child] > disc[parent], skipping the
// trivial edge directly back to the immediate parent.
```

### Why This Works

The low-link value of a node correctly represents the earliest (smallest discovery time) node reachable from its entire subtree, whether directly or via any back edge; if a child's low value is STRICTLY GREATER than its parent's own discovery time, it proves the child's subtree has absolutely no alternate way back to the parent or anything above it, meaning the single tree edge connecting them is the ONLY path, making it a bridge; skipping the trivial edge directly back to the immediate parent avoids incorrectly treating that necessary tree edge itself as a false "back edge".

> **Time and Space Complexity**
> 
> **Time:** O(nodes plus edges), a single DFS.  
> **Space:** O(nodes plus edges) for the adjacency list and disc/low arrays.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Remove each edge, check connectivity from scratch | O(edges times (nodes plus edges)) | O(nodes plus edges) per check | Correct, but far slower. |
| Single DFS with discovery times and low-link values | O(nodes plus edges) | O(nodes plus edges) | The expected, efficient solution (Tarjan's bridge algorithm). |

---

## 11. Key Takeaways

Critical Connections in a Network is the classic bridge-finding problem (Tarjan's algorithm), a cornerstone technique in network reliability analysis.

### Common Mistakes

- Forgetting to skip the trivial edge directly back to the immediate parent, incorrectly treating it as a back edge and corrupting the low-link computation.
- Updating low[u] using low[v] instead of disc[v] for an actual back edge (the two updates use different source values and are easy to confuse).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A tree (no cycles at all) | Every single edge is a bridge. |
| A graph with no bridges (every edge lies on some cycle) | Returns an empty list. |

### Interview Tips

Explicitly stating "low[child] greater than disc[parent] means the subtree has no way back, making that edge a bridge" is the precise condition to communicate clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find edges whose removal disconnects the graph"**, think: Tarjan's bridge-finding algorithm using DFS discovery times and low-link values.

### Interview Follow-up Questions

- How would you adapt this same technique to find ARTICULATION POINTS (critical nodes) instead of critical edges?

### Pattern Connections

- Articulation points and strongly connected components (Tarjan's SCC algorithm), both closely related low-link-value techniques.

> **Complexity Summary**
> 
> The per-edge removal brute force costs O(edges times (nodes plus edges)); the single-DFS approach costs O(nodes plus edges), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** Tarjan's bridge-finding algorithm, using DFS discovery times and low-link values.
- **Core Idea:** an edge is a bridge exactly when the child's low-link value is strictly greater than the parent's discovery time.
- **Time:** O(edges times (nodes plus edges)) for the brute force, O(nodes plus edges) for the single-DFS approach.
- **Space:** O(nodes plus edges) for both.
- **Most Important Observation:** skip the trivial edge back to the immediate parent when checking for back edges.
- **Interview Difficulty:** a hard, classic graph theory algorithm problem.
- **One line memory trick:** low[child] greater than disc[parent] means a bridge.

---

# Practice in the code editor

## Problem

There are n servers numbered from 0 to n - 1 connected by undirected server to server connections forming a network where connections[i] = [ai, bi] represents a connection between servers ai and bi. Any server can reach other servers directly or indirectly through the network.

A critical connection is a connection that, if removed, will make some servers unable to reach some other server.

Return all critical connections in the network.

In graph terms these are the bridges of the graph. A connection that lies on a cycle is never critical, because the rest of the cycle still links its two servers. If the network has no critical connection, the answer is empty.

LeetCode accepts the connections in any order. This judge prints them in the order a depth first search started at server 0 finds them (Tarjan's bridge finding algorithm), with each connection written as the server reached first followed by the other server.

Input format: the first line contains two integers n and m, the number of servers and the number of connections. Each of the next m lines contains two integers a b describing one connection.

Output format: print each critical connection on its own line as two server numbers separated by a space.

## Examples

**Example 1**

```
Input:  n = 4, connections = [[0,1],[1,2],[2,0],[1,3]]
Output: [[1,3]]
```

Servers 0, 1 and 2 form a triangle, so removing any one of those three connections still leaves the other two as a path. Removing [1,3] disconnects server 3 from everyone else, so it is the only critical connection.

## Constraints

- `2 <= n <= 10^5`
- `n - 1 <= connections.length <= 10^5`
- `0 <= ai, bi <= n - 1`
- `ai != bi`
- `There are no repeated connections.`

## Hints

<details><summary>Hint 1</summary>

Run a single DFS tracking discovery time and low-link value per node.

</details>

<details><summary>Hint 2</summary>

Skip the trivial edge directly back to the immediate parent.

</details>

<details><summary>Hint 3</summary>

An edge (parent, child) is a bridge when low[child] > disc[parent].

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
4 4
0 1
1 2
2 0
1 3
```

Expected output:

```
1 3
```

