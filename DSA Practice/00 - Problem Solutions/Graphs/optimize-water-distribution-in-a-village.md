# Optimize Water Distribution in a Village

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: graphs, minimum spanning tree, kruskal, union find, virtual node · Category: Graphs

> Brute force to optimized: trying every subset of pipes versus one minimum spanning tree over the houses plus a virtual water source.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/optimize-water-distribution-in-a-village  
Code editor: https://algorithmxlr8.io/solve-dsa/optimize-water-distribution-in-a-village

## 1. Problem Statement

**Problem Summary:** Every house needs water, either from its own well (cost wells[i - 1]) or through pipes from a house that has water. Pipes connect pairs of houses at given costs. Return the minimum total cost so that all houses are supplied.

| Aspect | Detail |
|---|---|
| Input | n houses, the well cost of each house, and pipes [house1, house2, cost] |
| Output | The minimum total cost to supply water to every house |
| Key Insight | Add a virtual node 0 with an edge of cost wells[i - 1] to house i; the answer is the minimum spanning tree of the n + 1 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Supply all" with "minimum total cost" over pipes | Minimum spanning tree |
| A cost per node (well) plus costs per edge (pipe) | Turn the node cost into an edge to a virtual node |
| Up to 10^4 houses and 10^4 pipes | Kruskal in O((n + m) log(n + m)) |

---

## 3. Understand the Problem

If we fix which pipes to lay, the houses split into groups connected by pipes, and each group needs exactly one well, the cheapest one in the group. Choosing wells and pipes together sounds hard, but there is a neat trick. Imagine a water source node 0 and treat building a well in house i as laying a pipe from node 0 to house i with cost wells[i - 1]. A house has water exactly when it is connected to node 0. So the question becomes: connect all n + 1 nodes as cheaply as possible, which is a minimum spanning tree.

> **Analogy: The Underground Reservoir**
> 
> Picture a huge reservoir under the village. Drilling a well in a house is like laying a private pipe from the reservoir to that house, and drilling costs differ from house to house. Ordinary pipes link two houses. Once wells are seen as pipes to the reservoir, you only need the cheapest network that links the reservoir and all the houses.

---

## 4. Understand with Examples

### Example: n = 3, wells = [1,2,2], pipes = [[1,2,1],[2,3,1]]

Edges: 0-1 (1), 0-2 (2), 0-3 (2), 1-2 (1), 2-3 (1). The minimum spanning tree takes 0-1, 1-2 and 2-3 for a total of 3: one well in house 1 and two pipes.

### Example: n = 2, wells = [1,1], pipes = [[1,2,1],[1,2,2]]

Edges: 0-1 (1), 0-2 (1), 1-2 (1), 1-2 (2). Any two of the three edges of cost 1 connect all three nodes, so the total is 2. The pipe of cost 2 is never needed.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Every group of houses connected by pipes needs at least one well, and one cheapest well per group is enough.  
>   
> Observation 2: A well in house i behaves exactly like an edge from a virtual source 0 to house i.  
>   
> Observation 3: All houses have water exactly when all n + 1 nodes are connected, so the cheapest plan is a minimum spanning tree with n edges.

So Kruskal on the n well edges plus the m pipe edges solves it.

---

## 6. Brute Force Solution

Try every subset of pipes to lay. The chosen pipes split the houses into connected groups. Each group needs one well, and the cheapest choice is the smallest well cost inside that group. The cost of a subset is the sum of its pipes plus the cheapest well of every group. Return the minimum over all subsets.

**python**

```python
def min_cost_to_supply_water(n, wells, pipes):
    m = len(pipes)
    best = float("inf")
    for mask in range(1 << m):
        group = list(range(n + 1))
        cost = 0
        for j in range(m):
            if mask >> j & 1:
                a, b, c = pipes[j]
                cost += c
                old, new = group[a], group[b]
                if old != new:
                    group = [new if g == old else g for g in group]
        cheapest = {}
        for i in range(1, n + 1):
            cheapest[group[i]] = min(cheapest.get(group[i], float("inf")), wells[i - 1])
        best = min(best, cost + sum(cheapest.values()))
    return best
```

