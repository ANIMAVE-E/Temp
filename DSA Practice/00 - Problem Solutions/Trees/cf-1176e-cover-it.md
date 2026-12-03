# Cover it!

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: trees, bfs-dfs, graph-theory · Category: Trees

> Choose at most half the vertices of a connected graph so every unchosen vertex is adjacent to a chosen one, using a single 2 coloring traversal.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1176e-cover-it  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1176e-cover-it

## Problem Statement

Given a connected graph of n vertices and m edges, choose at most n divided by 2, rounded down, vertices such that every vertex not chosen is directly adjacent to at least 1 chosen vertex. It is guaranteed that such a selection always exists, and any valid selection is accepted.

![Choosing at most half the vertices so that every unchosen vertex touches at least 1 chosen vertex is the goal here.](../images/cf-1176e-cover-it/1786438179479-166046027.png)

*Choosing at most half the vertices so that every unchosen vertex touches at least 1 chosen vertex is the goal here.*

| Field | Detail |
|---|---|
| Problem Summary | Choose at most n divided by 2 vertices from a connected graph so every unchosen vertex is adjacent to a chosen one. |
| Input | The number of vertices, the number of edges, and the graph's edges. |
| Output | The count of chosen vertices, followed by the chosen vertices themselves. |
| Constraints | The graph can be large enough that trying every possible selection directly is far too slow. |
| Requirements | It is guaranteed that a valid selection of at most n divided by 2 vertices always exists, and any correct selection is accepted. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | 2 coloring via graph traversal, recognizing that walking the graph once while alternating colors along every step always splits the vertices into 2 groups, 1 of which contains at most half of them and dominates the rest. |
| Difficulty | Advanced |
| Tags | Trees, BFS/DFS, Graph Theory |
| Interview Focus | Recognizing that a simple 2 coloring, built from a single traversal, can guarantee both a strong size bound and a strong structural property at the same time, without needing any complicated selection logic. |

---

## Understand the Problem

Since walking the graph once from any starting vertex and alternating between 2 colors 1 step at a time always assigns opposite colors to any 2 vertices connected by a walked edge, splitting every vertex into these 2 color groups guarantees that every vertex in 1 group has at least 1 real graph edge connecting it to the other group, namely the edge it was walked through. Because every vertex belongs to exactly 1 of these 2 groups, and the groups partition all n vertices between them, the smaller of the 2 groups can never contain more than half of the vertices.

> **A Simple Way to Picture This**
> 
> Picture walking through the graph and alternately painting every new vertex you reach red or blue, whichever paint you did not just use, every vertex ends up standing right next to a differently painted neighbor.

---

## Understand with Examples

### Example: a small densely connected graph

Starting a traversal from 1 vertex in a small, heavily connected graph and alternating colors outward, the starting vertex ends up alone in its own color group while every other vertex directly connected to it lands in the opposite group. Selecting the smaller group, here just the single starting vertex, already satisfies the domination requirement, since every other vertex connects directly back to it.

![Alternating colors along a single traversal always leaves 1 of the 2 resulting groups small enough, while still dominating the rest of the graph.](../images/cf-1176e-cover-it/1786438181688-697185457.png)

*Alternating colors along a single traversal always leaves 1 of the 2 resulting groups small enough, while still dominating the rest of the graph.*

### Example: a longer, more spread out graph

Along a longer chain of connections, the 2 color groups naturally interleave 1 after another, and whichever group ends up smaller is guaranteed to still touch every vertex in the larger group, since consecutive vertices along the traversal always alternate between the 2 groups.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: walking the graph once from any starting vertex, alternating between 2 colors with every step, always assigns opposite colors to the 2 endpoints of any edge used during that walk.  
>   
> Observation 2: every vertex other than the starting 1 reaches the traversal through exactly 1 such walked edge, connecting it to a real neighbor of the opposite color.  
>   
> Observation 3: since every vertex belongs to exactly 1 of the 2 color groups, and together they account for all n vertices, the smaller group can never hold more than half of them.  
>   
> Observation 4: choosing the smaller color group as the answer automatically satisfies the size limit.  
>   
> Observation 5: every vertex left out of this chosen group is, by construction, connected through a real edge to a same colored... no, an oppositely colored neighbor, which is exactly a member of the chosen group, satisfying the domination requirement too.

![Choosing whichever of the 2 traversal based color groups is smaller always satisfies both the size limit and the domination requirement at once.](../images/cf-1176e-cover-it/1786438183749-192814685.png)

*Choosing whichever of the 2 traversal based color groups is smaller always satisfies both the size limit and the domination requirement at once.*

