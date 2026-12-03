# Complete Tripartite

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: graphs, two-pointers, union-find · Category: Two Pointers And Prefix Sum

> Partition a graph's vertices into 3 non-empty groups forming a complete tripartite structure, by finding connected components of the complement graph using a shrinking unvisited pool.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1228d-complete-tripartite  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1228d-complete-tripartite

## Problem Statement

Given a simple undirected graph with n vertices and m edges, determine whether its vertices can be partitioned into exactly 3 non-empty disjoint groups such that no edge exists between 2 vertices within the same group, and every possible edge exists between every pair of vertices belonging to different groups. If such a partition exists, output which group each vertex belongs to, otherwise report it is impossible.

![Every vertex must belong to exactly 1 of 3 groups, with no edges inside any group and every possible edge existing between different groups.](../images/cf-1228d-complete-tripartite/1786446912660-665611099.png)

*Every vertex must belong to exactly 1 of 3 groups, with no edges inside any group and every possible edge existing between different groups.*

| Field | Detail |
|---|---|
| Problem Summary | Partition a graph's vertices into 3 non-empty groups forming a complete tripartite structure, or report it is impossible. |
| Input | The number of vertices n and edges m, followed by the m edges. |
| Output | An assignment of every vertex to 1 of 3 groups, or -1 if impossible. |
| Constraints | 3 <= n <= 10^5, 0 <= m <= min(3*10^5, n*(n-1)/2), no self-loops or duplicate edges. |
| Requirements | Each group must be non-empty, contain no internal edges, and every pair of vertices in different groups must be connected. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Complement graph connected components, recognizing that a complete tripartite structure in the original graph corresponds exactly to 3 independent sets, which are themselves connected components of the complement graph. |
| Difficulty | Advanced |
| Tags | Graphs, Two Pointers, Union Find |
| Interview Focus | Recognizing that a problem phrased in terms of a dense graph structure often becomes far more tractable when reframed through its complement. |

---

## Understand the Problem

A complete tripartite structure requires each group to be entirely edge-free internally, while every pair of vertices across different groups must be connected. Flipping every edge and non-edge, working in the complement graph instead, turns internal edge-free groups into internally fully-connected cliques, and turns the requirement of full connectivity across groups into a requirement of zero connectivity across groups. This means the 3 groups must be exactly the connected components of the complement graph, and each such component must itself form a clique.

> **A Simple Way to Picture This**
> 
> Picture flipping every connection in the graph, turning connections into disconnections and disconnections into connections, and then simply looking for exactly 3 separate, fully tangled clusters in this flipped picture.

---

## Understand with Examples

### Example: 6 vertices, vertex 1 connected to everyone, vertices 2 through 6 forming 2 further connected trios

Vertex 1 alone forms its own group, since it connects to every other vertex. Vertices 2, 4, 5, 6 and 3, 4, 5, 6 overlap in a way that resolves into 2 more groups, 2 alone with 3, and 4, 5, 6 together, giving the valid grouping 1, 2, 2, 3, 3, 3, matching every requirement of the complete tripartite structure.

![The 3 groups emerge naturally as the 3 connected components of the complement graph, once every original connection is flipped.](../images/cf-1228d-complete-tripartite/1786446914710-69326795.png)

*The 3 groups emerge naturally as the 3 connected components of the complement graph, once every original connection is flipped.*

### Example: 4 vertices forming a complete graph

Since every possible edge already exists among all 4 vertices, the complement graph has no edges at all, meaning every vertex forms its own isolated component, giving 4 components instead of the required 3, making the partition impossible here.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a group with no internal edges in the original graph is exactly a fully connected clique in the complement graph.  
>   
> Observation 2: full connectivity between different groups in the original graph is exactly zero connectivity between them in the complement graph.  
>   
> Observation 3: this means the 3 required groups are exactly the connected components of the complement graph, and there must be precisely 3 of them.  
>   
> Observation 4: since the complement graph can have up to roughly n squared edges, explicitly building it is infeasible, so finding its connected components requires a technique that never constructs those edges directly.

