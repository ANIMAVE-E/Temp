# Is Graph Bipartite?

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: graphs, bfs, dfs, graph colouring · Category: Graphs

> Brute force to optimized: trying two colour assignments with backtracking versus forcing the colours with one BFS per connected component.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/is-graph-bipartite  
Code editor: https://algorithmxlr8.io/solve-dsa/is-graph-bipartite

## 1. Problem Statement

**Problem Summary:** Given an undirected graph as an adjacency list, decide whether its nodes can be split into two sets so that every edge goes between the sets.

| Aspect | Detail |
|---|---|
| Input | An adjacency list graph of an undirected graph with n nodes, possibly disconnected |
| Output | true if the graph is bipartite, otherwise false |
| Key Insight | Two colouring: one colour per component start forces every other colour, and a conflict means an odd cycle |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Split into two groups" with "every edge between groups" | Bipartite check by two colouring |
| Adjacency list input with up to 100 nodes | Plain BFS or DFS over the graph |
| "The graph may not be connected" | Loop over all nodes and start a new search from each uncoloured one |

---

## 3. Understand the Problem

Bipartite means we can paint each node red or blue so that no edge joins two nodes of the same colour. Inside one connected component, the colour of the first node fixes everything: its neighbours must take the other colour, their neighbours the first colour again, and so on. So there is no real choice to explore. We only have to propagate the forced colours and check whether some edge ends up with the same colour at both ends. That happens exactly when the component has a cycle of odd length.

> **Analogy: Seating Two Teams**
> 
> You must seat guests at two tables, and any two guests who know each other must sit at different tables. Seat one guest at table A. Everyone they know must go to table B, everyone those people know must go back to A, and so on. If two acquaintances are ever forced to the same table, no seating plan exists.

---

## 4. Understand with Examples

### Example: graph = [[1,3],[0,2],[1,3],[0,2]]

Colour 0 red. Then 1 and 3 are blue, so 2 is red. Every edge joins red and blue: true.

### Example: graph = [[1,2,3],[0,2],[0,1,3],[0,2]]

Colour 0 red. Then 1, 2 and 3 are blue. But 1 and 2 are adjacent and both blue: false.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: In a connected component, choosing the colour of one node forces all the others.  
>   
> Observation 2: Swapping the two colours of a whole component gives another valid colouring, so the first node's colour does not matter.  
>   
> Observation 3: A graph is bipartite exactly when it has no cycle of odd length, and the BFS conflict is how such a cycle shows up.

One traversal per component colours the graph in O(n + e).

---

## 6. Brute Force Solution

Try to give each node 0, 1, ..., n - 1 a colour in order. For node u try colour 0 and then colour 1, accepting a colour only if no already coloured neighbour has it, and backtrack when both colours fail.

**python**

```python
def is_bipartite(graph):
    n = len(graph)
    color = [-1] * n

    def place(u):
        if u == n:
            return True
        for c in (0, 1):
            if all(color[v] != c for v in graph[u]):
                color[u] = c
                if place(u + 1):
                    return True
                color[u] = -1
        return False

    return place(0)
```

**java**

```java
import java.util.*;

class Solution {
    private int[][] g;
    private int[] color;

    private boolean place(int u) {
        if (u == g.length) return true;
        for (int c = 0; c < 2; c++) {
            boolean ok = true;
            for (int v : g[u]) {
                if (color[v] == c) {
                    ok = false;
                    break;
                }
            }
            if (!ok) continue;
            color[u] = c;
            if (place(u + 1)) return true;
            color[u] = -1;
        }
        return false;
    }

    public boolean isBipartite(int[][] graph) {
        g = graph;
        color = new int[graph.length];
        Arrays.fill(color, -1);
        return place(0);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    vector<int> color;

    bool place(vector<vector<int>>& graph, int u) {
        if (u == (int)graph.size()) return true;
        for (int c = 0; c < 2; c++) {
            bool ok = true;
            for (int v : graph[u]) {
                if (color[v] == c) {
                    ok = false;
                    break;
                }
            }
            if (!ok) continue;
            color[u] = c;
            if (place(graph, u + 1)) return true;
            color[u] = -1;
        }
        return false;
    }

public:
    bool isBipartite(vector<vector<int>>& graph) {
        color.assign(graph.size(), -1);
        return place(graph, 0);
    }
};
```

### Why the code is written this way

