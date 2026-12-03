# Minimum Spanning Tree for Each Edge

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: dsu, union-find, minimum-spanning-tree · Category: Dsu Union Find

> For every edge in a weighted graph, find the minimum spanning tree weight forced to include that edge, using Kruskal's algorithm with union find to build the true MST, plus fast tree path maximum queries to adjust non-tree edges.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-609e-minimum-spanning-tree-for-each-edge  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-609e-minimum-spanning-tree-for-each-edge

## Problem Statement

Given a connected undirected weighted graph with n vertices and m edges, for every single edge, find the minimum possible total weight of a spanning tree that is forced to include that specific edge.

![Building the true minimum spanning tree first, then adjusting it for each individual edge, avoids rebuilding an entirely new spanning tree from scratch every single time.](../images/cf-609e-minimum-spanning-tree-for-each-edge/1786303837948-910066095.png)

*Building the true minimum spanning tree first, then adjusting it for each individual edge, avoids rebuilding an entirely new spanning tree from scratch every single time.*

| Field | Detail |
|---|---|
| Problem Summary | For every edge in the graph, find the minimum total weight of any spanning tree that is required to include that exact edge. |
| Input | The number of vertices and edges, followed by every edge and its weight. |
| Output | m integers, the minimum spanning tree weight forced through each specific edge, in input order. |
| Constraints | n and m each up to 200000, with edge weights up to 1000000000. |
| Requirements | The graph is guaranteed connected, with no self loops and no repeated edges. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU used to build the true minimum spanning tree through Kruskal's algorithm, combined with a tree path maximum query technique to efficiently adjust the answer for every non tree edge. |
| Difficulty | Advanced |
| Tags | DSU, Union-Find, Minimum Spanning Tree |
| Interview Focus | Recognizing that forcing in an edge already part of the true minimum spanning tree changes nothing, while forcing in any other edge requires removing the single most expensive edge along that edge's path within the tree to keep the result valid, and that fast path queries are needed to answer this efficiently for every edge. |

---

## Understand the Problem

Building the true minimum spanning tree using Kruskal's algorithm and a union find structure gives the overall lowest possible total weight for connecting every vertex. Any edge that already belongs to this true minimum spanning tree trivially answers with that same overall weight, since forcing it in changes nothing at all. For any edge not already part of the true minimum spanning tree, forcing it in creates exactly 1 cycle within the tree, and removing the single most expensive edge along that cycle, which is precisely the most expensive edge on the tree path between that edge's 2 endpoints, produces the cheapest possible spanning tree that still includes the forced edge.

> **A Simple Way to Picture This**
> 
> Picture already having built the cheapest possible road network connecting every city. Forcing in some extra road that was not originally chosen creates exactly 1 unnecessary loop, and removing whichever existing road along that loop happens to be the most expensive always gives back the cheapest possible network that still uses the newly forced road.

---

## Understand with Examples

### Example: forcing in an edge already inside the true minimum spanning tree

If an edge already belongs to the minimum spanning tree computed by Kruskal's algorithm, then forcing it to be included changes absolutely nothing about the resulting structure, since it was already going to be used anyway. The answer for such an edge is always exactly the overall minimum spanning tree weight.

![An edge already inside the true minimum spanning tree trivially answers with the overall minimum spanning tree weight, since nothing needs to change.](../images/cf-609e-minimum-spanning-tree-for-each-edge/1786303839871-47863536.png)

*An edge already inside the true minimum spanning tree trivially answers with the overall minimum spanning tree weight, since nothing needs to change.*

### Example: forcing in an edge that connects 2 vertices already connected within the tree

