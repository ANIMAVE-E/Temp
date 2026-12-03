# Connecting Cities With Minimum Cost

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: graphs, minimum spanning tree, kruskal, union find, greedy · Category: Graphs

> Brute force to optimized: checking every subset of connections versus Kruskal's algorithm with union find.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/connecting-cities-with-minimum-cost  
Code editor: https://algorithmxlr8.io/solve-dsa/connecting-cities-with-minimum-cost

## 1. Problem Statement

**Problem Summary:** Given n cities and weighted connections between pairs of them, choose connections so that every city can reach every other city with the smallest possible total cost. Return -1 if the cities cannot all be connected.

| Aspect | Detail |
|---|---|
| Input | n cities and a list of connections [x, y, cost] |
| Output | The minimum total cost to connect all cities, or -1 |
| Key Insight | The answer is the weight of a minimum spanning tree; Kruskal builds it greedily with union find |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Connect all" nodes with "minimum total cost" | Minimum spanning tree |
| Edges given as a list with costs | Kruskal: sort the edges and use union find |
| "Return -1 if impossible" | Check that exactly n - 1 edges were taken, which means one component |

---

## 3. Understand the Problem

We need a set of connections that links all cities into one network and costs as little as possible. The cheapest such set never needs a cycle: if there were a cycle, removing its most expensive edge would keep every city connected and would not raise the cost. So the answer is a tree with n - 1 edges that spans all cities, a minimum spanning tree. Kruskal's algorithm builds one by taking edges from the cheapest to the most expensive and skipping every edge whose two cities are already connected.

> **Analogy: Laying Roads on a Budget**
> 
> A county must link n towns with roads. The planner sorts all road proposals by price, approves the cheapest ones first, and rejects any road whose two towns can already reach each other through approved roads, because that road would be wasted money. When every town is reachable, the plan is complete.

---

## 4. Understand with Examples

### Example: n = 3, connections = [[1,2,5],[1,3,6],[2,3,1]]

Sorted by cost: [2,3,1], [1,2,5], [1,3,6]. Take [2,3,1] and [1,2,5]; all three cities are now connected for 6, and [1,3,6] is not needed.

### Example: n = 4, connections = [[1,2,3],[3,4,4]]

Even with both connections, {1, 2} and {3, 4} stay apart, so the answer is -1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The cheapest connecting set never contains a cycle, so it has exactly n - 1 edges.  
>   
> Observation 2: For any split of the cities into two groups, a cheapest edge crossing the split belongs to some minimum solution (the cut property).  
>   
> Observation 3: An edge whose two cities are already connected would only close a cycle, so it can be skipped.

Taking edges in increasing order of cost and skipping those that would close a cycle is exactly Kruskal's algorithm.

---

## 6. Brute Force Solution

Try every subset of the connections. For each subset, build the graph, run a DFS from city 1 and check whether all n cities are reached. Among the subsets that connect everything, return the smallest total cost, or -1 if none does.

**python**

```python
def minimum_cost(n, connections):
    m = len(connections)
    best = -1
    for mask in range(1 << m):
        adj = [[] for _ in range(n + 1)]
        cost = 0
        for i in range(m):
            if mask >> i & 1:
                x, y, c = connections[i]
                adj[x].append(y)
                adj[y].append(x)
                cost += c
        seen = {1}
        stack = [1]
        while stack:
            u = stack.pop()
            for v in adj[u]:
                if v not in seen:
                    seen.add(v)
                    stack.append(v)
        if len(seen) == n and (best == -1 or cost < best):
            best = cost
    return best
```

**java**

```java
import java.util.*;

class Solution {
    public int minimumCost(int n, int[][] connections) {
        int m = connections.length, best = -1;
        for (int mask = 0; mask < (1 << m); mask++) {
            List<List<Integer>> adj = new ArrayList<>();
            for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
            int cost = 0;
            for (int i = 0; i < m; i++) {
                if ((mask >> i & 1) == 0) continue;
                int[] e = connections[i];
                adj.get(e[0]).add(e[1]);
                adj.get(e[1]).add(e[0]);
                cost += e[2];
            }
            boolean[] seen = new boolean[n + 1];
            seen[1] = true;
            int reached = 1;
            ArrayDeque<Integer> stack = new ArrayDeque<>();
            stack.push(1);
            while (!stack.isEmpty()) {
                int u = stack.pop();
                for (int v : adj.get(u)) {
                    if (!seen[v]) {
                        seen[v] = true;
                        reached++;
                        stack.push(v);
                    }
                }
            }
            if (reached == n && (best == -1 || cost < best)) best = cost;
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minimumCost(int n, vector<vector<int>>& connections) {
        int m = connections.size(), best = -1;
        for (int mask = 0; mask < (1 << m); mask++) {
            vector<vector<int>> adj(n + 1);
            int cost = 0;
            for (int i = 0; i < m; i++) {
                if (!(mask >> i & 1)) continue;
                auto& e = connections[i];
                adj[e[0]].push_back(e[1]);
                adj[e[1]].push_back(e[0]);
                cost += e[2];
            }
            vector<bool> seen(n + 1, false);
            seen[1] = true;
            int reached = 1;
            vector<int> stack = {1};
            while (!stack.empty()) {
                int u = stack.back();
                stack.pop_back();
                for (int v : adj[u]) {
                    if (!seen[v]) {
                        seen[v] = true;
                        reached++;
                        stack.push_back(v);
                    }
                }
            }
            if (reached == n && (best == -1 || cost < best)) best = cost;
        }
        return best;
    }
};
```

