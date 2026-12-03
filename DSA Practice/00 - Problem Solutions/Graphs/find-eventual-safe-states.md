# Find Eventual Safe States

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: graphs, topological sort, dfs, cycle detection · Category: Graphs

> Brute force to optimized: a fresh cycle search from every node versus one topological sort on the reversed graph.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-eventual-safe-states  
Code editor: https://algorithmxlr8.io/solve-dsa/find-eventual-safe-states

## 1. Problem Statement

**Problem Summary:** In a directed graph, return in ascending order every node from which every path eventually stops at a terminal node, that is, every node that cannot reach a cycle.

| Aspect | Detail |
|---|---|
| Input | A directed graph as an adjacency list graph with n nodes (self-loops allowed) |
| Output | The sorted list of safe nodes |
| Key Insight | Safe means no reachable cycle; peel nodes whose remaining outgoing edges all lead to already safe nodes, starting from the terminals |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Every possible path leads to a terminal node" | No reachable cycle, a topological sort or cycle detection question |
| Directed graph with self-loops allowed | Cycle detection must handle edges u -> u |
| Answer sorted ascending | Mark safe nodes in an array and collect them in index order |

---

## 3. Understand the Problem

A path that never ends must, in a finite graph, eventually repeat a node, so it walks around a cycle. Therefore a node is safe exactly when no cycle is reachable from it. Terminal nodes are obviously safe. A node whose outgoing edges all point to safe nodes is safe too, because any path from it steps into a safe node. Nodes on a cycle, or that can reach one, never satisfy that rule.

> **Analogy: Escape Routes in a Building**
> 
> Exits are terminal rooms. A room is safe if every door you could take leads, sooner or later, to an exit. Start from the exits and walk backwards: a room becomes safe once every one of its doors has been confirmed to lead to safe rooms. Rooms caught in a loop of corridors never get confirmed.

---

## 4. Understand with Examples

### Example: graph = [[1,2],[2,3],[5],[0],[5],[],[]]

Terminals 5 and 6 are safe. Nodes 2 and 4 only point to 5, so they are safe. Nodes 0, 1 and 3 sit on the cycle 0 -> 1 -> 3 -> 0. Answer [2,4,5,6].

### Example: graph = [[1,2,3,4],[1,2],[3,4],[0,4],[]]

Only node 4 is terminal. Node 1 loops to itself and 0, 2, 3 form a cycle, so the answer is [4].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A node is safe if and only if it cannot reach any cycle.  
>   
> Observation 2: A node is safe if and only if all its outgoing edges go to safe nodes, with terminals as the base case.  
>   
> Observation 3: Reversing the edges lets us propagate safety from the terminals backwards to their predecessors.

Kahn's algorithm on the reversed graph, using the original out-degrees, finds every safe node in O(n + e).

---

## 6. Brute Force Solution

For every node separately, run a DFS that tracks the nodes on the current path. If the search ever steps onto a node that is already on the path, a cycle is reachable and the start node is unsafe. Otherwise it is safe.

**python**

```python
def eventual_safe_nodes(graph):
    n = len(graph)

    def reaches_cycle(u, on_path, done):
        if u in on_path:
            return True
        if u in done:
            return False
        on_path.add(u)
        for v in graph[u]:
            if reaches_cycle(v, on_path, done):
                return True
        on_path.remove(u)
        done.add(u)
        return False

    return [u for u in range(n) if not reaches_cycle(u, set(), set())]
```

**java**

```java
import java.util.*;

class Solution {
    private int[][] g;

    private boolean reachesCycle(int u, boolean[] onPath, boolean[] done) {
        if (onPath[u]) return true;
        if (done[u]) return false;
        onPath[u] = true;
        for (int v : g[u]) {
            if (reachesCycle(v, onPath, done)) return true;
        }
        onPath[u] = false;
        done[u] = true;
        return false;
    }

    public List<Integer> eventualSafeNodes(int[][] graph) {
        g = graph;
        int n = graph.length;
        List<Integer> res = new ArrayList<>();
        for (int u = 0; u < n; u++) {
            if (!reachesCycle(u, new boolean[n], new boolean[n])) res.add(u);
        }
        return res;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    bool reachesCycle(vector<vector<int>>& graph, int u, vector<bool>& onPath, vector<bool>& done) {
        if (onPath[u]) return true;
        if (done[u]) return false;
        onPath[u] = true;
        for (int v : graph[u]) {
            if (reachesCycle(graph, v, onPath, done)) return true;
        }
        onPath[u] = false;
        done[u] = true;
        return false;
    }

public:
    vector<int> eventualSafeNodes(vector<vector<int>>& graph) {
        int n = graph.size();
        vector<int> res;
        for (int u = 0; u < n; u++) {
            vector<bool> onPath(n, false), done(n, false);
            if (!reachesCycle(graph, u, onPath, done)) res.push_back(u);
        }
        return res;
    }
};
```

### Why the code is written this way