![Since the complement graph could be nearly complete, finding its connected components requires cleverly avoiding ever building its edges explicitly.](../images/cf-1228d-complete-tripartite/1786446916429-646787366.png)

*Since the complement graph could be nearly complete, finding its connected components requires cleverly avoiding ever building its edges explicitly.*

This turns the problem into finding the complement graph's connected components efficiently, then verifying each 1 forms a genuine clique.

---

## Brute Force Solution

A brute force approach might try every possible way of splitting the n vertices into 3 non-empty groups directly, checking each candidate grouping against the full tripartite requirement.

### Step by step algorithm

- Generate every possible assignment of each vertex to 1 of 3 groups.
- For each candidate assignment, verify every pair of vertices in the same group has no edge between them.
- Also verify every pair of vertices in different groups has an edge between them.
- Return the first candidate assignment that satisfies both conditions.
- If no candidate assignment works, report that no valid partition exists.

![Trying every possible way to assign each vertex to 1 of 3 groups grows exponentially with the number of vertices.](../images/cf-1228d-complete-tripartite/1786446918071-246429768.png)

*Trying every possible way to assign each vertex to 1 of 3 groups grows exponentially with the number of vertices.*

**python**

```python
def brute_force(n, edges):
    # Try every possible assignment of vertices to 3 groups,
    # checking each against the full tripartite requirement.
    # Omitted here for brevity, since the number of possible
    # assignments grows exponentially with the vertex count.
    pass
```

**java**

```java
static int[] bruteForce(int n, int[][] edges) {
    // Try every possible assignment of vertices to 3 groups,
    // checking each against the full tripartite requirement.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return null;
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<pair<int,int>>& edges) {
    // Try every possible assignment of vertices to 3 groups,
    // checking each against the full tripartite requirement.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {};
}
```

### Why the code is written this way

- Every possible 3-way grouping is generated, matching the problem's exact partitioning requirement.
- Each candidate grouping is validated directly against both the internal and cross-group edge conditions.
- This approach could work in principle on tiny inputs, but the exponential number of possible groupings makes it completely infeasible once the vertex count grows.

---

## Analyze the Brute Force

Since the number of ways to assign n vertices to 3 groups grows exponentially, this approach becomes completely infeasible almost immediately, especially since the complement graph reframing reveals that the correct grouping is entirely determined by connectivity, not by open-ended search.

> **Time and Space Complexity**
> 
> Time: exponential in the number of vertices, infeasible beyond very small inputs.  
> Space: proportional to the vertex count, for storing each candidate assignment.

This motivates working directly with the complement graph's connected components instead of searching through every possible grouping.

---

## Optimize the Solution

Maintain a pool of unvisited vertices. Run a breadth first search style traversal where, from each vertex processed, every currently unvisited vertex not adjacent to it in the original graph is treated as reachable in the complement graph, moved into the current component, and removed from the pool. Repeat until every vertex is assigned to a component, then check there are exactly 3 components, each with zero internal original-graph edges.

![Iterating only over the shrinking pool of unvisited vertices, rather than every possible pair, keeps the complement graph traversal efficient.](../images/cf-1228d-complete-tripartite/1786446919632-295256696.png)

*Iterating only over the shrinking pool of unvisited vertices, rather than every possible pair, keeps the complement graph traversal efficient.*

- Read the graph and build adjacency information for the original edges.
- Maintain a pool of currently unvisited vertices, initially containing all of them.
- Repeatedly pick an unvisited vertex, start a new component, and traverse outward, moving every unvisited vertex not adjacent to the current vertex into this component.
- Continue until every vertex has been assigned to some component.
- If the total number of components is not exactly 3, report impossible.
- Otherwise, verify each component has zero edges among its own vertices in the original graph, reporting impossible if any do.
- If every check passes, output each vertex's component number as its group assignment.

---

## Optimized Solution

### Dry run for 6 vertices, vertex 1 connected to everyone, plus additional edges among 2 through 6