### Why the code is written this way

- Every possible choice of connections is examined, so the cheapest valid one is found.
- A DFS from city 1 that reaches all n cities proves that the chosen connections link every pair of cities.
- If even the full set of connections leaves a city unreached, no subset works and -1 is returned.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^m * (n + m)).  
> **Space:** O(n + m) for the graph of one subset and the DFS stack.

**Limitation:** the number of subsets doubles with every connection, so even m = 40 is hopeless, and m can be 10^4. It ignores the fact that the best set is always a tree that can be built greedily.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Use the cut property. Sort the connections by cost and keep a union find structure over the cities, where each set is a group of cities already linked by chosen connections. For each connection [x, y, cost] in sorted order, find the roots of x and y. If they differ, the connection joins two groups, so take it, add its cost and merge the sets. If they are equal, it would close a cycle, so skip it. Stop as soon as n - 1 connections are taken. If the loop ends with fewer, the cities cannot all be connected, so return -1. Path compression and union by size make each find almost O(1).

Kruskal's algorithm with union find solves it in O(m log m).

---

## 9. Optimized Solution

### Dry run for n = 5, connections = [[1,2,4],[1,3,1],[2,3,2],[3,4,7],[4,5,3],[2,5,8],[3,5,6]]

| Edge [x, y, cost] | Same set? | Action | Total | Edges used | Groups |
|---|---|---|---|---|---|
| [1,3,1] | no | take | 1 | 1 | {1,3} {2} {4} {5} |
| [2,3,2] | no | take | 3 | 2 | {1,2,3} {4} {5} |
| [4,5,3] | no | take | 6 | 3 | {1,2,3} {4,5} |
| [1,2,4] | yes | skip, would close a cycle | 6 | 3 | {1,2,3} {4,5} |
| [3,5,6] | no | take, n - 1 = 4 edges used, stop | 12 | 4 | {1,2,3,4,5} |

**python**

```python
def minimum_cost(n, connections):
    parent = list(range(n + 1))
    size = [1] * (n + 1)

    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    total = used = 0
    for x, y, cost in sorted(connections, key=lambda e: e[2]):
        rx, ry = find(x), find(y)
        if rx == ry:
            continue
        if size[rx] < size[ry]:
            rx, ry = ry, rx
        parent[ry] = rx
        size[rx] += size[ry]
        total += cost
        used += 1
        if used == n - 1:
            return total
    return total if used == n - 1 else -1
```

**java**

```java
import java.util.*;

class Solution {
    private int[] parent, size;

    private int find(int x) {
        while (parent[x] != x) {
            parent[x] = parent[parent[x]];
            x = parent[x];
        }
        return x;
    }

    private boolean unite(int a, int b) {
        int ra = find(a), rb = find(b);
        if (ra == rb) return false;
        if (size[ra] < size[rb]) {
            int t = ra;
            ra = rb;
            rb = t;
        }
        parent[rb] = ra;
        size[ra] += size[rb];
        return true;
    }

    public int minimumCost(int n, int[][] connections) {
        parent = new int[n + 1];
        size = new int[n + 1];
        for (int i = 0; i <= n; i++) {
            parent[i] = i;
            size[i] = 1;
        }
        Arrays.sort(connections, (x, y) -> Integer.compare(x[2], y[2]));
        int total = 0, used = 0;
        for (int[] e : connections) {
            if (unite(e[0], e[1])) {
                total += e[2];
                used++;
                if (used == n - 1) return total;
            }
        }
        return used == n - 1 ? total : -1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    vector<int> parent, sz;

    int find(int x) {
        while (parent[x] != x) {
            parent[x] = parent[parent[x]];
            x = parent[x];
        }
        return x;
    }

    bool unite(int a, int b) {
        int ra = find(a), rb = find(b);
        if (ra == rb) return false;
        if (sz[ra] < sz[rb]) swap(ra, rb);
        parent[rb] = ra;
        sz[ra] += sz[rb];
        return true;
    }

public:
    int minimumCost(int n, vector<vector<int>>& connections) {
        parent.resize(n + 1);
        iota(parent.begin(), parent.end(), 0);
        sz.assign(n + 1, 1);
        sort(connections.begin(), connections.end(), [](const vector<int>& x, const vector<int>& y) { return x[2] < y[2]; });
        int total = 0, used = 0;
        for (auto& e : connections) {
            if (unite(e[0], e[1])) {
                total += e[2];
                used++;
                if (used == n - 1) return total;
            }
        }
        return used == n - 1 ? total : -1;
    }
};
```

