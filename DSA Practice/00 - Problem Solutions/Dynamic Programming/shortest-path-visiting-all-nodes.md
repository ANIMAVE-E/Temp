# Shortest Path Visiting All Nodes

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: dynamic programming, bitmask, bfs, graph · Category: Dynamic Programming

> Brute force to optimized: DFS over every walk order directly versus a multi-source BFS over (node, bitmask) states.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/shortest-path-visiting-all-nodes  
Code editor: https://algorithmxlr8.io/solve-dsa/shortest-path-visiting-all-nodes

## 1. Problem Statement

**Problem Summary:** Given an undirected, connected graph of n nodes (n at most 12) as an adjacency list, return the length of the shortest possible walk (edges traversed, revisiting nodes and edges is allowed) that visits every node at least once, starting from any node.

![](../images/shortest-path-visiting-all-nodes/1785434049449-260664151.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | graph as an adjacency list |
| Output | Shortest walk length (edge count) visiting every node at least once |
| Key Insight | Since n is at most 12, the SET of nodes visited so far can be represented as a bitmask, turning the state space into (current node, bitmask) |
| Constraints | n <= 12, graph is connected |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Visit every node, small n (at most 12)" | A classic bitmask DP / BFS-over-states signal: the small n allows representing "which nodes have been visited" as a single integer bitmask |
| "Shortest walk length" | BFS over an expanded state space (current node, visited bitmask) finds the shortest number of steps to reach ANY state with the full bitmask |

---

## 3. Understand the Problem

Since revisiting nodes is allowed, this is NOT a simple shortest Hamiltonian path problem; instead, think of it as a BFS not just over individual nodes, but over PAIRS (current node, set of nodes visited so far). Since n is at most 12, this visited set fits neatly into a bitmask (an integer with n bits). A standard multi-source BFS over this expanded state space (starting simultaneously from every single node, each with only itself marked visited) finds the shortest number of steps to reach ANY state where the bitmask has all n bits set.

> **Analogy: A Delivery Route That May Backtrack, Tracked by Location Plus a Checklist**
> 
> Picture a delivery driver who may revisit streets, needing to visit every neighborhood at least once, tracked not just by CURRENT location but by a checklist of neighborhoods already visited. Exploring level by level (BFS) over (location, checklist) pairs, starting from every possible starting location simultaneously, finds the fewest steps needed for the checklist to become fully complete.

![](../images/shortest-path-visiting-all-nodes/1785434051533-680303154.png)

*Represent the visited set as a bitmask; BFS over (current node, bitmask) state pairs*

---

## 4. Understand with Examples

### Example: graph = [[1,2,3],[0],[0],[0]] (a star graph, node 0 connected to 1, 2, 3)

Result: 4 (a walk like 1-0-2-0-3 visits all four nodes in 4 edges).

### Example: graph = [[1],[0,2,4],[1,3,4],[2],[1,2]]

Result: 4.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Since revisiting nodes is allowed, the problem is really about the fewest STEPS to reach a point where every node has been touched at least once, not about finding a simple path.  
>   
> Observation 2: Representing "which nodes have been visited so far" as a bitmask (since n is at most 12, fitting comfortably in an integer) allows the SAME (node, visited-set) combination to be recognized and never reprocessed, avoiding infinite revisiting loops.  
>   
> Observation 3: Starting a BFS SIMULTANEOUSLY from every node (each starting with only itself marked visited in its bitmask) correctly considers every possible starting point without needing n separate BFS runs.  
>   
> Observation 4: The BFS explores neighbors normally, but each move updates the CURRENT node and OR's the destination bit into the current bitmask; the first time any state's bitmask becomes the FULL mask (all n bits set), that state's BFS depth is the answer, since BFS guarantees the first time a state is reached is via the shortest possible number of steps.

This leads to a multi-source BFS over (node, bitmask) states, returning the depth at which any state first reaches the full bitmask.

---

## 6. Brute Force Solution

Recursively (via DFS/backtracking) try every possible walk order directly, tracking the set of visited nodes as the walk extends, without recognizing and reusing already-explored (node, visited-set) states.

**python**

```python
# Conceptually: recursively try extending a walk one node at a time from
# the current node, tracking the growing set of visited nodes, and
# recording the walk length whenever all nodes become visited, taking the
# minimum over every possible starting node and walk order. Correct, but
# without recognizing that many different walks can reach the exact SAME
# (current node, visited set) combination, this revisits the same states
# repeatedly, an exponential blow-up.
```

**java**

```java
// Conceptually: recursively try every possible walk order via DFS,
// tracking the growing visited set, without recognizing that many
// different walks reach the exact SAME (node, visited set) combination.
// Correct, but exponential due to massive redundant re-exploration.
```

### Why the code is written this way

- Trying every walk order directly via DFS implements the definition literally.
- This revisits the SAME (node, visited set) combination via many different walk orders repeatedly, without ever recognizing this redundancy, costing exponential time; treating (node, bitmask) as a single BFS state avoids ever re-exploring the same combination twice.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential, revisiting the same (node, visited set) combinations across many different walk orders.  
> **Space:** O(walk length) recursion depth.

**Limitation:** BFS over (node, bitmask) states, marking each combination visited exactly once, guarantees every distinct state is explored at most once, in increasing order of walk length.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Initialize a BFS queue with EVERY node as a starting state: (node i, bitmask with only bit i set, distance 0), marking each as visited immediately. Process the queue in standard BFS order: for the current (node, mask, dist), if mask already equals the full bitmask (all n bits set), return dist immediately (BFS guarantees this is the shortest such distance). Otherwise, for every neighbor of the current node, compute the new bitmask (OR-ing in the neighbor's bit); if this exact (neighbor, new mask) combination has not been visited before, mark it visited and enqueue it with distance dist+1.

Use a multi-source BFS over (node, bitmask) states, returning the depth at which any state first reaches the full bitmask.

---

## 9. Optimized Solution

### Dry run intuition for the star graph [[1,2,3],[0],[0],[0]]

| BFS depth | Example state reached |
|---|---|
| 0 | starting at node 1, mask={1} (bit 1 set) |
| 1 | move to node 0, mask={0,1} |
| 2 | move to node 2, mask={0,1,2} |
| 3 | move to node 0, mask still {0,1,2} |
| 4 | move to node 3, mask={0,1,2,3}, the FULL mask, answer is 4 |

**python**

```python
from collections import deque

def shortest_path_length(graph):
    n = len(graph)
    full = (1 << n) - 1
    queue = deque()
    visited = set()
    for i in range(n):
        queue.append((i, 1 << i, 0))                          # start simultaneously from EVERY node
        visited.add((i, 1 << i))
    while queue:
        node, mask, dist = queue.popleft()
        if mask == full:
            return dist                                          # first time full mask is reached
        for nxt in graph[node]:
            next_mask = mask | (1 << nxt)
            if (nxt, next_mask) not in visited:
                visited.add((nxt, next_mask))
                queue.append((nxt, next_mask, dist + 1))
    return -1
```

**java**

```java
import java.util.*;

public class Main {
    static int shortestPathLength(List<List<Integer>> graph) {
        int n = graph.size();
        int full = (1 << n) - 1;
        Queue<int[]> queue = new LinkedList<>();
        Set<Long> visited = new HashSet<>();
        for (int i = 0; i < n; i++) {
            queue.add(new int[]{i, 1 << i, 0});                      // start simultaneously from EVERY node
            visited.add((long) i * 5000 + (1 << i));
        }
        while (!queue.isEmpty()) {
            int[] cur = queue.poll();
            int node = cur[0], mask = cur[1], dist = cur[2];
            if (mask == full) return dist;                             // first time full mask is reached
            for (int nxt : graph.get(node)) {
                int nextMask = mask | (1 << nxt);
                long key = (long) nxt * 5000 + nextMask;
                if (!visited.contains(key)) {
                    visited.add(key);
                    queue.add(new int[]{nxt, nextMask, dist + 1});
                }
            }
        }
        return -1;
    }
}
```

**cpp**

```cpp
int shortestPathLength(vector<vector<int>>& graph) {
    int n = graph.size();
    int full = (1 << n) - 1;
    queue<tuple<int,int,int>> q;
    set<pair<int,int>> visited;
    for (int i = 0; i < n; i++) {
        q.push({i, 1 << i, 0});                                       // start simultaneously from EVERY node
        visited.insert({i, 1 << i});
    }
    while (!q.empty()) {
        auto [node, mask, dist] = q.front(); q.pop();
        if (mask == full) return dist;                                  // first time full mask is reached
        for (int nxt : graph[node]) {
            int nextMask = mask | (1 << nxt);
            if (!visited.count({nxt, nextMask})) {
                visited.insert({nxt, nextMask});
                q.push({nxt, nextMask, dist + 1});
            }
        }
    }
    return -1;
}
```

### Why This Works

Treating (current node, visited bitmask) as a single unified BFS state correctly captures everything relevant to future decisions (revisiting the SAME combination via a longer path can never help, since BFS already reaches it via the shortest possible route the first time); starting simultaneously from every node correctly considers every possible starting point without redundant separate BFS runs, and the first time any state's bitmask becomes the full mask, BFS guarantees that depth is the minimum possible walk length.

> **Time and Space Complexity**
> 
> **Time:** O(n squared times 2 raised to n), the total number of (node, bitmask) states times edges per node.  
> **Space:** O(n times 2 raised to n) for the visited set and queue.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| DFS over every walk order directly | Exponential, with massive redundant re-exploration | O(walk length) recursion depth | Correct, but far too slow. |
| BFS over (node, bitmask) states | O(n squared times 2^n) | O(n times 2^n) | The expected, efficient solution given the small n <= 12 constraint. |

---

## 11. Key Takeaways

Shortest Path Visiting All Nodes is a classic bitmask-state BFS problem: the small n (at most 12) is the tell that a visited-set bitmask should become part of the search state itself.

### Common Mistakes

- Forgetting to start the BFS simultaneously from EVERY node (a multi-source BFS), instead running n separate BFS searches unnecessarily.
- Not recognizing (node, bitmask) as a SINGLE combined state, causing the same combination to be explored repeatedly via different walk histories.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single node graph (n=1) | The answer is 0, already fully "visited" with no edges needed. |
| A graph where one node connects to all others (a star) | The optimal walk alternates back through the central node. |

### Interview Tips

Explicitly stating "the small n signals a bitmask should be part of the search state" is the key recognition that unlocks this entire class of problems.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"visit every node, small n (at most around 20)"**, think: bitmask represents the visited set, becoming part of the BFS or DP state itself.

### Interview Follow-up Questions

- How would you adapt this to a WEIGHTED graph, where edges have varying costs (using Dijkstra over the same expanded state space instead of plain BFS)?

### Pattern Connections

- Traveling Salesman Problem (bitmask DP) and Partition to K Equal Sum Subsets, other classic small-n bitmask-state problems.

> **Complexity Summary**
> 
> The naive DFS-over-every-walk-order approach is exponential with massive redundant re-exploration; the bitmask-state BFS costs O(n squared times 2^n), the standard efficient solution for this constraint size.

---

## 12. Final Summary

- **Pattern:** multi-source BFS over an expanded (node, visited-bitmask) state space.
- **Core Idea:** the small n (at most 12) allows the visited set to be represented as a bitmask, becoming part of the search state to avoid redundant re-exploration.
- **Time:** exponential with redundant re-exploration for the naive DFS, O(n squared times 2^n) for the bitmask BFS.
- **Space:** O(walk length) recursion depth for the naive DFS, O(n times 2^n) for the bitmask BFS.
- **Most Important Observation:** (current node, visited bitmask) together form a single, reusable BFS state.
- **Interview Difficulty:** a hard bitmask-state search problem, a very recognizable pattern once spotted.
- **One line memory trick:** bitmask the visited set, then BFS over (node, mask) pairs.

---

# Practice in the code editor

## Problem

You have an undirected, connected graph of n nodes labeled from 0 to n - 1. You are given an array graph where graph[i] is a list of all the nodes connected with node i by an edge.

Return the length of the shortest path that visits every node. You may start and stop at any node, you may revisit nodes multiple times, and you may reuse edges.

The length of a path is the number of edges it walks along, counting an edge again every time it is reused. A single node graph needs no edges, so its answer is 0.

Input format: The first line contains an integer n. Each of the next n lines describes one node in order 0 to n - 1: the line for node i starts with the number of neighbours of node i, followed by those neighbours separated by spaces.

Output format: Print a single integer, the length of the shortest path that visits every node.

## Examples

**Example 1**

```
Input:  graph = [[1,2,3],[0],[0],[0]]
Output: 4
```

Node 0 is connected to 1, 2 and 3, which are leaves. One possible shortest path is [1,0,2,0,3], which uses 4 edges and visits all four nodes.

## Constraints

- `n == graph.length`
- `1 <= n <= 12`
- `0 <= graph[i].length < n`
- `graph[i] does not contain i`
- `If graph[a] contains b, then graph[b] contains a`
- `The input graph is always connected`

## Hints

<details><summary>Hint 1</summary>

Represent the visited set as a bitmask (n is at most 12).

</details>

<details><summary>Hint 2</summary>

Use BFS over (current node, bitmask) states, starting simultaneously from every node.

</details>

<details><summary>Hint 3</summary>

The first state to reach the full bitmask gives the shortest walk length.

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
4
3 1 2 3
1 0
1 0
1 0
```

Expected output:

```
4
```