Starting the traversal from vertex1, every OTHER vertex is adjacent to it in the original graph, so none of them join vertex1's complement component, leaving vertex1 alone as component1. Moving to an unvisited vertex, say vertex2, vertices not adjacent to it in the original graph join its component, correctly grouping 2 with3, and separately grouping4,5,6 together, yielding exactly 3 components matching the expected grouping 1,2,2,3,3,3.

### Why This Works

Since a complete tripartite structure requires each group to be edge-free internally in the original graph, which is exactly a fully connected clique in the complement graph, and requires full connectivity across different groups, which is exactly zero connectivity in the complement graph, the required groups are precisely the complement graph's connected components. Iterating only over the shrinking pool of unvisited vertices, rather than every possible pair, ensures every vertex is compared against every other vertex at most once across the entire traversal, since a vertex is removed from the pool the moment it is assigned to a component, keeping the total work efficient despite the complement graph potentially having a huge number of edges.

### Code walkthrough

**python**

```python
from collections import deque

def solve(n, edges):
    adj = [set() for _ in range(n + 1)]
    for a, b in edges:
        adj[a].add(b)
        adj[b].add(a)

    unvisited = set(range(1, n + 1))
    components = []
    while unvisited:
        start = next(iter(unvisited))
        unvisited.discard(start)
        comp = [start]
        queue = deque([start])
        while queue:
            u = queue.popleft()
            to_move = [v for v in unvisited if v not in adj[u]]
            for v in to_move:
                unvisited.discard(v)
                comp.append(v)
                queue.append(v)
        components.append(comp)

    if len(components) != 3:
        return None

    color = [0] * (n + 1)
    for idx, comp in enumerate(components):
        comp_set = set(comp)
        for v in comp:
            color[v] = idx + 1
            if adj[v] & comp_set:
                return None

    return color[1:]
```

**java**

```java
static int[] solve(int n, int[][] edges) {
    List<Set<Integer>> adj = new ArrayList<>();
    for (int i = 0; i <= n; i++) adj.add(new HashSet<>());
    for (int[] e : edges) {
        adj.get(e[0]).add(e[1]);
        adj.get(e[1]).add(e[0]);
    }

    Set<Integer> unvisited = new TreeSet<>();
    for (int i = 1; i <= n; i++) unvisited.add(i);

    List<List<Integer>> components = new ArrayList<>();
    while (!unvisited.isEmpty()) {
        int start = unvisited.iterator().next();
        unvisited.remove(start);
        List<Integer> comp = new ArrayList<>(List.of(start));
        Deque<Integer> queue = new ArrayDeque<>(List.of(start));
        while (!queue.isEmpty()) {
            int u = queue.poll();
            List<Integer> toMove = new ArrayList<>();
            for (int v : unvisited) if (!adj.get(u).contains(v)) toMove.add(v);
            for (int v : toMove) {
                unvisited.remove(v);
                comp.add(v);
                queue.add(v);
            }
        }
        components.add(comp);
    }

    if (components.size() != 3) return null;

    int[] color = new int[n + 1];
    for (int idx = 0; idx < 3; idx++) {
        Set<Integer> compSet = new HashSet<>(components.get(idx));
        for (int v : components.get(idx)) {
            color[v] = idx + 1;
            for (int u : adj.get(v)) if (compSet.contains(u)) return null;
        }
    }
    return Arrays.copyOfRange(color, 1, n + 1);
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<pair<int,int>>& edges) {
    vector<set<int>> adj(n + 1);
    for (auto& [a, b] : edges) {
        adj[a].insert(b);
        adj[b].insert(a);
    }

    set<int> unvisited;
    for (int i = 1; i <= n; i++) unvisited.insert(i);

    vector<vector<int>> components;
    while (!unvisited.empty()) {
        int start = *unvisited.begin();
        unvisited.erase(start);
        vector<int> comp = {start};
        queue<int> q;
        q.push(start);
        while (!q.empty()) {
            int u = q.front(); q.pop();
            vector<int> toMove;
            for (int v : unvisited) if (!adj[u].count(v)) toMove.push_back(v);
            for (int v : toMove) {
                unvisited.erase(v);
                comp.push_back(v);
                q.push(v);
            }
        }
        components.push_back(comp);
    }

    if (components.size() != 3) return {};

    vector<int> color(n + 1, 0);
    for (int idx = 0; idx < 3; idx++) {
        set<int> compSet(components[idx].begin(), components[idx].end());
        for (int v : components[idx]) {
            color[v] = idx + 1;
            for (int u : adj[v]) if (compSet.count(u)) return {};
        }
    }
    return vector<int>(color.begin() + 1, color.end());
}
```