This turns the problem into 1 traversal building a 2 coloring, followed by simply picking the smaller resulting group.

---

## Brute Force Solution

A brute force approach might try every possible selection of at most n divided by 2 vertices directly, checking each one for whether it successfully dominates every remaining vertex.

### Step by step algorithm

- Consider every possible subset of vertices with size at most n divided by 2.
- For each candidate subset, check whether every vertex not included in it has at least 1 neighbor that is included.
- Stop at the first subset found to satisfy this domination requirement.
- Report this subset's size and its members.
- If no subset up to the size limit works, conclude no valid selection exists, though the problem guarantees 1 always does.

![Testing every possible subset of vertices directly repeats work that a single 2 coloring traversal would avoid entirely.](../images/cf-1176e-cover-it/1786438185575-196435043.png)

*Testing every possible subset of vertices directly repeats work that a single 2 coloring traversal would avoid entirely.*

**python**

```python
def brute_force(n, adj):
    from itertools import combinations

    for size in range(1, n // 2 + 1):
        for subset in combinations(range(1, n + 1), size):
            chosen = set(subset)
            if all(v in chosen or (adj[v] & chosen) for v in range(1, n + 1)):
                return list(chosen)
    return []
```

**java**

```java
static List<Integer> bruteForce(int n, Map<Integer, Set<Integer>> adj) {
    // Try every possible subset of vertices up to the size limit,
    // far too slow once the graph grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return new ArrayList<>();
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, unordered_map<int, set<int>>& adj) {
    // Try every possible subset of vertices up to the size limit,
    // far too slow once the graph grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {};
}
```

### Why the code is written this way

- Every possible subset up to the size limit is tried directly, guaranteeing correctness by exhaustive search.
- Checking every vertex's domination status matches the problem's own requirement exactly.
- This approach works correctly on tiny graphs, but the number of possible subsets grows explosively as the graph grows.

---

## Analyze the Brute Force

Trying every possible subset of vertices up to the size limit means the total number of candidates grows combinatorially with the vertex count, which becomes utterly impractical well before any meaningfully sized graph, especially since a single traversal already guarantees a valid answer directly, without needing to search or verify anything afterward.

> **Time and Space Complexity**
> 
> Time: exponential in the number of vertices, from checking every possible subset.  
> Space: O(number of vertices), for tracking a candidate subset.

This motivates building a 2 coloring through a single traversal and simply picking the smaller resulting group.

---

## Optimize the Solution

Perform a single traversal of the graph from any starting vertex, assigning alternating colors as each new vertex is reached. Once every vertex has been colored, count how many belong to each of the 2 colors, and output whichever group is smaller as the final answer.

![A single traversal building a 2 coloring, followed by picking the smaller resulting group, replaces testing every possible subset directly.](../images/cf-1176e-cover-it/1786438187797-60448891.png)

*A single traversal building a 2 coloring, followed by picking the smaller resulting group, replaces testing every possible subset directly.*

- Start the traversal at any vertex, assigning it 1 of 2 colors.
- Visit every neighbor reachable from the current vertex, assigning each newly reached vertex the opposite color of the vertex it was reached from.
- Continue this traversal until every vertex in the graph has been assigned a color.
- Count how many vertices ended up with each of the 2 colors.
- Output whichever color group is smaller, along with its exact members.

---

## Optimized Solution

### Dry run for a small connected graph

Starting the traversal at 1 vertex, every vertex directly reachable from it is colored oppositely, and the traversal continues outward from there, alternating colors with each step. Once finished, comparing the sizes of the 2 resulting color groups and selecting the smaller 1 directly gives a valid answer, satisfying both the size limit and the domination requirement simultaneously.

### Why This Works

Since every vertex other than the traversal's starting point is reached through some real graph edge from an already colored vertex, and this reaching always assigns the opposite color, every vertex is guaranteed a real neighbor of the opposite color, meaning whichever color group ends up unchosen is always fully dominated by the chosen 1, and since the 2 color groups together account for every vertex in the graph, the smaller of the 2 can never exceed half of the total vertex count, satisfying the size requirement automatically.

### Code walkthrough

**python**

```python
from collections import deque

def solve(n, edges):
    adj = {i: [] for i in range(1, n + 1)}
    for u, v in edges:
        adj[u].append(v)
        adj[v].append(u)

    color = {1: 0}
    queue = deque([1])
    while queue:
        u = queue.popleft()
        for v in adj[u]:
            if v not in color:
                color[v] = 1 - color[u]
                queue.append(v)

    group0 = [v for v in range(1, n + 1) if color[v] == 0]
    group1 = [v for v in range(1, n + 1) if color[v] == 1]

    return group0 if len(group0) <= len(group1) else group1
```