- A DFS meets a node that is still on its current path exactly when it has found a cycle.
- If no such back edge is reachable from u, every path from u is finite and ends at a terminal node.
- Nodes are tested in increasing order, so the result is already sorted.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n * (n + e)), since each start node may explore the whole graph again.  
> **Space:** O(n) for the path markers and the recursion depth.

**Limitation:** with 10^4 nodes and 4 * 10^4 edges this is around 5 * 10^8 steps. The same subgraphs are explored again for every start node, and the results are thrown away.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Keep, for each node, how many of its outgoing edges are not yet known to lead to a safe node: initially its out-degree. Build the reversed graph so that each node knows its predecessors. Put every terminal node (out-degree 0) in a queue. When a safe node v is popped, every predecessor u loses one unresolved edge; when u's count reaches 0, all its edges lead to safe nodes, so u is safe and is pushed. Nodes on or leading into a cycle always keep at least one unresolved edge and are never pushed. Finally collect the safe nodes in index order.

Kahn's algorithm on the reversed graph with out-degrees marks all safe nodes in O(n + e).

---

## 9. Optimized Solution

### Dry run for graph = [[1,2],[2,3],[5],[0],[5],[],[]]

| Pop | Predecessors | Out-degree changes | Queue after | Safe so far |
|---|---|---|---|---|
| start | - | out = [2,2,1,1,1,0,0] | [5, 6] | - |
| 5 | 2, 4 | out[2]: 1 -> 0, out[4]: 1 -> 0, push 2 and 4 | [6, 2, 4] | 5 |
| 6 | none | - | [2, 4] | 5, 6 |
| 2 | 0, 1 | out[0]: 2 -> 1, out[1]: 2 -> 1 | [4] | 2, 5, 6 |
| 4 | none | - | [] | 2, 4, 5, 6 |
| end | - | 0, 1, 3 keep unresolved edges (cycle 0 -> 1 -> 3 -> 0) | - | answer [2,4,5,6] |

**python**

```python
from collections import deque


def eventual_safe_nodes(graph):
    n = len(graph)
    rev = [[] for _ in range(n)]
    out = [len(graph[u]) for u in range(n)]
    for u in range(n):
        for v in graph[u]:
            rev[v].append(u)
    q = deque(u for u in range(n) if out[u] == 0)
    safe = [False] * n
    while q:
        v = q.popleft()
        safe[v] = True
        for u in rev[v]:
            out[u] -= 1
            if out[u] == 0:
                q.append(u)
    return [u for u in range(n) if safe[u]]
```

**java**

```java
import java.util.*;

class Solution {
    public List<Integer> eventualSafeNodes(int[][] graph) {
        int n = graph.length;
        List<List<Integer>> rev = new ArrayList<>();
        for (int i = 0; i < n; i++) rev.add(new ArrayList<>());
        int[] out = new int[n];
        for (int u = 0; u < n; u++) {
            out[u] = graph[u].length;
            for (int v : graph[u]) rev.get(v).add(u);
        }
        ArrayDeque<Integer> q = new ArrayDeque<>();
        for (int u = 0; u < n; u++) {
            if (out[u] == 0) q.add(u);
        }
        boolean[] safe = new boolean[n];
        while (!q.isEmpty()) {
            int v = q.poll();
            safe[v] = true;
            for (int u : rev.get(v)) {
                if (--out[u] == 0) q.add(u);
            }
        }
        List<Integer> res = new ArrayList<>();
        for (int u = 0; u < n; u++) {
            if (safe[u]) res.add(u);
        }
        return res;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<int> eventualSafeNodes(vector<vector<int>>& graph) {
        int n = graph.size();
        vector<vector<int>> rev(n);
        vector<int> out(n);
        for (int u = 0; u < n; u++) {
            out[u] = graph[u].size();
            for (int v : graph[u]) rev[v].push_back(u);
        }
        queue<int> q;
        for (int u = 0; u < n; u++) {
            if (out[u] == 0) q.push(u);
        }
        vector<bool> safe(n, false);
        while (!q.empty()) {
            int v = q.front();
            q.pop();
            safe[v] = true;
            for (int u : rev[v]) {
                if (--out[u] == 0) q.push(u);
            }
        }
        vector<int> res;
        for (int u = 0; u < n; u++) {
            if (safe[u]) res.push_back(u);
        }
        return res;
    }
};
```

### Why This Works

A node is pushed only when all of its outgoing edges point to nodes that were already proven safe, so by induction every pushed node is safe. Conversely, take any safe node: it cannot reach a cycle, so the nodes reachable from it form an acyclic subgraph, and processing it from the terminals backwards resolves every edge, so the node's count reaches 0 and it is pushed. A node on a cycle, or one that can reach a cycle, always keeps the edge that leads toward the cycle unresolved, and that includes a self-loop, which counts toward its own out-degree.

> **Time and Space Complexity**
> 
> **Time:** O(n + e) to build the reversed graph and process each edge once.  
> **Space:** O(n + e) for the reversed graph, plus O(n) for the counts and the queue.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Fresh DFS from every node | O(n * (n + e)) | O(n) | Simple but too slow at the limits. |
| DFS with three colours (white, grey, black) and memo | O(n + e) | O(n) | Equally good, but recursion can be deep. |
| Kahn's algorithm on the reversed graph | O(n + e) | O(n + e) | Recommended. |

