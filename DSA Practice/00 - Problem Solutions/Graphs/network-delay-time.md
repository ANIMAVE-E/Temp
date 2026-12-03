# Network Delay Time

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: graph, shortest path, dijkstra · Category: Graphs

> Brute force to optimized: Bellman-Ford relaxing every edge repeatedly versus Dijkstra's greedy nearest-node algorithm.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/network-delay-time  
Code editor: https://algorithmxlr8.io/solve-dsa/network-delay-time

## 1. Problem Statement

**Problem Summary:** Given n nodes and a list of directed, weighted edges times = [source, target, weight] (travel time), and a starting node k, return the time it takes for a signal starting at k to reach ALL nodes, or -1 if some node is unreachable.

![](../images/network-delay-time/1785435328045-806366128.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | times (weighted directed edges), n, k |
| Output | The maximum shortest travel time to any node, or -1 if unreachable |
| Key Insight | This is a single-source shortest path problem; the answer is the MAXIMUM shortest distance across all nodes |
| Constraints | Up to 100 nodes, non-negative weights |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Weighted edges, single source, find shortest time to reach every node" | A classic single-source shortest path problem, solved efficiently with Dijkstra's algorithm since all weights are non-negative |

---

## 3. Understand the Problem

This is directly Dijkstra's shortest path algorithm from a single source node k. Compute the shortest distance from k to every other node; if any node remains unreachable (infinite distance), return -1. Otherwise, the answer is the MAXIMUM of these shortest distances, since the signal only "fully" reaches all nodes once even the FARTHEST one receives it.

> **Analogy: How Long Until a Message Reaches the Last Person in a Relay Network**
> 
> Picture a message broadcast from one person through a network of relays with varying transmission delays. The time until EVERYONE has received the message is determined by whoever is slowest to receive it, the person with the LONGEST shortest-path delay from the original sender.

![](../images/network-delay-time/1785435330541-31854133.png)

*Dijkstra's algorithm computes shortest distances from k; the answer is the maximum across all nodes*

---

## 4. Understand with Examples

### Example: times=[[2,1,1],[2,3,1],[3,4,1]], n=4, k=2

Result: 2 (node 2 reaches 1 and 3 in 1 minute, then 3 reaches 4 in 1 more minute, total 2).

### Example: times=[[1,2,1]], n=2, k=1

Result: 1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Initialize the distance to the source k as 0, and every other node as infinity (unknown/unreached).  
>   
> Observation 2: Repeatedly select the UNVISITED node with the smallest currently known distance (this greedy choice is always safe since all weights are non-negative), mark it visited, and RELAX all of its outgoing edges (update a neighbor's distance if reaching it through the current node is shorter than previously known).  
>   
> Observation 3: Repeating this process n times (once per node) correctly finalizes every node's true shortest distance from k.  
>   
> Observation 4: After the algorithm completes, if any node's distance remains infinity, it is unreachable, return -1; otherwise, the answer is the MAXIMUM distance found across all nodes.

This leads to running Dijkstra's algorithm from k, then taking the maximum of the resulting shortest distances.

---

## 6. Brute Force Solution

Use the Bellman-Ford algorithm instead: relax every single edge, repeated n-1 times, gradually converging to the correct shortest distances (works even with negative weights, though not needed here).

**python**

```python
def network_delay_time_bellman_ford(times, n, k):
    dist = [float('inf')] * (n + 1)
    dist[k] = 0
    for _ in range(n - 1):
        for u, v, w in times:                                # relax EVERY edge, repeated n-1 times
            if dist[u] + w < dist[v]:
                dist[v] = dist[u] + w
    max_dist = max(dist[1:n+1])
    return max_dist if max_dist != float('inf') else -1
```

**java**

```java
// Conceptually: relax every edge in the times list, repeated n-1 times,
// gradually converging to correct shortest distances (Bellman-Ford).
// Correct, and handles negative weights (not needed here), but costs
// O(n times edges), slower than Dijkstra's algorithm for graphs with
// only non-negative weights like this one.
```

### Why the code is written this way

- Relaxing every edge repeatedly correctly converges to shortest distances, working even with negative weights.
- This costs O(n times edges), more than needed since all weights here are guaranteed non-negative; Dijkstra's algorithm exploits this guarantee for better efficiency.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n times edges) for Bellman-Ford.  
> **Space:** O(n) for the distance array.

**Limitation:** Dijkstra's algorithm, exploiting the non-negative weight guarantee, achieves better time complexity using a greedy nearest-node selection strategy.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build an adjacency list from times. Initialize dist[k] = 0, all other distances to infinity, and a visited array all false. Repeat n times: find the UNVISITED node with the smallest current distance; if none remains reachable, stop early. Mark it visited, then relax every outgoing edge from it (updating a neighbor's distance if a shorter path is found through the current node). After the loop, if any node's distance is still infinity, return -1; otherwise return the maximum distance found.

Use Dijkstra's algorithm: repeatedly expand the closest unvisited node, relaxing its outgoing edges.

---

## 9. Optimized Solution

### Dry run for times=[[2,1,1],[2,3,1],[3,4,1]], n=4, k=2

| Step | Action |
|---|---|
| dist[2]=0 | starting node |
| Expand 2 | relax edges to 1 (dist=1) and 3 (dist=1) |
| Expand 1 or 3 (tie, dist=1) | expand 3, relax edge to 4 (dist=2) |
| Expand remaining nodes | no further improvements; max distance is 2 |

**python**

```python
def network_delay_time(times, n, k):
    adj = [[] for _ in range(n + 1)]
    for u, v, w in times:
        adj[u].append((v, w))
    dist = [float('inf')] * (n + 1)
    dist[k] = 0
    visited = [False] * (n + 1)
    for _ in range(n):
        u = -1
        for j in range(1, n + 1):
            if not visited[j] and (u == -1 or dist[j] < dist[u]):    # closest unvisited node
                u = j
        if u == -1 or dist[u] == float('inf'):
            break
        visited[u] = True
        for v, w in adj[u]:
            if dist[u] + w < dist[v]:
                dist[v] = dist[u] + w                                  # relax the edge
    max_dist = max(dist[1:n+1])
    return max_dist if max_dist != float('inf') else -1
```

**java**

```java
public class Main {
    static int networkDelayTime(int[][] times, int n, int k) {
        List<List<int[]>> adj = new ArrayList<>();
        for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
        for (int[] t : times) adj.get(t[0]).add(new int[]{t[1], t[2]});
        int[] dist = new int[n + 1];
        Arrays.fill(dist, Integer.MAX_VALUE);
        dist[k] = 0;
        boolean[] visited = new boolean[n + 1];
        for (int i = 0; i < n; i++) {
            int u = -1;
            for (int j = 1; j <= n; j++) {
                if (!visited[j] && (u == -1 || dist[j] < dist[u])) u = j;       // closest unvisited node
            }
            if (u == -1 || dist[u] == Integer.MAX_VALUE) break;
            visited[u] = true;
            for (int[] edge : adj.get(u)) {
                if (dist[u] + edge[1] < dist[edge[0]]) dist[edge[0]] = dist[u] + edge[1];  // relax
            }
        }
        int maxDist = 0;
        for (int i = 1; i <= n; i++) {
            if (dist[i] == Integer.MAX_VALUE) return -1;
            maxDist = Math.max(maxDist, dist[i]);
        }
        return maxDist;
    }
}
```

**cpp**

```cpp
int networkDelayTime(vector<vector<int>>& times, int n, int k) {
    vector<vector<pair<int,int>>> adj(n + 1);
    for (auto& t : times) adj[t[0]].push_back({t[1], t[2]});
    vector<int> dist(n + 1, INT_MAX);
    dist[k] = 0;
    vector<bool> visited(n + 1, false);
    for (int i = 0; i < n; i++) {
        int u = -1;
        for (int j = 1; j <= n; j++) {
            if (!visited[j] && (u == -1 || dist[j] < dist[u])) u = j;             // closest unvisited node
        }
        if (u == -1 || dist[u] == INT_MAX) break;
        visited[u] = true;
        for (auto& [v, w] : adj[u]) {
            if (dist[u] + w < dist[v]) dist[v] = dist[u] + w;                       // relax
        }
    }
    int maxDist = 0;
    for (int i = 1; i <= n; i++) {
        if (dist[i] == INT_MAX) return -1;
        maxDist = max(maxDist, dist[i]);
    }
    return maxDist;
}
```

### Why This Works

Since all edge weights are non-negative, greedily always expanding the currently closest unvisited node guarantees that once a node is marked visited, its recorded distance is ALREADY its true shortest distance (a later, longer path could never improve upon it, since all weights only add non-negative amounts); relaxing every outgoing edge from each expanded node correctly propagates improvements to its neighbors, and after all reachable nodes are processed, the maximum distance found is exactly when the "slowest" node finally receives the signal.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) with this simple array-based implementation (improvable to O((n plus edges) log n) with a priority queue).  
> **Space:** O(n plus edges) for the adjacency list.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Bellman-Ford, relax every edge repeatedly | O(n times edges) | O(n) | Correct, handles negative weights, but slower here. |
| Dijkstra's algorithm | O(n squared), or O((n plus edges) log n) with a heap | O(n plus edges) | The expected, efficient solution given non-negative weights. |