---

## Further Optimization (If Possible)

Since every vertex is removed from the unvisited pool the moment it is assigned to a component, and each vertex is compared against every other vertex at most once across the entire traversal, this approach already runs close to the fastest possible time for exploring the complement graph, leaving little meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every vertex must be examined at least once to determine which component it belongs to, so no approach can process fewer than n vertices.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible 3-way grouping) | Exponential in the number of vertices | Proportional to the vertex count | Completely infeasible beyond tiny inputs. |
| Complement graph traversal with a shrinking unvisited pool | O((n + m) log n) | O(n + m), for adjacency sets and the unvisited pool | The expected and correct approach, avoiding ever building the complement graph explicitly. |

---

## Key Takeaways

The core idea is that a structural requirement phrased in terms of a dense original graph often becomes far more tractable when reframed through its complement, turning a search for internally sparse, externally dense groups into a simple search for connected components.

### Common Mistakes

- Attempting to explicitly build the complement graph's edges, which can number close to n squared and is far too slow.
- Forgetting to verify that each found component is actually edge-free internally in the original graph, not just that there are exactly 3 components.
- Miscounting the number of components, accidentally accepting a partition with fewer or more than exactly 3 groups.
- Reusing a vertex across multiple components by forgetting to remove it from the unvisited pool immediately upon assignment.

### Edge Cases

| Case | Detail |
|---|---|
| A graph with no edges at all | Correctly handled, since the complement graph becomes fully connected, likely giving too few components unless n allows exactly 3 natural splits, correctly reported as impossible otherwise. |
| A complete graph on all vertices | Correctly handled, since the complement graph has no edges at all, giving n separate components, correctly reported as impossible unless n equals 3. |
| Exactly 3 vertices with no edges among them | Correctly handled, since each vertex forms its own valid singleton group. |
| A graph where exactly 3 components exist but 1 has internal original-graph edges | Correctly handled, since the explicit clique verification step catches this and reports impossible. |

### Interview Tips

This problem rewards recognizing that working with a graph's complement can turn an intractable dense-graph search into a simple sparse-graph traversal. Clearly explaining why complete tripartite structure in the original graph translates exactly into 3 connected components in the complement demonstrates strong graph transformation reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed k groups instead of exactly 3, think about how the same complement graph connected components technique generalizes directly to any fixed k.  
>   
> If they say what if the graph were directed, think about how the notion of complement and connectivity would need to be redefined carefully for directed edges.  
>   
> If they say can you avoid using a set for the unvisited pool, think about using a doubly linked list structure to support fast removal during the traversal.

### Interview Follow up Questions

- How would this approach generalize to finding a complete k-partite structure for some general k, not just 3?
- How would you adapt this technique if the graph were directed instead of undirected?
- What data structure alternatives exist for the unvisited pool that could improve the practical performance of this traversal?
- How would you verify a given grouping is correct without redoing the entire complement graph traversal?

### Pattern Connections

- Complement graph reframing, a recurring technique whenever a graph problem is stated in terms of dense connectivity that becomes sparse when flipped.
- Connected components via a shrinking unvisited pool, a widely useful technique whenever a graph is too dense to represent its edges explicitly.
- Structural verification after a candidate construction, a common theme whenever finding a candidate partition is easier than directly proving its full correctness upfront.

> **Complexity Summary**
> 
> The complement graph traversal with a shrinking unvisited pool approach runs in O((n plus m) log n) time, using O(n plus m) space for adjacency sets and the unvisited pool.