- Every possible colouring is reachable by the recursion, so if one valid colouring exists it is found.
- A colour is rejected only when it clashes with an already coloured neighbour, so a full assignment is always valid.
- If every branch fails, no valid two colouring exists and the graph is not bipartite.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^n * (n + e)) in the worst case, because the search can branch on both colours for many nodes.  
> **Space:** O(n) for the colours and the recursion depth.

**Limitation:** it treats every node's colour as a free choice, but inside a component only the first colour is free. With n up to 100 the backtracking can explode, while forced propagation needs a single pass.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Stop guessing. For every node that is still uncoloured, give it colour 0 and run a BFS from it. When a node u is popped, each neighbour v that has no colour gets 1 - color[u] and is pushed. If a neighbour already has the same colour as u, that edge can never be fixed, because every colour in the component was forced, so return false. If all components finish without a conflict, return true.

Forced two colouring with BFS, restarted from every uncoloured node, runs in O(n + e).

---

## 9. Optimized Solution

### Dry run for graph = [[1,3],[0,2],[1,3],[0,2]]

| Pop | Neighbours | Action | Colours of 0, 1, 2, 3 |
|---|---|---|---|
| start | - | node 0 gets colour 0, push 0 | 0, -, -, - |
| 0 | 1, 3 | 1 and 3 get colour 1, push both | 0, 1, -, 1 |
| 1 | 0, 2 | 0 has the other colour; 2 gets colour 0, push 2 | 0, 1, 0, 1 |
| 3 | 0, 2 | both have the other colour | 0, 1, 0, 1 |
| 2 | 1, 3 | both have the other colour | 0, 1, 0, 1 |
| end | - | queue empty, all nodes coloured, no conflict | true, sets {0, 2} and {1, 3} |

**python**

```python
from collections import deque


def is_bipartite(graph):
    n = len(graph)
    color = [-1] * n
    for start in range(n):
        if color[start] != -1:
            continue
        color[start] = 0
        q = deque([start])
        while q:
            u = q.popleft()
            for v in graph[u]:
                if color[v] == -1:
                    color[v] = 1 - color[u]
                    q.append(v)
                elif color[v] == color[u]:
                    return False
    return True
```

**java**

```java
import java.util.*;

class Solution {
    public boolean isBipartite(int[][] graph) {
        int n = graph.length;
        int[] color = new int[n];
        Arrays.fill(color, -1);
        for (int start = 0; start < n; start++) {
            if (color[start] != -1) continue;
            color[start] = 0;
            ArrayDeque<Integer> q = new ArrayDeque<>();
            q.add(start);
            while (!q.isEmpty()) {
                int u = q.poll();
                for (int v : graph[u]) {
                    if (color[v] == -1) {
                        color[v] = 1 - color[u];
                        q.add(v);
                    } else if (color[v] == color[u]) {
                        return false;
                    }
                }
            }
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool isBipartite(vector<vector<int>>& graph) {
        int n = graph.size();
        vector<int> color(n, -1);
        for (int start = 0; start < n; start++) {
            if (color[start] != -1) continue;
            color[start] = 0;
            queue<int> q;
            q.push(start);
            while (!q.empty()) {
                int u = q.front();
                q.pop();
                for (int v : graph[u]) {
                    if (color[v] == -1) {
                        color[v] = 1 - color[u];
                        q.push(v);
                    } else if (color[v] == color[u]) {
                        return false;
                    }
                }
            }
        }
        return true;
    }
};
```

### Why This Works

Within a component every colour is forced by the colour of the start node, and flipping the start colour only swaps the two sets. So if the forced colouring has a conflict, every colouring of that component has one too, and returning false is correct. If no edge is ever found with equal colours, every edge was checked from both ends and joins different colours, so the colouring is valid. Components are independent, which is why each uncoloured node starts a fresh BFS.

> **Time and Space Complexity**
> 
> **Time:** O(n + e), every node is coloured once and every edge is looked at from both ends.  
> **Space:** O(n) for the colours and the queue.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Backtracking over colours | O(2^n * (n + e)) | O(n) | Exponential, only for tiny graphs. |
| DFS two colouring | O(n + e) | O(n) | Equally good. |
| Union find (join all neighbours of u, check u against them) | O((n + e) * alpha(n)) | O(n) | Good alternative. |
| BFS two colouring | O(n + e) | O(n) | Recommended. |