---

## 11. Key Takeaways

"Every path ends" means "no reachable cycle". Reverse the edges and run a topological sort from the sinks, or use a three colour DFS; both find all safe nodes in linear time.

### Common Mistakes

- Counting in-degrees on the original graph instead of out-degrees, which answers a different question.
- Forgetting that a self-loop makes a node unsafe.
- Calling a node safe because one path from it reaches a terminal; every path must.
- Returning the safe nodes in queue order instead of sorted order.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single node with a self-loop | No safe nodes, an empty list. |
| A graph that is a DAG | Every node is safe. |
| A cycle with a tail pointing into it | The tail nodes are unsafe too. |
| A node with edges to both a terminal and a cycle | Unsafe, since one path goes around the cycle forever. |

### Interview Tips

Explain the equivalence "safe means it cannot reach a cycle" before choosing an algorithm. Once that is clear, both the reversed Kahn method and the three colour DFS follow naturally.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"do it with DFS"**, think: three colours. Grey means on the current path, black means proven safe. Reaching a grey node marks the whole current path unsafe, and nodes left grey after the search are the unsafe ones.

### Interview Follow-up Questions

- How would you solve it with a three colour DFS without recursion?
- How would you list the nodes that lie on a cycle, not only the unsafe ones?
- What changes if the graph is given as an edge list instead of an adjacency list?

### Pattern Connections

- Course Schedule (cycle detection with Kahn's algorithm).
- Course Schedule II (topological order).
- All Paths From Source Lead to Destination (every path must end at one node).

> **Complexity Summary**
> 
> A separate DFS per node costs O(n * (n + e)); the reversed graph topological sort or a three colour DFS costs O(n + e).

---

## 12. Final Summary

- **Pattern:** topological sort on the reversed graph.
- **Step 1:** reverse the edges and record each node's out-degree.
- **Step 2:** BFS from the terminals; a predecessor whose count hits 0 is safe.
- **Time:** O(n + e); **Space:** O(n + e).

---

# Practice in the code editor

## Problem

There is a directed graph of n nodes with each node labeled from 0 to n - 1. The graph is represented by a 0-indexed 2D integer array graph where graph[i] is an integer array of nodes adjacent to node i, meaning there is an edge from node i to each node in graph[i].

A node is a terminal node if there are no outgoing edges. A node is a safe node if every possible path starting from that node leads to a terminal node (or another safe node).

Return an array containing all the safe nodes of the graph. The answer should be sorted in ascending order.

Input format: the first line is n. Each of the next n lines describes graph[i] for i = 0, 1, ..., n - 1: it starts with k, the number of outgoing edges of node i, followed by the k targets in increasing order (a terminal node has the line 0).

Output format: print the safe nodes in ascending order on one line separated by spaces. If there are no safe nodes, print an empty line.

## Examples

**Example 1**

```
Input:  graph = [[1,2],[2,3],[5],[0],[5],[],[]]
Output: [2,4,5,6]
```

Nodes 5 and 6 are terminal nodes as there are no outgoing edges from either of them. Every path starting at nodes 2, 4, 5, and 6 all lead to either node 5 or 6. Nodes 0, 1 and 3 are not safe because of the cycle 0 -> 1 -> 3 -> 0, which can be walked forever.
**Example 2**

```
Input:  graph = [[1,2,3,4],[1,2],[3,4],[0,4],[]]
Output: [4]
```

Only node 4 is a terminal node, and every path starting at node 4 leads to node 4. Node 1 has a self-loop, and nodes 0, 2 and 3 can reach the cycle 0 -> 2 -> 3 -> 0, so none of them is safe.

## Constraints

- `n == graph.length`
- `1 <= n <= 10^4`
- `0 <= graph[i].length <= n`
- `0 <= graph[i][j] <= n - 1`
- `graph[i] is sorted in a strictly increasing order.`
- `The graph may contain self-loops.`
- `The number of edges in the graph will be in the range [1, 4 * 10^4].`

## Hints

<details><summary>Hint 1</summary>

A node is unsafe exactly when some path from it can reach a cycle and go around it forever.

</details>

<details><summary>Hint 2</summary>

Terminal nodes are safe. A node becomes safe once all of its outgoing edges lead to safe nodes.

</details>

<details><summary>Hint 3</summary>

Reverse every edge and run Kahn's algorithm on out-degrees: start from the terminal nodes, and when a node's remaining out-degree drops to 0, it is safe. Alternatively, run a DFS with three colours and mark nodes that reach a grey node as unsafe.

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
7
2 1 2
2 2 3
1 5
1 0
1 5
0
0
```

Expected output:

```
2 4 5 6
```
**Test 2**

Input:

```
5
4 1 2 3 4
2 1 2
2 3 4
2 0 4
0
```

Expected output:

```
4
```