**java**

```java
static List<Integer> solve(int n, int[][] edges) {
    List<List<Integer>> adj = new ArrayList<>();
    for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
    for (int[] e : edges) {
        adj.get(e[0]).add(e[1]);
        adj.get(e[1]).add(e[0]);
    }

    int[] color = new int[n + 1];
    Arrays.fill(color, -1);
    color[1] = 0;
    Deque<Integer> queue = new ArrayDeque<>();
    queue.add(1);
    while (!queue.isEmpty()) {
        int u = queue.poll();
        for (int v : adj.get(u)) {
            if (color[v] == -1) {
                color[v] = 1 - color[u];
                queue.add(v);
            }
        }
    }

    List<Integer> group0 = new ArrayList<>(), group1 = new ArrayList<>();
    for (int v = 1; v <= n; v++) {
        if (color[v] == 0) group0.add(v);
        else group1.add(v);
    }
    return group0.size() <= group1.size() ? group0 : group1;
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<pair<int,int>>& edges) {
    vector<vector<int>> adj(n + 1);
    for (auto& [u, v] : edges) {
        adj[u].push_back(v);
        adj[v].push_back(u);
    }

    vector<int> color(n + 1, -1);
    color[1] = 0;
    queue<int> q;
    q.push(1);
    while (!q.empty()) {
        int u = q.front(); q.pop();
        for (int v : adj[u]) {
            if (color[v] == -1) {
                color[v] = 1 - color[u];
                q.push(v);
            }
        }
    }

    vector<int> group0, group1;
    for (int v = 1; v <= n; v++) {
        if (color[v] == 0) group0.push_back(v);
        else group1.push_back(v);
    }
    return group0.size() <= group1.size() ? group0 : group1;
}
```

---

## Further Optimization (If Possible)

Since the traversal visits every vertex and every edge at most once, and the final grouping and comparison take time proportional only to the vertex count, this approach already runs in linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every vertex must be visited at least once to determine its color, so no approach can do better than 1 full traversal of the graph.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every possible subset) | Exponential in the number of vertices | O(number of vertices) | Correct only on tiny graphs, utterly infeasible otherwise. |
| 2 coloring via 1 traversal | O(number of vertices plus number of edges) | O(number of vertices), for the coloring | The expected and correct approach, guaranteeing a valid answer directly. |

---

## Key Takeaways

The core idea is that a simple 2 coloring, built from a single graph traversal, simultaneously guarantees a strong size bound, since the 2 groups always split the vertices roughly in half, and a strong domination property, since every traversal edge connects the 2 differently colored groups directly.

### Common Mistakes

- Forgetting to compare the 2 group sizes and accidentally outputting the larger group instead of the smaller.
- Assuming the graph is a tree and ignoring extra edges, when any connected graph, tree or not, works identically for this coloring approach.
- Miscounting n divided by 2 when the vertex count is odd, forgetting the answer must round down.
- Attempting to search for a minimal or otherwise optimal selection, when any valid selection within the size limit is accepted.

### Edge Cases

| Case | Detail |
|---|---|
| A graph shaped like a star with 1 central vertex | Correctly results in choosing just the central vertex alone, dominating every other vertex directly. |
| A graph that is a simple path | Correctly handled, since the coloring alternates cleanly along the entire path. |
| A densely connected graph with many extra edges | Correctly handled, since extra edges beyond the traversal only ever help domination, never hurt it. |
| The smallest possible graph with just 2 vertices | Correctly results in choosing exactly 1 of the 2 vertices. |

### Interview Tips

This problem rewards recognizing that a simple 2 coloring can be a surprisingly powerful tool, guaranteeing both a size bound and a structural covering property at the same time, without needing any complicated greedy or optimization logic. Clearly explaining why every traversal edge connects the 2 opposite colored groups demonstrates a solid grasp of how graph coloring naturally encodes adjacency guarantees.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the graph were not guaranteed connected, think about how the traversal would need to restart from each separate component to color every vertex.  
>   
> If they say what if you needed the smallest possible dominating set, not just 1 within a loose size bound, think about how this simple coloring approach no longer guarantees optimality, and a fundamentally different technique would be needed.  
>   
> If they say can you also guarantee no 2 chosen vertices are adjacent to each other, think about whether the same 2 coloring already provides that property for free.

### Interview Follow up Questions