---

## 11. Key Takeaways

Network Delay Time is a direct, practical application of single-source shortest path algorithms, specifically highlighting when Dijkstra's greedy approach is valid (non-negative weights).

### Common Mistakes

- Using Dijkstra's algorithm on a graph with NEGATIVE weights, where its greedy assumption breaks down (Bellman-Ford would be required instead).
- Forgetting to take the MAXIMUM of the final distances, instead mistakenly summing them or returning some other combination.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Some node is completely unreachable from k | Returns -1. |
| n = 1 (only the source node itself) | Returns 0, since the signal is already at its only node. |

### Interview Tips

Explicitly stating "this is single-source shortest path with non-negative weights, so Dijkstra's algorithm applies" demonstrates recognizing exactly which shortest-path algorithm fits the given constraints.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"shortest time for a signal to reach all nodes, non-negative weighted edges"**, think: Dijkstra's algorithm, then take the maximum shortest distance.

### Interview Follow-up Questions

- How would you implement this more efficiently using a min-heap (priority queue) instead of a simple linear scan to find the closest unvisited node?

### Pattern Connections

- Cheapest Flights Within K Stops and Path with Maximum Probability, other classic weighted shortest-path graph problems.

> **Complexity Summary**
> 
> Bellman-Ford costs O(n times edges); Dijkstra's algorithm costs O(n squared) with a simple array (or O((n plus edges) log n) with a heap), the standard efficient solution for non-negative weights.