---

## Final Summary

- Pattern: complement graph connected components found through a shrinking unvisited pool traversal.
- Core Idea: a complete tripartite structure in the original graph corresponds exactly to 3 connected components in the complement graph.
- Time: O((n + m) log n), from the complement graph traversal using a pool of unvisited vertices.
- Space: O(n + m), for adjacency sets and the unvisited pool.
- Most Important Observation: full cross-group connectivity in the original graph is exactly zero connectivity between components in the complement graph.
- Interview Difficulty: advanced, a strong example of solving a dense graph problem by working in its complement.
- One line memory trick: flip the graph, find its connected components, there must be exactly 3, each edge-free internally.

---

# Practice in the code editor

## Problem

You are given a simple undirected graph with n vertices and m edges. The graph has no self-loops and at most one edge between any pair of vertices. The graph may be disconnected.

For two non-empty, non-intersecting vertex sets v_1 and v_2, let f(v_1, v_2) be true if and only if all of the following hold:
- there are no edges with both endpoints in v_1;
- there are no edges with both endpoints in v_2;
- for every vertex x in v_1 and every vertex y in v_2, there is an edge between x and y.

Split the vertices into three sets v_1, v_2, v_3 so that all three sets are non-empty, every vertex belongs to exactly one set, and f(v_1, v_2), f(v_2, v_3) and f(v_3, v_1) are all true. Determine whether this is possible, and if it is, print the set of every vertex.

If such a split exists, the three sets are unique (two vertices are in the same set exactly when they are not adjacent), and only their numbering can vary. Codeforces accepts any numbering, but this judge expects this one: the set containing vertex 1 is set 1, the set containing the smallest vertex not in set 1 is set 2, and the remaining set is set 3.

Input format: The first line contains two integers n and m. Each of the next m lines contains two integers a_i and b_i, an edge between vertices a_i and b_i.

Output format: If the split exists, print n integers separated by spaces, where the i-th integer (1, 2 or 3) is the set of vertex i. Otherwise print -1.

## Examples

**Example 1**

```
Input:  n = 6, m = 11, edges = [[1,2],[1,3],[1,4],[1,5],[1,6],[2,4],[2,5],[2,6],[3,4],[3,5],[3,6]]
Output: 1 2 2 3 3 3
```

The sets are {1}, {2, 3} and {4, 5, 6}. No edge lies inside a set, and every pair of vertices from different sets is connected: 1*2 + 1*3 + 2*3 = 11 edges, which is all of them.
**Example 2**

```
Input:  n = 4, m = 6, edges = [[1,2],[1,3],[1,4],[2,3],[2,4],[3,4]]
Output: -1
```

Every two vertices are adjacent, so no two vertices can share a set. That would need 4 sets, not 3, so the answer is -1.

## Constraints

- `3 <= n <= 10^5`
- `0 <= m <= min(3 * 10^5, n * (n - 1) / 2)`
- `1 <= a_i < b_i <= n`
- `There are no self-loops or multiple edges`

## Hints

<details><summary>Hint 1</summary>

Work in the complement graph: an edge exists there exactly where the original graph has none.

</details>

<details><summary>Hint 2</summary>

The 3 required groups are exactly the connected components of the complement graph.

</details>

<details><summary>Hint 3</summary>

Find those components using a shrinking pool of unvisited vertices, never building the complement's edges explicitly.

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
    for (auto &[a, b] : edges) cin >> a >> b;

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
        int n = sc.nextInt();
        int m = sc.nextInt();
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
for (let i = 0; i < m; i++) {
  edges.push(lines[1 + i].split(' ').map(Number));
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
6 11
1 2
1 3
1 4
1 5
1 6
2 4
2 5
2 6
3 4
3 5
3 6
```

Expected output:

```
1 2 2 3 3 3
```
**Test 2**

Input:

```
4 6
1 2
1 3
1 4
2 3
2 4
3 4
```

Expected output:

```
-1
```