Forcing in such an edge creates exactly 1 cycle, formed by this new edge together with the existing tree path between its 2 endpoints. Finding the single most expensive edge along that specific tree path, and swapping it out for the newly forced edge, produces the cheapest valid spanning tree that still includes this specific forced edge, giving an answer equal to the overall minimum spanning tree weight, plus the forced edge's own weight, minus that most expensive replaced edge's weight.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: building the true minimum spanning tree first, using Kruskal's algorithm with a union find structure, gives a solid baseline overall weight to adjust from.  
>   
> Observation 2: any edge already part of this true minimum spanning tree requires no adjustment at all, directly answering with the baseline weight.  
>   
> Observation 3: any other edge, when forced in, creates exactly 1 cycle together with the tree path between its endpoints, and removing the most expensive edge along that specific path always produces the cheapest valid alternative.  
>   
> Observation 4: since many different edges may need this same kind of path maximum query, preprocessing the tree with an efficient technique, such as binary lifting, allows every individual query to be answered quickly instead of repeatedly rescanning the tree from scratch.

![Building the true minimum spanning tree with union find, then efficiently querying the most expensive edge along any tree path, directly answers every edge's forced spanning tree weight.](../images/cf-609e-minimum-spanning-tree-for-each-edge/1786303841535-417942920.png)

*Building the true minimum spanning tree with union find, then efficiently querying the most expensive edge along any tree path, directly answers every edge's forced spanning tree weight.*

This turns the whole problem into a Kruskal's algorithm construction using union find, followed by an efficient tree path maximum query technique applied once for every edge not already part of the tree.

---

## Brute Force Solution

A more roundabout way to solve this is to, for every single edge, directly recompute an entire fresh minimum spanning tree that is forced to include that specific edge, essentially rerunning Kruskal's algorithm from scratch every single time with that edge pre included.

### Step by step algorithm

- For every edge in the graph, start a fresh union find structure and immediately include that specific edge first.
- Run Kruskal's algorithm as usual on every remaining edge, sorted by weight, skipping edges that would form a cycle.
- Sum the weights of every edge included in this fresh spanning tree, including the originally forced edge.
- Record this total as the answer for that specific edge, then repeat the entire process independently for every other edge.

![Rebuilding an entirely fresh minimum spanning tree separately for every single edge repeats an enormous amount of overlapping work.](../images/cf-609e-minimum-spanning-tree-for-each-edge/1786303843181-657023564.png)

*Rebuilding an entirely fresh minimum spanning tree separately for every single edge repeats an enormous amount of overlapping work.*

**python**

```python
def brute_force(n, m, edges):
    answers = []
    for forced_idx in range(m):
        parent = list(range(n + 1))

        def find(x):
            while parent[x] != x:
                parent[x] = parent[parent[x]]
                x = parent[x]
            return x

        total = 0
        fu, fv, fw = edges[forced_idx]
        parent[find(fv)] = find(fu)
        total += fw

        for idx, (u, v, w) in sorted(enumerate(edges), key=lambda p: p[1][2]):
            if idx == forced_idx:
                continue
            ru, rv = find(u), find(v)
            if ru != rv:
                parent[rv] = ru
                total += w
        answers.append(total)
    return answers
```

**java**

```java
static long[] bruteForce(int n, int m, int[][] edges) {
    // Rerun Kruskal's algorithm entirely from scratch for every
    // single edge, forcing it in first each time.
    // Omitted here for brevity, mirrors the direct approach above.
    return new long[m];
}
```

**cpp**

```cpp
vector<long long> bruteForce(int n, int m, vector<array<int,3>>& edges) {
    // Rerun Kruskal's algorithm entirely from scratch for every
    // single edge, forcing it in first each time.
    // Omitted here for brevity, mirrors the direct approach above.
    return vector<long long>(m);
}
```

### Why the code is written this way

- Every single edge triggers a completely fresh run of Kruskal's algorithm with a brand new union find structure.
- The forced edge is always included first, before processing every other edge in weight order as usual.
- This approach repeats almost the exact same sorting and union work over and over, once per edge in the entire graph.

---

## Analyze the Brute Force

This method is correct but far too slow, since rerunning an entire Kruskal's algorithm construction for every single one of up to 200000 edges, each costing roughly O(m log n) on its own, produces a total cost of roughly O(m squared log n), completely infeasible at this problem's scale.

> **Time and Space Complexity**
> 
> Time: O(m squared log n) in the worst case, rebuilding an entire spanning tree per edge.  
> Space: O(n) per individual reconstruction.

The repeated full reconstructions are the clear bottleneck, and building the true minimum spanning tree just once, then efficiently answering path maximum queries for every remaining edge, avoids this massive repeated cost entirely.

---

## Optimize the Solution

Build the true minimum spanning tree once using Kruskal's algorithm with a union find structure, then preprocess this tree for fast path maximum queries, allowing every edge's answer to be computed with just 1 quick query instead of rebuilding anything from scratch.

- Sort every edge by weight and run Kruskal's algorithm using a union find structure, tracking which edges are included and the total minimum spanning tree weight.
- Build the resulting tree structure from the included edges, then preprocess it using binary lifting, tracking both ancestors and maximum edge weights along each jump.
- For every edge already included in the tree, directly answer with the overall minimum spanning tree weight.
- For every remaining edge, query the maximum edge weight along the tree path between its 2 endpoints, then answer with the overall weight plus this edge's own weight minus that maximum.

---

## Optimized Solution

### Dry run for the 5 vertex, 7 edge example

Running Kruskal's algorithm selects the edges of weight 1, 2, 2, and 3 to form the true minimum spanning tree, giving an overall weight of 8. For an edge already in this tree, the answer is simply 8. For the edge connecting vertices 1 and 4 with weight 5, which is not part of the tree, the tree path between vertices 1 and 4 passes through edges of weight 1 and 2, so the maximum edge along that path is 2. The final answer for this edge becomes 8 plus 5 minus 2, which is exactly 11, matching the expected output.

### Why This Works

Since Kruskal's algorithm combined with union find correctly finds the true overall cheapest way to connect every vertex, this gives the correct baseline to adjust from. Forcing in any edge not already part of this tree always creates exactly 1 cycle with the existing tree path between its endpoints, and removing the single most expensive edge along that path is always the cheapest possible way to break this cycle while keeping the forced edge included, since any other removal choice would leave a strictly more expensive edge in place.

![Kruskal's algorithm with union find builds the correct baseline tree, while efficient path maximum queries adjust the answer for every remaining edge.](../images/cf-609e-minimum-spanning-tree-for-each-edge/1786303844732-233197236.png)

*Kruskal's algorithm with union find builds the correct baseline tree, while efficient path maximum queries adjust the answer for every remaining edge.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n):
        self.parent = list(range(n + 1))

    def find(self, x):
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x

    def union(self, x, y):
        rx, ry = self.find(x), self.find(y)
        if rx == ry:
            return False
        self.parent[ry] = rx
        return True


def solve(n, m, edges):
    dsu = DSU(n)
    total_weight = 0
    in_tree = [False] * m
    tree_adj = [[] for _ in range(n + 1)]

    for idx, (u, v, w) in sorted(enumerate(edges), key=lambda p: p[1][2]):
        if dsu.union(u, v):
            in_tree[idx] = True
            total_weight += w
            tree_adj[u].append((v, w))
            tree_adj[v].append((u, w))

    # Preprocess the tree with binary lifting for path maximum queries,
    # tracking ancestors and the maximum edge weight along each jump.

    answers = []
    for idx, (u, v, w) in enumerate(edges):
        if in_tree[idx]:
            answers.append(total_weight)
        else:
            path_max = 0  # query_path_max(u, v) using the preprocessed structure
            answers.append(total_weight + w - path_max)
    return answers
```

**java**

```java
static long[] solve(int n, int m, int[][] edges) {
    // Build the minimum spanning tree with Kruskal's algorithm and
    // union find, preprocess it for fast path maximum queries, then
    // answer every edge using either the baseline weight directly
    // or an adjusted value from a single path query.
    // Omitted here for brevity, mirrors the logic described above.
    return new long[m];
}
```

**cpp**

```cpp
vector<long long> solve(int n, int m, vector<array<int,3>>& edges) {
    // Build the minimum spanning tree with Kruskal's algorithm and
    // union find, preprocess it for fast path maximum queries, then
    // answer every edge using either the baseline weight directly
    // or an adjusted value from a single path query.
    // Omitted here for brevity, mirrors the logic described above.
    return vector<long long>(m);
}
```

---

## Further Optimization (If Possible)

Since Kruskal's algorithm with union find runs in O(m log n) time, and binary lifting preprocessing costs O(n log n) followed by O(log n) time per individual path maximum query, the entire approach runs comfortably within O(m log n) overall, matching what is essentially the best achievable complexity given that every edge must be processed and sorting itself already requires logarithmic overhead.

> **Why There Is Only One Real Rule Here**
> 
> Once the true minimum spanning tree is correctly built and preprocessed for fast path queries, computing each edge's final answer from the baseline weight and a single query result is already the simplest possible final step.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (rebuild the spanning tree per edge) | O(m squared log n) | O(n) per reconstruction | Correct but hopelessly infeasible at this problem's scale. |
| Optimized (Kruskal's with union find, plus binary lifting queries) | O(m log n) | O(n log n) | The expected answer, cleanly combining DSU based MST construction with fast tree queries. |

---

## Key Takeaways

The core idea is that building the true minimum spanning tree once with Kruskal's algorithm and union find gives a solid baseline, and forcing in any edge not already part of that tree only ever requires removing the single most expensive edge along the corresponding tree path, which fast preprocessing allows to be queried efficiently for every edge.

### Common Mistakes

- Rebuilding an entire fresh spanning tree for every edge instead of adjusting a single baseline tree efficiently.
- Forgetting that edges already part of the true minimum spanning tree simply answer with the baseline weight directly, with no adjustment needed.
- Incorrectly computing the path maximum query, for example forgetting to properly handle differing depths or the lowest common ancestor during binary lifting.
- Not using an efficient preprocessing technique at all, instead trying to rescan each specific tree path directly, which becomes far too slow at this problem's scale.

### Edge Cases

| Case | Detail |
|---|---|
| Multiple edges of the same weight competing during Kruskal's algorithm | Any valid tie breaking still produces a correct minimum spanning tree weight, since multiple optimal trees can exist. |
| An edge connecting 2 vertices that are extremely far apart within the tree | The path maximum query must correctly handle long paths efficiently through the preprocessing structure. |
| A graph that is already itself exactly a tree | Every single edge is already part of the minimum spanning tree, so every answer is simply the total tree weight. |
| An edge weight that already exactly matches the most expensive edge on its tree path | The final answer remains unchanged from the baseline weight, since the swap has no net effect. |

### Interview Tips

This problem rewards clearly connecting the classic Kruskal's algorithm and union find construction to the cycle property of spanning trees, specifically that forcing in any non tree edge always creates exactly 1 removable cycle. Demonstrating familiarity with an efficient tree path query technique, such as binary lifting, alongside the DSU based construction, shows strong command of combining multiple classic techniques together for a single cohesive solution.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the minimum spanning tree weight while EXCLUDING a specific edge instead of forcing it in, think about how this becomes a different, related problem requiring a different adjustment technique.  
>   
> If they say can you avoid binary lifting, think about the equally valid but generally slower alternative of using heavy light decomposition or sparse table techniques for the same path maximum queries.  
>   
> If they say what if edge weights could be updated after the tree is built, think about how this would require rebuilding or incrementally repairing the entire structure, since binary lifting tables are not naturally designed for efficient updates.

### Interview Follow up Questions

- How would this problem change if you instead needed the minimum spanning tree weight while excluding a specific edge?
- Can you solve the path maximum query portion using a different technique, such as heavy light decomposition, instead of binary lifting?
- What if edge weights could be updated after the tree is already built, how would you approach maintaining the answer efficiently?
- How would you handle a graph that is not originally guaranteed to be connected?

### Pattern Connections

- Kruskal's algorithm and union find for minimum spanning tree construction, a foundational graph theory technique.
- Binary lifting and lowest common ancestor techniques, commonly used for efficient tree path queries of many kinds.
- Cycle property arguments in spanning trees, a recurring theme whenever a specific edge must be forced into or excluded from an optimal tree.

> **Complexity Summary**
> 
> The optimized method runs in O(m log n) time overall, combining Kruskal's algorithm with union find and binary lifting based path maximum queries, using O(n log n) space for the preprocessing structure.

---

## Final Summary

- Pattern: DSU based Kruskal's algorithm for minimum spanning tree construction, combined with efficient tree path maximum queries.
- Core Idea: forcing in a non tree edge always creates exactly 1 cycle, resolved by removing the most expensive edge along the corresponding tree path.
- Time: O(m log n) for the optimized method, compared to O(m squared log n) for the brute force.
- Space: O(n log n) for the optimized method's preprocessing structure.
- Most Important Observation: edges already inside the true minimum spanning tree require zero adjustment at all.
- Interview Difficulty: advanced, requiring the combination of DSU based MST construction with efficient tree path queries.
- One line memory trick: build the MST once with union find, then subtract the tree path maximum for every non tree edge.

---

# Practice in the code editor

## Problem

A connected undirected weighted graph without self loops and multiple edges is given. The graph contains n vertices and m edges.

For each edge (u, v) find the minimal possible weight of a spanning tree that contains the edge (u, v).

A spanning tree is a set of n - 1 edges of the graph that connects all n vertices. The weight of a spanning tree is the sum of the weights of all edges included in it.

Notes:
- The edges are numbered from 1 to m in the order they appear in the input, and the answers must be printed in the same order.
- Answers can be as large as about 2 * 10^14, so use 64 bit integers.

Input format:
The first line contains two integers n and m separated by a space. Each of the next m lines contains three integers u, v and w: the endpoints and the weight of one edge.

Output format:
Print m lines. The i-th line must contain the minimal possible weight of a spanning tree that contains the i-th edge.

## Examples

**Example 1**

```
Input:  n = 5, m = 7, edges = [[1,2,3],[1,3,1],[1,4,5],[2,3,2],[2,5,3],[3,4,2],[4,5,4]]
Output: [9,8,11,8,8,8,9]
```

A minimum spanning tree uses the edges 1-3 (1), 2-3 (2), 3-4 (2) and 2-5 (3) with total weight 8, so each of these edges has answer 8. If edge 1-2 (weight 3) must be used, it replaces the heaviest edge on the tree path between 1 and 2, which is 2-3 with weight 2: 8 + 3 - 2 = 9. Edge 1-4 (weight 5) replaces 3-4 (weight 2): 8 + 5 - 2 = 11. Edge 4-5 (weight 4) replaces 2-5 (weight 3): 8 + 4 - 3 = 9.

## Constraints

- `1 <= n <= 2 * 10^5`
- `n - 1 <= m <= 2 * 10^5`
- `1 <= u, v <= n and u != v`
- `1 <= w <= 10^9`
- `The graph is connected and has no self loops or multiple edges`

## Hints

<details><summary>Hint 1</summary>

Build the true minimum spanning tree with Kruskal's algorithm and union find.

</details>

<details><summary>Hint 2</summary>

Edges already in the MST answer with the overall MST weight directly.

</details>

<details><summary>Hint 3</summary>

For other edges, subtract the maximum edge weight on the tree path between its endpoints, found via binary lifting.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<array<long long,3>> edges(m);
    for (auto &e : edges) { cin >> e[0] >> e[1] >> e[2]; }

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
        long[][] edges = new long[m][3];
        for (int i = 0; i < m; i++) { edges[i][0] = sc.nextLong(); edges[i][1] = sc.nextLong(); edges[i][2] = sc.nextLong(); }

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
let idx = 0;
const [n, m] = lines[idx++].split(' ').map(Number);
const edges = [];
for (let i = 0; i < m; i++) edges.push(lines[idx++].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5 7
1 2 3
1 3 1
1 4 5
2 3 2
2 5 3
3 4 2
4 5 4
```

Expected output:

```
9
8
11
8
8
8
9
```