---

## 12. Final Summary

- **Pattern:** single-source shortest path via Dijkstra's algorithm.
- **Core Idea:** greedily expand the closest unvisited node, relaxing its outgoing edges; the answer is the maximum shortest distance across all nodes.
- **Time:** O(n times edges) for Bellman-Ford, O(n squared) (or better with a heap) for Dijkstra's algorithm.
- **Space:** O(n) for both.
- **Most Important Observation:** Dijkstra's greedy nearest-node strategy is valid ONLY because all weights are non-negative.
- **Interview Difficulty:** a very frequently asked, foundational medium-level weighted shortest-path problem.
- **One line memory trick:** Dijkstra from k, then take the max distance.

---

# Practice in the code editor

## Problem

You are given a network of n nodes, labeled from 1 to n. You are also given times, a list of travel times as directed edges times[i] = (ui, vi, wi), where ui is the source node, vi is the target node, and wi is the time it takes for a signal to travel from source to target.

We will send a signal from a given node k. Return the minimum time it takes for all the n nodes to receive the signal. If it is impossible for all the n nodes to receive the signal, return -1.

The signal leaves node k at time 0 and travels along every outgoing edge at the same time, so each node first receives it after the length of the shortest path from k to that node. The answer is the largest of these shortest path lengths over all n nodes; node k itself receives the signal at time 0. Edges are one-way: an edge from u to v does not let the signal travel from v to u. If some node cannot be reached from k at all, the answer is -1.

Input format: The first line contains three integers n, m and k, where m is the number of edges in times. Each of the next m lines contains three integers u v w, describing a directed edge from u to v with travel time w.

Output format: Print a single integer: the time at which the last node receives the signal, or -1 if some node never receives it.

## Examples

**Example 1**

```
Input:  times = [[2,1,1],[2,3,1],[3,4,1]], n = 4, k = 2
Output: 2
```

The signal starts at node 2 at time 0. Nodes 1 and 3 receive it at time 1. Node 4 receives it at time 2 through node 3. The last node is reached at time 2.
**Example 2**

```
Input:  times = [[1,2,1]], n = 2, k = 1
Output: 1
```

The signal travels from node 1 to node 2 along the only edge, arriving at time 1.

## Constraints

- `1 <= k <= n <= 100`
- `1 <= times.length <= 6000`
- `times[i].length == 3`
- `1 <= ui, vi <= n`
- `ui != vi`
- `0 <= wi <= 100`
- `All the pairs (ui, vi) are unique (i.e., no multiple edges)`

## Hints

<details><summary>Hint 1</summary>

This is single-source shortest path with non-negative weights.

</details>

<details><summary>Hint 2</summary>

Use Dijkstra's algorithm: repeatedly expand the closest unvisited node.

</details>

<details><summary>Hint 3</summary>

The answer is the maximum shortest distance across all nodes, or -1 if any is unreachable.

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
4 3 2
2 1 1
2 3 1
3 4 1
```

Expected output:

```
2
```