### Why This Works

Kruskal's choice is safe by the cut property. When the cheapest remaining connection joins two different groups, look at the split between one of those groups and all other cities. No cheaper connection crosses that split, because every cheaper connection was already considered and either taken or found to lie inside a group. So some minimum spanning tree contains this connection. Skipped connections join cities that are already linked and would only add cost. After n - 1 successful merges there is one group with all cities; if the connections run out first, the graph itself is disconnected.

> **Time and Space Complexity**
> 
> **Time:** O(m log m) for sorting, plus O(m * alpha(n)) for the union find operations.  
> **Space:** O(n) for the union find arrays, plus the space used by sorting.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Every subset of connections | O(2^m * (n + m)) | O(n + m) | Only for a handful of edges. |
| Prim's algorithm with a heap | O(m log n) | O(n + m) | Equally good. |
| Kruskal with union find | O(m log m) | O(n) | Recommended. |

---

## 11. Key Takeaways

"Connect everything as cheaply as possible" means a minimum spanning tree. Sort the edges, grow the forest with union find, and count the taken edges to detect a disconnected graph.

### Common Mistakes

- Forgetting to return -1 when fewer than n - 1 connections were taken.
- Sizing the union find as n when cities are labelled from 1 to n.
- Using union find without path compression or union by size, which can degrade to O(n) per find.
- Naming the merge helper union in C++, where union is a keyword.
- Sorting by the first city instead of by cost.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| The graph is disconnected | -1. |
| n = 2 with one connection | That connection's cost. |
| All costs are 0 | 0, if the graph is connected. |
| Several connections between the same two cities | At most the cheapest one is used; the others are skipped as cycles. |
| The connections already form a tree (m = n - 1) | The sum of all costs. |

### Interview Tips

State the cycle argument ("the best set is a tree, so it has n - 1 edges") before naming Kruskal. It shows you know why the algorithm is correct, and it also gives you the -1 check for free.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the graph is dense, with almost n^2 connections"**, think: Prim's algorithm with an adjacency matrix and no heap runs in O(n^2), which beats sorting n^2 edges.

### Interview Follow-up Questions

- How would you solve it with Prim's algorithm instead?
- How would you return the chosen connections?
- What if some connections are already built and cost nothing?
- Is the minimum spanning tree unique when costs repeat?

### Pattern Connections

- Min Cost to Connect All Points (MST on a complete graph of points).
- Optimize Water Distribution in a Village (MST with a virtual node).
- Number of Operations to Make Network Connected (union find on connections).

> **Complexity Summary**
> 
> Trying every subset of connections is exponential. Kruskal's algorithm sorts the connections in O(m log m) and runs union find in near constant time per connection, with O(n) extra space.

---

## 12. Final Summary

- **Pattern:** minimum spanning tree with Kruskal and union find.
- **Step 1:** sort the connections by cost.
- **Step 2:** take a connection when its cities are in different sets, merge them, and stop at n - 1 edges; fewer means -1.
- **Time:** O(m log m); **Space:** O(n).

---

# Practice in the code editor

## Problem

There are n cities labeled from 1 to n. You are given the integer n and an array connections where connections[i] = [xi, yi, costi] indicates that the cost of connecting city xi and city yi (bidirectional connection) is costi.

Return the minimum cost to connect all the n cities such that there is at least one path between each pair of cities. If it is impossible to connect all the n cities, return -1.

The cost is the sum of the connections' costs used.

In other words, you choose some of the given connections. After choosing, every city must be able to reach every other city by travelling along chosen connections, possibly through other cities. Among all such choices, return the smallest total cost.

Input format: the first line has n and m, where m is the number of connections. Each of the next m lines has three integers xi, yi and costi.

Output format: a single integer, the minimum total cost to connect all the cities, or -1 if it is impossible.

## Examples

**Example 1**

```
Input:  n = 3, connections = [[1,2,5],[1,3,6],[2,3,1]]
Output: 6
```

Choosing any 2 edges will connect all cities so we choose the minimum 2.
**Example 2**

```
Input:  n = 4, connections = [[1,2,3],[3,4,4]]
Output: -1
```

There is no way to connect all cities even if all edges are used.

## Constraints

- `1 <= n <= 10^4`
- `1 <= connections.length <= 10^4`
- `connections[i].length == 3`
- `1 <= xi, yi <= n`
- `xi != yi`
- `0 <= costi <= 10^5`

## Hints

<details><summary>Hint 1</summary>

The cheapest set of connections that links every city never needs a cycle. Why?

</details>

<details><summary>Hint 2</summary>

Sort the connections by cost and consider them from the cheapest to the most expensive.

</details>

<details><summary>Hint 3</summary>

Take a connection only if its two cities are not already connected, which union find answers quickly. If fewer than n - 1 connections were taken, return -1.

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
1 2 5
1 3 6
2 3 1
```

Expected output:

```
6
```
**Test 2**

Input:

```
4 2
1 2 3
3 4 4
```

Expected output:

```
-1
```