---

## 11. Key Takeaways

Bipartite checks are two colouring with forced moves. Colour one node per component, push the opposite colour to its neighbours, and a same colour edge proves an odd cycle.

### Common Mistakes

- Starting the BFS only from node 0 and missing the other components.
- Returning true as soon as one component is fine.
- Recolouring a node that already has a colour instead of comparing colours.
- Using a single visited flag without colours, which cannot detect conflicts.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single node | true. |
| No edges at all | true, any split works. |
| A triangle | false, it is an odd cycle. |
| Several components where only a later one has an odd cycle | false, so every component must be checked. |
| An even cycle | true, colours alternate around it. |

### Interview Tips

Mention the theorem "bipartite if and only if there is no odd cycle". It explains why a single conflict is enough to answer false.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the edges arrive one at a time and you must answer after each"**, think: union find with parity, where each node stores whether it has the same colour as its parent.

### Interview Follow-up Questions

- How would you return the two sets when the graph is bipartite?
- How would you return an odd cycle when it is not?
- How would you handle edges that are added online?

### Pattern Connections

- Possible Bipartition (the same check on a list of dislike pairs).
- Divide Nodes Into the Maximum Number of Groups (bipartite check plus BFS layers).
- Course Schedule (another traversal that detects a bad cycle).

> **Complexity Summary**
> 
> Backtracking over two colours is exponential; forced BFS or DFS colouring runs in O(n + e) time and O(n) space.

---

## 12. Final Summary

- **Pattern:** graph two colouring.
- **Step 1:** for each uncoloured node, colour it 0 and BFS.
- **Step 2:** neighbours get the other colour; an equal colour edge means false.
- **Time:** O(n + e); **Space:** O(n).

---

# Practice in the code editor

## Problem

There is an undirected graph with n nodes, where each node is numbered between 0 and n - 1. You are given a 2D array graph, where graph[u] is an array of nodes that node u is adjacent to. More formally, for each v in graph[u], there is an undirected edge between node u and node v. The graph has the following properties:

- There are no self-edges (graph[u] does not contain u).
- There are no parallel edges (graph[u] does not contain duplicate values).
- If v is in graph[u], then u is in graph[v] (the graph is undirected).
- The graph may not be connected, meaning there may be two nodes u and v such that there is no path between them.

A graph is bipartite if the nodes can be partitioned into two independent sets A and B such that every edge in the graph connects a node in set A and a node in set B.

Return true if and only if it is bipartite.

Input format: the first line is n. Each of the next n lines describes graph[u] for u = 0, 1, ..., n - 1: it starts with k, the number of neighbours of u, followed by the k neighbours v1 ... vk separated by spaces (a node with no neighbours has the line 0).

Output format: print true if the graph is bipartite, otherwise false.

## Examples

**Example 1**

```
Input:  graph = [[1,2,3],[0,2],[0,1,3],[0,2]]
Output: false
```

There is no way to partition the nodes into two independent sets such that every edge connects a node in one and a node in the other. For example, nodes 0, 1 and 2 form a triangle, and three nodes that are all joined to each other cannot be split between two sets.
**Example 2**

```
Input:  graph = [[1,3],[0,2],[1,3],[0,2]]
Output: true
```

We can partition the nodes into two sets: {0, 2} and {1, 3}.

## Constraints

- `graph.length == n`
- `1 <= n <= 100`
- `0 <= graph[u].length < n`
- `0 <= graph[u][i] <= n - 1`
- `graph[u] does not contain u.`
- `All the values of graph[u] are unique.`
- `If graph[u] contains v, then graph[v] contains u.`

## Hints

<details><summary>Hint 1</summary>

Try to colour every node with one of two colours so that the two ends of every edge get different colours.

</details>

<details><summary>Hint 2</summary>

Once one node of a connected piece has a colour, the colours of all other nodes in that piece are forced. Spread them with BFS or DFS.

</details>

<details><summary>Hint 3</summary>

If you ever find an edge whose two ends already have the same colour, the graph is not bipartite. Remember to start a new search from every node that is still uncoloured, because the graph may be disconnected.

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
2 0 2
3 0 1 3
2 0 2
```

Expected output:

```
false
```
**Test 2**

Input:

```
4
2 1 3
2 0 2
2 1 3
2 0 2
```

Expected output:

```
true
```

