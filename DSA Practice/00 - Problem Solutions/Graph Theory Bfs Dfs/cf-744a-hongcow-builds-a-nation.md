# Hongcow Builds A Nation

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: graph-theory, dfs, union-find · Category: Graph Theory Bfs Dfs

> Find the maximum edges addable to a graph while keeping every pair of government nodes disconnected, using connected component analysis and a convexity based merge into the largest government group.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-744a-hongcow-builds-a-nation  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-744a-hongcow-builds-a-nation

## Problem Statement

A world is modeled as an undirected graph with a given number of nodes and edges, where a specific subset of nodes are each home to a different government. The graph is guaranteed to already be stable, meaning no path exists between any 2 different government nodes. Find the maximum number of additional edges that can be added while keeping the graph stable, meaning still no path is ever allowed to exist between any 2 different government nodes.

![Every connected component containing a government node must remain permanently separated from every other government's component, but can otherwise be freely filled in with as many internal connections as possible.](../images/cf-744a-hongcow-builds-a-nation/1786345796867-808001584.png)

*Every connected component containing a government node must remain permanently separated from every other government's component, but can otherwise be freely filled in with as many internal connections as possible.*

| Field | Detail |
|---|---|
| Problem Summary | Find the maximum number of edges addable to a graph while keeping every pair of government nodes permanently disconnected from each other. |
| Input | The number of nodes, edges, and governments, the government node identities, and the existing edges. |
| Output | A single integer, the maximum number of additional edges that can be added. |
| Constraints | Up to 1000 nodes and up to 1e5 edges, with the given graph already guaranteed to be stable. |
| Requirements | No path may ever exist between 2 different government nodes, though any other connections within a permanently separated group are freely allowed. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Connected component analysis combined with a convexity based greedy merge, since components not containing any government node can be freely merged into any single government group, and merging all of them into the single largest government group always maximizes the total number of possible internal connections. |
| Difficulty | Intermediate |
| Tags | Graph Theory, DFS, Union Find |
| Interview Focus | Recognizing that every connected component already containing a government node can be turned into a fully complete clique without ever violating the separation requirement, that every other free component with no government node can be merged into exactly 1 chosen government group, and that concentrating every free component into the single largest government group always maximizes the total number of possible connections, following directly from the convex nature of the complete graph edge count formula. |

---

## Understand the Problem

Since no path is ever allowed between 2 different government nodes, every connected component already containing a government node must remain forever separate from every other government's component. Within any single such component, however, there is no restriction at all on how densely connected it becomes, meaning it can always be turned into a fully complete clique, connecting every single pair of its own nodes directly. Any connected component containing no government node at all is completely free to be merged into exactly 1 chosen government's group, since doing so never creates a path between 2 different governments. To maximize the total number of edges, every 1 of these free components should be merged into whichever single government group is already the largest, since the complete graph edge count formula grows in a way that always favors concentrating extra nodes into the largest existing group rather than spreading them out.

> **A Simple Way to Picture This**
> 
> Picture every government's own territory as eventually becoming a fully paved, completely interconnected region, with every unclaimed, government free region getting absorbed entirely into whichever government's territory is already the biggest, since piling extra land onto the biggest territory always creates more possible connections overall than spreading it out evenly.

---

## Understand with Examples

### Example: 4 nodes, 1 edge, 2 governments at nodes 1 and 3

Node 1 and node 2 are already connected, forming a government component of size 2, while node 3 forms its own government component of size 1, and node 4 forms a free component of size 1 with no government at all. Merging the free node 4 into the larger government component containing nodes 1 and 2 gives a final government territory of size 3, capable of holding 3 total connections, while the other government territory of size 1 holds 0 connections. Subtracting the already existing 1 edge from this total of 3 gives a final answer of 2, matching the expected result.

![Merging every government free component into the single largest government territory, then completing every territory into a full clique, maximizes the total number of possible connections.](../images/cf-744a-hongcow-builds-a-nation/1786345798959-616908000.png)

*Merging every government free component into the single largest government territory, then completing every territory into a full clique, maximizes the total number of possible connections.*

### Example: 3 nodes, 3 edges, 1 government at node 2, already forming a complete triangle

All 3 nodes are already fully interconnected into 1 single complete triangle, containing the only government node. Since this component is already a complete clique with no room for any further connections, and there are no other components to merge in at all, the final answer is 0, matching the expected result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every connected component already containing a government node can always be turned into a fully complete clique, since there is no restriction at all on connections within a single permanently separated group.  
>   
> Observation 2: every connected component containing no government node at all is completely free to be absorbed into exactly 1 chosen government's group without ever violating the separation requirement.  
>   
> Observation 3: the number of possible connections within a complete clique of a given size grows according to a specific convex formula, meaning larger groups gain disproportionately more possible connections per additional node than smaller groups do.  
>   
> Observation 4: because of this convex growth, concentrating every single free component into whichever government group is already the largest always produces the maximum possible total number of connections, compared to distributing free components across multiple government groups.  
>   
> Observation 5: computing the total possible connections after this optimal merging, then subtracting the number of edges already present, directly gives the maximum number of additional edges that can be added.

![The convex growth of the complete clique edge count formula guarantees that concentrating every free component into the single largest government group always maximizes the total number of possible connections.](../images/cf-744a-hongcow-builds-a-nation/1786345800666-492822114.png)

*The convex growth of the complete clique edge count formula guarantees that concentrating every free component into the single largest government group always maximizes the total number of possible connections.*

This turns the problem into finding every connected component's size and whether it contains a government node, then computing the optimal total connection count after merging every free component into the single largest government group.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible way of assigning each government free component to 1 of the several government groups, computing the resulting total connection count for every possible assignment and tracking the best one found.

### Step by step algorithm

- Determine every connected component's size and whether it contains a government node.
- Generate every possible way of assigning each government free component to exactly 1 of the government groups.
- For every generated assignment, compute the resulting total number of possible connections across every resulting group.
- Track the assignment producing the highest total connection count, then subtract the number of already existing edges to get the final answer.

![Trying every possible way of assigning government free components to government groups works correctly but scales exponentially with the number of free components, becoming completely impractical for larger inputs.](../images/cf-744a-hongcow-builds-a-nation/1786345802234-953889653.png)

*Trying every possible way of assigning government free components to government groups works correctly but scales exponentially with the number of free components, becoming completely impractical for larger inputs.*

**python**

```python
from itertools import product
from math import comb

def brute_force(special_sizes, free_sizes, m):
    k = len(special_sizes)
    best = -1
    for assignment in product(range(k), repeat=len(free_sizes)):
        sizes = list(special_sizes)
        for i, group in enumerate(assignment):
            sizes[group] += free_sizes[i]
        total = sum(comb(s, 2) for s in sizes)
        best = max(best, total)
    return best - m
```

**java**

```java
static long bruteForce(int[] specialSizes, int[] freeSizes, int m) {
    // Try every possible assignment of free components to
    // government groups, tracking the best total connections.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

**cpp**

```cpp
long long bruteForce(vector<int>& specialSizes, vector<int>& freeSizes, int m) {
    // Try every possible assignment of free components to
    // government groups, tracking the best total connections.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

### Why the code is written this way

- Every possible way of assigning each free component to 1 of the government groups is generated explicitly.
- The resulting total connection count is computed directly for every generated assignment.
- The best total found across every assignment is tracked and used to compute the final answer.

---

## Analyze the Brute Force

This method is correct, but trying every possible assignment of free components to government groups leads to a running time that scales exponentially with the number of free components, which becomes completely impractical given this problem's limits on the number of nodes and edges.

> **Time and Space Complexity**
> 
> Time: O(number of government groups raised to the power of the free component count), from trying every possible assignment.  
> Space: O(component count) for tracking component sizes.

Since concentrating every free component into the single largest government group is always provably optimal, there is no need to ever try every possible distribution of free components across the government groups.

---

## Optimize the Solution

Find every connected component using a union find structure or graph traversal, separate the components into government groups and government free groups, merge every government free group's size into the single largest government group, then compute the total possible connections and subtract the existing edge count.

- Use a union find structure or a graph traversal to determine every connected component and its size.
- Separate the components into those containing a government node and those that do not.
- Add the combined size of every government free component to whichever government group already has the largest size.
- Compute the total number of possible connections across every resulting group using the complete clique formula, then subtract the number of already existing edges.

---

## Optimized Solution

### Dry run for 4 nodes, 1 edge, governments at nodes 1 and 3

The connected components are a government group of size 2 containing node 1, a government group of size 1 containing node 3, and a government free group of size 1 containing node 4. Merging the government free group's size of 1 into the larger government group of size 2 gives a final size of 3 for that group, contributing 3 possible connections, while the other government group of size 1 contributes 0 possible connections. Summing these gives 3 total possible connections, and subtracting the 1 already existing edge gives a final answer of 2, matching the expected result.

### Why This Works

Since every government free component can be merged into any single chosen government group without ever violating the separation requirement, and the complete clique connection count formula grows convexly with group size, concentrating every free component into the single largest government group always produces at least as many total possible connections as any alternative distribution. Computing this optimal total and subtracting the already existing edges therefore correctly gives the true maximum number of additional edges that can be added.

![Concentrating every government free component into the single largest government group, following the convex growth of the complete clique formula, always maximizes the total number of possible connections.](../images/cf-744a-hongcow-builds-a-nation/1786345803757-981544470.png)

*Concentrating every government free component into the single largest government group, following the convex growth of the complete clique formula, always maximizes the total number of possible connections.*

### Code walkthrough

**python**

```python
def solve(n, edges, gov):
    parent = list(range(n + 1))

    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[ra] = rb

    for a, b in edges:
        union(a, b)

    from collections import defaultdict
    size = defaultdict(int)
    for i in range(1, n + 1):
        size[find(i)] += 1

    gov_roots = set(find(g) for g in gov)
    special_sizes = [size[r] for r in gov_roots]
    free_total = sum(size[r] for r in size if r not in gov_roots)

    max_special = max(special_sizes)
    special_sizes.remove(max_special)

    total_after = (max_special + free_total) * (max_special + free_total - 1) // 2
    for s in special_sizes:
        total_after += s * (s - 1) // 2

    return total_after - len(edges)
```

**java**

```java
static long solve(int n, int[][] edges, int[] gov) {
    int[] parent = new int[n + 1];
    for (int i = 0; i <= n; i++) parent[i] = i;
    for (int[] e : edges) union(parent, e[0], e[1]);

    Map<Integer, Long> size = new HashMap<>();
    for (int i = 1; i <= n; i++) size.merge(find(parent, i), 1L, Long::sum);

    Set<Integer> govRoots = new HashSet<>();
    for (int g : gov) govRoots.add(find(parent, g));

    List<Long> specialSizes = new ArrayList<>();
    long freeTotal = 0;
    for (int root : size.keySet()) {
        if (govRoots.contains(root)) specialSizes.add(size.get(root));
        else freeTotal += size.get(root);
    }

    long maxSpecial = Collections.max(specialSizes);
    specialSizes.remove(maxSpecial);

    long total = (maxSpecial + freeTotal) * (maxSpecial + freeTotal - 1) / 2;
    for (long s : specialSizes) total += s * (s - 1) / 2;

    return total - edges.length;
}

static int find(int[] parent, int x) {
    while (parent[x] != x) { parent[x] = parent[parent[x]]; x = parent[x]; }
    return x;
}

static void union(int[] parent, int a, int b) {
    int ra = find(parent, a), rb = find(parent, b);
    if (ra != rb) parent[ra] = rb;
}
```

**cpp**

```cpp
vector<int> parent;

int find(int x) {
    while (parent[x] != x) { parent[x] = parent[parent[x]]; x = parent[x]; }
    return x;
}

void unite(int a, int b) {
    int ra = find(a), rb = find(b);
    if (ra != rb) parent[ra] = rb;
}

long long solve(int n, vector<pair<int,int>>& edges, vector<int>& gov) {
    parent.resize(n + 1);
    iota(parent.begin(), parent.end(), 0);
    for (auto& [a, b] : edges) unite(a, b);

    unordered_map<int, long long> size;
    for (int i = 1; i <= n; i++) size[find(i)]++;

    unordered_set<int> govRoots;
    for (int g : gov) govRoots.insert(find(g));

    vector<long long> specialSizes;
    long long freeTotal = 0;
    for (auto& [root, s] : size) {
        if (govRoots.count(root)) specialSizes.push_back(s);
        else freeTotal += s;
    }

    long long maxSpecial = *max_element(specialSizes.begin(), specialSizes.end());
    long long total = (maxSpecial + freeTotal) * (maxSpecial + freeTotal - 1) / 2;
    bool removed = false;
    for (long long s : specialSizes) {
        if (!removed && s == maxSpecial) { removed = true; continue; }
        total += s * (s - 1) / 2;
    }

    return total - (long long)edges.size();
}
```

---

## Further Optimization (If Possible)

Since finding every connected component using union find with path compression takes time very close to linear in the number of nodes and edges, and computing the final total afterward takes only a single additional linear pass, this approach already runs in nearly linear time, matching the theoretical lower bound since every node and edge must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every connected component's size and government status is correctly determined, merging every free component into the single largest government group is already the simplest and fastest possible way to reach the exact optimal total.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every free component assignment) | O(government count to the power of free component count) | O(component count) | Correct but completely impractical given the problem's constraints. |
| Optimized (merge free components into the largest government group) | O((node count plus edge count) times inverse Ackermann) | O(node count) | The expected answer, exploiting the convex growth of the complete clique edge count formula. |

---

## Key Takeaways

The core idea is that every government free component can be merged into any single chosen government group without violating the separation requirement, and the convex growth of the complete clique edge count formula guarantees that concentrating every free component into the single largest government group always maximizes the total number of possible connections.

### Common Mistakes

- Attempting to distribute government free components evenly or arbitrarily across multiple government groups, missing the true optimum from concentrating them into the single largest group.
- Forgetting to subtract the number of already existing edges from the computed total possible connections to get the actual number of additional edges.
- Using an inefficient method to find connected components, risking a much slower running time on larger inputs.
- Forgetting that components without any government node are completely free to merge into any single government group, not restricted to staying separate.

### Edge Cases

| Case | Detail |
|---|---|
| No government free components present at all | Correctly handled, since each government group simply becomes its own complete clique independently. |
| A single government present with every node already in 1 connected component | Correctly handled, since merging simply completes that single component into a full clique. |
| A government component already forming a complete clique with no other components to merge | Correctly gives an answer of 0, since no further edges can possibly be added. |
| Multiple government free components of varying sizes | Correctly handled, since their combined total size is what matters, regardless of how many separate free components they originally formed. |

### Interview Tips

This problem rewards recognizing that graph stability constraints translate directly into a component based grouping problem, and that a classical convexity argument then determines the truly optimal way to merge unconstrained groups into the existing constrained ones. Clearly explaining why concentrating free components into the single largest group is always at least as good as any other distribution demonstrates a rigorous, proof backed greedy argument.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were a limit on how many nodes could be merged into any single government group, think about how the clean convexity based greedy would need to be replaced with a more careful bounded allocation strategy.  
>   
> If they say can you prove the convexity argument rigorously, think about comparing the total connection count of 2 candidate allocations directly using the algebraic expansion of the complete clique formula.  
>   
> If they say what if additional edges also needed to satisfy some extra constraint beyond simple stability, think about how the clean formula based approach would need to be reconsidered to accommodate that extra requirement.

### Interview Follow up Questions

- Can you rigorously prove why concentrating free components into the single largest government group is always optimal?
- How would this approach need to change if there were a limit on how many nodes could be merged into any single government group?
- What would happen to this approach if additional edges also needed to satisfy some extra constraint beyond basic stability?
- Why are government free components completely unrestricted in which single government group they can be merged into?

### Pattern Connections

- Connected component analysis using union find, a foundational technique across countless graph theory problems involving grouping and reachability.
- Convexity based greedy allocation, a broadly reusable technique whenever a resource must be distributed among groups to maximize a convex objective function.
- Complete clique edge counting, a recurring building block whenever a problem involves maximizing internal connections within an unrestricted subgroup.

> **Complexity Summary**
> 
> The optimized method runs in nearly linear time using union find with path compression, with O(node count) additional space for the component tracking.

---

## Final Summary

- Pattern: connected component analysis combined with a convexity based greedy merge into the single largest government group.
- Core Idea: government free components can be merged into any single chosen government group, and concentrating them all into the largest one always maximizes total possible connections.
- Time: O((node count plus edge count) times inverse Ackermann) for the optimized union find approach, compared to an exponential brute force assignment search.
- Space: O(node count) for the union find and component size tracking.
- Most Important Observation: the convex growth of the complete clique edge count formula guarantees concentrating free components into the largest group is always at least as good as any other distribution.
- Interview Difficulty: intermediate, combining connected component analysis with a nontrivial convexity based greedy proof.
- One line memory trick: merge every government free component's size into the single largest government group, then sum complete clique edge counts and subtract existing edges.

---

# Practice in the code editor

## Problem

Hongcow is ruler of the world. As ruler of the world, he wants to make it easier for people to travel by road within their own countries.

The world can be modeled as an undirected graph with n nodes and m edges. k of the nodes are home to the governments of the k countries that make up the world.

There is at most one edge connecting any two nodes and no edge connects a node to itself. Furthermore, for any two nodes corresponding to governments, there is no path between those two nodes. Any graph that satisfies all of these conditions is stable.

Hongcow wants to add as many edges as possible to the graph while keeping it stable. Determine the maximum number of edges Hongcow can add.

Notes:
- After adding edges the graph must still have no self loops, no multiple edges, and no path between any two government nodes.
- Nodes that are not connected to any government may be joined to any one country, but never to two different countries.

Input format:
The first line contains three integers n, m and k separated by spaces. The second line contains k distinct integers c_1, c_2, ..., c_k, the nodes that are home to the governments. Each of the next m lines contains two integers u and v, meaning there is an edge between nodes u and v. The given graph is guaranteed to be stable.

Output format:
Print a single integer, the maximum number of edges Hongcow can add to the graph while keeping it stable.

## Examples

**Example 1**

```
Input:  n = 4, m = 1, k = 2, c = [1,3], edges = [[1,2]]
Output: 2
```

The governments are at nodes 1 and 3. Node 4 belongs to no country, so join it to the larger country {1, 2} by adding the edges 1-4 and 2-4. Node 3 must stay separate from that country, so no more edges can be added. The answer is 2.
**Example 2**

```
Input:  n = 3, m = 3, k = 1, c = [2], edges = [[1,2],[1,3],[2,3]]
Output: 0
```

Every pair of nodes is already joined by an edge, so no edge can be added without creating a multiple edge.

## Constraints

- `1 <= n <= 1000`
- `0 <= m <= 10^5`
- `1 <= k <= n`
- `1 <= c_i <= n and all c_i are distinct`
- `1 <= u, v <= n`
- `The given graph is stable`

## Hints

<details><summary>Hint 1</summary>

Every component with a government node can become a complete clique.

</details>

<details><summary>Hint 2</summary>

Components without a government node can be merged into any single government group.

</details>

<details><summary>Hint 3</summary>

Merging all free components into the single largest government group always maximizes total connections.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m, k;
    cin >> n >> m >> k;
    vector<int> gov(k);
    for (auto &g : gov) cin >> g;
    vector<pair<int,int>> edges(m);
    for (auto &e : edges) cin >> e.first >> e.second;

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
        int n = sc.nextInt(), m = sc.nextInt(), k = sc.nextInt();
        int[] gov = new int[k];
        for (int i = 0; i < k; i++) gov[i] = sc.nextInt();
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
    n, m, k = map(int, input().split())
    gov = list(map(int, input().split()))
    edges = [tuple(map(int, input().split())) for _ in range(m)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, m, k] = lines[idx++].split(' ').map(Number);
const gov = lines[idx++].split(' ').map(Number);
const edges = [];
for (let i = 0; i < m; i++) edges.push(lines[idx++].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4 1 2
1 3
1 2
```

Expected output:

```
2
```
**Test 2**

Input:

```
3 3 1
2
1 2
1 3
2 3
```

Expected output:

```
0
```