**java**

```java
import java.util.*;

class Solution {
    public int minCostToSupplyWater(int n, int[] wells, int[][] pipes) {
        int m = pipes.length, best = Integer.MAX_VALUE;
        for (int mask = 0; mask < (1 << m); mask++) {
            int[] group = new int[n + 1];
            for (int i = 0; i <= n; i++) group[i] = i;
            int cost = 0;
            for (int j = 0; j < m; j++) {
                if ((mask >> j & 1) == 0) continue;
                cost += pipes[j][2];
                int from = group[pipes[j][0]], to = group[pipes[j][1]];
                if (from == to) continue;
                for (int i = 1; i <= n; i++) if (group[i] == from) group[i] = to;
            }
            int[] cheapest = new int[n + 1];
            Arrays.fill(cheapest, Integer.MAX_VALUE);
            for (int i = 1; i <= n; i++) cheapest[group[i]] = Math.min(cheapest[group[i]], wells[i - 1]);
            for (int i = 1; i <= n; i++) if (cheapest[i] != Integer.MAX_VALUE) cost += cheapest[i];
            best = Math.min(best, cost);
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
    int minCostToSupplyWater(int n, vector<int>& wells, vector<vector<int>>& pipes) {
        int m = pipes.size(), best = INT_MAX;
        for (int mask = 0; mask < (1 << m); mask++) {
            vector<int> group(n + 1);
            iota(group.begin(), group.end(), 0);
            int cost = 0;
            for (int j = 0; j < m; j++) {
                if (!(mask >> j & 1)) continue;
                cost += pipes[j][2];
                int from = group[pipes[j][0]], to = group[pipes[j][1]];
                if (from == to) continue;
                for (int i = 1; i <= n; i++) if (group[i] == from) group[i] = to;
            }
            vector<int> cheapest(n + 1, INT_MAX);
            for (int i = 1; i <= n; i++) cheapest[group[i]] = min(cheapest[group[i]], wells[i - 1]);
            for (int i = 1; i <= n; i++) if (cheapest[i] != INT_MAX) cost += cheapest[i];
            best = min(best, cost);
        }
        return best;
    }
};
```

### Why the code is written this way

- Any valid plan lays some subset of pipes, and for that subset the cheapest valid wells are one cheapest well per group, so the optimal plan is among the ones we price.
- A group with no well would have no water, so at least one well per group is required.
- A second well in a group is never needed, because the pipes already carry water inside the group.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^m * m * n), since merging two group labels costs O(n) per chosen pipe.  
> **Space:** O(n) for the group labels.

**Limitation:** the number of subsets is 2^m and m can be 10^4. It also treats wells and pipes as different things, while they can be merged into one list of edges.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Add the virtual node 0. For each house i create the edge (0, i, wells[i - 1]), and keep every pipe as an edge between two houses. Now run Kruskal on all n + m edges: sort them by cost and use union find over nodes 0 to n to take an edge only when it joins two different sets. Every taken edge from node 0 is a well and every other taken edge is a pipe. Stop after n edges are taken, because a tree on n + 1 nodes has n edges. Node 0 is joined to every house, so the graph is always connected and a full tree always exists.

A virtual source node turns the problem into a minimum spanning tree, solved by Kruskal in O((n + m) log(n + m)).

---

## 9. Optimized Solution

### Dry run for n = 5, wells = [10,10,10,10,10], pipes = [[1,2,1],[2,3,1],[4,5,1],[3,4,20]]

| Edge (sorted) | Meaning | Same set? | Action | Total | Edges used |
|---|---|---|---|---|---|
| (1, 2, 1) | pipe 1-2 | no | take | 1 | 1 |
| (2, 3, 1) | pipe 2-3 | no | take | 2 | 2 |
| (4, 5, 1) | pipe 4-5 | no | take | 3 | 3 |
| (0, 1, 10) | well in house 1 | no | take, houses 1, 2, 3 now have water | 13 | 4 |
| (0, 2, 10) | well in house 2 | yes | skip | 13 | 4 |
| (0, 3, 10) | well in house 3 | yes | skip | 13 | 4 |
| (0, 4, 10) | well in house 4 | no | take, houses 4 and 5 now have water; n = 5 edges, stop | 23 | 5 |