- How would this approach change if the graph were not guaranteed to be connected?
- How would you find the smallest possible dominating set, rather than just 1 within half the vertex count?
- What would change if the chosen vertices also needed to form an independent set, with no 2 of them adjacent?
- How would you adapt this approach if the graph could have vertices added or removed dynamically?

### Pattern Connections

- 2 coloring via traversal, a foundational technique whenever a graph's structure needs to be split into 2 groups with guaranteed adjacency properties between them.
- Dominating set construction, a broader family of problems asking for a small vertex subset covering every other vertex through adjacency.
- Pigeonhole sizing arguments, a recurring idea whenever splitting a set into 2 groups guarantees at least 1 of them stays within half the total size.

> **Complexity Summary**
> 
> The 2 coloring via 1 traversal approach runs in O(number of vertices plus number of edges) time, using O(number of vertices) space for the coloring.

---

## Final Summary

- Pattern: 2 coloring via a single graph traversal.
- Core Idea: alternating colors along a traversal always splits the graph into 2 groups, 1 of which stays within half the vertex count while dominating the rest.
- Time: O(number of vertices plus number of edges), from 1 traversal.
- Space: O(number of vertices), for the coloring.
- Most Important Observation: every traversal edge connects the 2 opposite colored groups, guaranteeing full domination between them.
- Interview Difficulty: advanced, a rewarding exercise in recognizing the power of a simple 2 coloring.
- One line memory trick: 2 color the graph with 1 traversal, then output whichever color group is smaller.

---

# Practice in the code editor

## Problem

You are given an undirected unweighted connected graph with n vertices and m edges. There are no self-loops or multiple edges in the graph.

Your task is to choose at most floor(n / 2) vertices so that each vertex that is not chosen is adjacent (connected by an edge) to at least one chosen vertex. It is guaranteed that such a choice exists. You are given several independent queries.

Codeforces accepts any valid choice, but this judge compares your output with one fixed answer, so print exactly the following choice. Compute the BFS distance of every vertex from vertex 1 and split the vertices into those with an even distance and those with an odd distance. If the even set is not larger than the odd set, choose the even set; otherwise choose the odd set. Print the chosen vertices in increasing order.

This choice is always valid: every vertex at distance d >= 1 has a neighbour at distance d - 1, which has the other parity, and vertex 1 has a neighbour at distance 1 because the graph is connected and n >= 2. The smaller of the two sets has at most floor(n / 2) vertices.

Input format: The first line contains an integer t, the number of queries. Each query starts with a line containing two integers n and m. Each of the next m lines contains two integers u and v, an edge between vertices u and v.

Output format: For each query print two lines. The first line contains k, the number of chosen vertices. The second line contains the k chosen vertices in increasing order, separated by spaces.

## Examples

**Example 1**

```
Input:  t = 1, n = 5, m = 4, edges = [[1,2],[2,3],[3,4],[4,5]]
Output: 2
2 4
```

The graph is the path 1-2-3-4-5. The BFS distances from vertex 1 are 0, 1, 2, 3, 4, so the even set is {1, 3, 5} and the odd set is {2, 4}. The odd set is smaller, so we choose 2 and 4. Vertices 1 and 3 are adjacent to 2, and vertex 5 is adjacent to 4.
**Example 2**

```
Input:  t = 1, n = 4, m = 6, edges = [[1,2],[1,3],[1,4],[2,3],[2,4],[3,4]]
Output: 1
1
```

Vertex 1 has distance 0 and all other vertices have distance 1. The even set {1} is smaller than the odd set {2, 3, 4}, so only vertex 1 is chosen, and it is adjacent to every other vertex.
**Example 3**

```
Input:  t = 1, n = 2, m = 1, edges = [[1,2]]
Output: 1
1
```

The even set {1} and the odd set {2} have the same size, so the even set is chosen.

## Constraints

- `1 <= t <= 2 * 10^5`
- `2 <= n <= 2 * 10^5`
- `n - 1 <= m <= min(2 * 10^5, n * (n - 1) / 2)`
- `1 <= u, v <= n, u != v`
- `The graph is connected and has no self-loops or multiple edges`
- `The sum of m over all queries does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Alternating colors along a single graph traversal always splits vertices into 2 groups.

</details>

<details><summary>Hint 2</summary>

Every traversal edge connects the 2 opposite colored groups, guaranteeing domination.

</details>

<details><summary>Hint 3</summary>

The smaller of the 2 groups always contains at most floor(n/2) vertices.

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
        int n = sc.nextInt(), m = sc.nextInt();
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
for (let i = 1; i <= m; i++) edges.push(lines[i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
1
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
1
1
```