**python**

```python
def min_cost_to_supply_water(n, wells, pipes):
    edges = [(0, i + 1, w) for i, w in enumerate(wells)]
    edges += [(a, b, c) for a, b, c in pipes]
    edges.sort(key=lambda e: e[2])
    parent = list(range(n + 1))
    size = [1] * (n + 1)

    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    total = used = 0
    for a, b, cost in edges:
        ra, rb = find(a), find(b)
        if ra == rb:
            continue
        if size[ra] < size[rb]:
            ra, rb = rb, ra
        parent[rb] = ra
        size[ra] += size[rb]
        total += cost
        used += 1
        if used == n:
            break
    return total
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

    public int minCostToSupplyWater(int n, int[] wells, int[][] pipes) {
        int[][] edges = new int[n + pipes.length][];
        for (int i = 0; i < n; i++) edges[i] = new int[]{0, i + 1, wells[i]};
        for (int j = 0; j < pipes.length; j++) edges[n + j] = pipes[j];
        Arrays.sort(edges, (x, y) -> Integer.compare(x[2], y[2]));
        parent = new int[n + 1];
        size = new int[n + 1];
        for (int i = 0; i <= n; i++) {
            parent[i] = i;
            size[i] = 1;
        }
        int total = 0, used = 0;
        for (int[] e : edges) {
            if (unite(e[0], e[1])) {
                total += e[2];
                used++;
                if (used == n) break;
            }
        }
        return total;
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
    int minCostToSupplyWater(int n, vector<int>& wells, vector<vector<int>>& pipes) {
        vector<array<int, 3>> edges;
        for (int i = 0; i < n; i++) edges.push_back({0, i + 1, wells[i]});
        for (auto& p : pipes) edges.push_back({p[0], p[1], p[2]});
        sort(edges.begin(), edges.end(), [](const array<int, 3>& x, const array<int, 3>& y) { return x[2] < y[2]; });
        parent.resize(n + 1);
        iota(parent.begin(), parent.end(), 0);
        sz.assign(n + 1, 1);
        int total = 0, used = 0;
        for (auto& e : edges) {
            if (unite(e[0], e[1])) {
                total += e[2];
                used++;
                if (used == n) break;
            }
        }
        return total;
    }
};
```

### Why This Works

A plan supplies every house exactly when every house is connected to node 0 through chosen edges, where an edge to node 0 means a well and any other edge means a pipe. Any connected choice can be trimmed to a spanning tree without raising the cost, since all costs are non-negative. So the cheapest plan is a minimum spanning tree of the n + 1 nodes, and Kruskal finds one by the cut property: the cheapest edge that joins two different sets is always safe to take.

> **Time and Space Complexity**
> 
> **Time:** O((n + m) log(n + m)) for sorting the n + m edges, plus near constant time per union find operation.  
> **Space:** O(n + m) for the edge list and the union find arrays.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Every subset of pipes, cheapest well per group | O(2^m * m * n) | O(n) | Only for a few pipes. |
| Prim's algorithm from the virtual node | O((n + m) log(n + m)) | O(n + m) | Equally good. |
| Kruskal with a virtual node | O((n + m) log(n + m)) | O(n + m) | Recommended. |

---

## 11. Key Takeaways

When nodes have their own cost on top of edge costs, add a virtual node and turn each node cost into an edge to it. An ordinary minimum spanning tree then solves the whole problem.

### Common Mistakes

- Running an MST over the houses only and forgetting the wells.
- Building only the single cheapest well and piping everything to it, even when a second well is cheaper than a long pipe.
- Stopping after n - 1 edges, while n + 1 nodes need n edges.
- Indexing wells by the house label directly instead of wells[i - 1].

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Every well costs 0 | 0, a well in each house is free. |
| Cheap pipes connect all houses | One well in the house with the cheapest well and pipes to everyone else. |
| Every well is cheaper than every pipe | A well in every house and no pipes. |
| Several pipes between the same two houses | At most the cheapest one is used. |
| Two groups joined only by an expensive pipe | Two wells, one per group, when that is cheaper than the pipe. |

### Interview Tips

Introduce the virtual node in one sentence, like "a well is just a pipe to a hidden source". Once the interviewer agrees, the rest is a standard MST and you can write Kruskal from memory.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"some houses already have water"**, think: give those houses a well cost of 0, or merge them with node 0 before Kruskal starts.

### Interview Follow-up Questions

- How would you report which houses get wells and which pipes are laid?
- How would you solve it with Prim's algorithm starting from the virtual node?
- What if a pipe could only carry water in one direction?

### Pattern Connections

- Connecting Cities With Minimum Cost (plain MST with Kruskal).
- Min Cost to Connect All Points (MST on a complete graph).
- Find Critical and Pseudo-Critical Edges in Minimum Spanning Tree (deeper MST reasoning).

> **Complexity Summary**
> 
> Trying every subset of pipes is exponential. Kruskal over the n well edges and the m pipe edges takes O((n + m) log(n + m)) time and O(n + m) space.

---

## 12. Final Summary

- **Pattern:** minimum spanning tree with a virtual node.
- **Step 1:** add edges (0, i, wells[i - 1]) next to the pipe edges.
- **Step 2:** run Kruskal with union find over nodes 0 to n and stop after n edges.
- **Time:** O((n + m) log(n + m)); **Space:** O(n + m).

---

# Practice in the code editor

## Problem

There are n houses in a village. We want to supply water for all the houses by building wells and laying pipes.

For each house i, we can either build a well inside it directly with cost wells[i - 1] (note the -1 due to 0-indexing), or pipe in water from another well to it. The costs to lay pipes between houses are given by the array pipes where each pipes[j] = [house1j, house2j, costj] represents the cost to connect house1j and house2j together using a pipe. Connections are bidirectional.

Return the minimum total cost to supply water to all houses.

A house has water if it has its own well, or if it is connected through laid pipes, possibly passing through other houses, to a house that has a well. There may be more than one pipe option between the same two houses, with different costs.

Input format: the first line is n. The second line has the n values of wells. The third line is m, the number of pipes. Each of the next m lines has three integers house1j, house2j and costj.

Output format: a single integer, the minimum total cost to supply water to all houses.

## Examples

**Example 1**

```
Input:  n = 3, wells = [1,2,2], pipes = [[1,2,1],[2,3,1]]
Output: 3
```

The best strategy is to build a well in the first house with cost 1 and connect the other houses to it with cost 2 so the total cost is 3.
**Example 2**

```
Input:  n = 2, wells = [1,1], pipes = [[1,2,1],[1,2,2]]
Output: 2
```

We can supply water with cost two using one of the three options: Option 1: build a well inside house 1 with cost 1 and a well inside house 2 with cost 1, so the total cost is 2. Option 2: build a well inside house 1 with cost 1 and connect house 2 with house 1 with cost 1, so the total cost is 2. Option 3: build a well inside house 2 with cost 1 and connect house 1 with house 2 with cost 1, so the total cost is 2. Note that we can connect houses 1 and 2 with cost 1 or with cost 2 but we will always choose the cheapest option.

## Constraints

- `2 <= n <= 10^4`
- `wells.length == n`
- `0 <= wells[i] <= 10^5`
- `1 <= pipes.length <= 10^4`
- `pipes[j].length == 3`
- `1 <= house1j, house2j <= n`
- `0 <= costj <= 10^5`
- `house1j != house2j`

## Hints

<details><summary>Hint 1</summary>

Model houses as nodes and pipes as weighted edges. How can building a well be expressed in the same graph?

</details>

<details><summary>Hint 2</summary>

Add a virtual node 0 and connect it to house i with an edge of cost wells[i - 1]. A house has water exactly when it is connected to node 0.

</details>

<details><summary>Hint 3</summary>

Now the answer is the minimum spanning tree of the n + 1 nodes, for example with Kruskal and union find.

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
3
1 2 2
2
1 2 1
2 3 1
```

Expected output:

```
3
```
**Test 2**

Input:

```
2
1 1
2
1 2 1
1 2 2
```

Expected output:

```
2
```

