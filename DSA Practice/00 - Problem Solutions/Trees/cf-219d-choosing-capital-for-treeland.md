# Choosing Capital for Treeland

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: trees, dynamic-programming, dfs-recursion · Category: Trees

> Choose a capital city minimizing road reversals so every other city becomes reachable, using re-rooting to adjust only the single connecting road per step.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-219d-choosing-capital-for-treeland  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-219d-choosing-capital-for-treeland

## Problem Statement

There are n cities connected by exactly n minus 1 one way directed roads, forming a tree shape if the direction of every road were ignored. Choose 1 city as the capital so that every other city can be reached from it by following the roads in their given direction, reversing as few road directions as necessary. Report the minimum number of roads that must be reversed, along with every city that could serve as the capital while achieving this minimum, listed in increasing order.

![Choosing a capital city and reversing as few roads as possible so every other city becomes reachable from it is the goal here.](../images/cf-219d-choosing-capital-for-treeland/1786438702604-792649711.png)

*Choosing a capital city and reversing as few roads as possible so every other city becomes reachable from it is the goal here.*

| Field | Detail |
|---|---|
| Problem Summary | Choose a capital city minimizing the number of road reversals needed so every other city is reachable from it, and list every city achieving this minimum. |
| Input | The number of cities, followed by each directed road. |
| Output | The minimum number of reversals needed, followed by every city achieving it, in increasing order. |
| Constraints | The number of cities can be large enough that recomputing every candidate capital's cost from scratch is far too slow. |
| Requirements | Ignoring road directions, the road network always forms a connected tree shape. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Re-rooting tree dynamic programming, recognizing that moving the candidate capital across a single road only ever changes that 1 road's own contribution to the total reversal count, letting every candidate's cost be derived from its neighbor's already known cost. |
| Difficulty | Advanced |
| Tags | Trees, Dynamic Programming, DFS/Recursion |
| Interview Focus | Recognizing that shifting a root choice by 1 step across a tree edge often only affects that single edge's own local contribution, letting every possible root be evaluated efficiently through reused computation. |

---

## Understand the Problem

Since the underlying road network forms a tree once directions are ignored, fixing any 1 city as the capital and walking outward from it visits every road exactly once, either in its already correct direction, contributing nothing to the reversal count, or against its direction, requiring exactly 1 reversal. Moving the candidate capital from 1 city to a directly connected neighbor only changes how that single connecting road is walked, since it is the only road whose role as pointing toward versus away from the capital actually flips.

> **A Simple Way to Picture This**
> 
> Picture standing at a candidate capital and shining a light outward along every road, roads already pointing away from you cost nothing, while roads pointing back toward you each cost 1 to turn around, moving next door only relights the 1 road connecting you to your new spot.

---

## Understand with Examples

### Example: a star shaped network pointing inward

With 3 outer cities each having a road pointing directly into a central city, choosing the central city as capital requires reversing all 3 roads, since every 1 currently points the wrong way, while choosing any outer city as capital only requires reversing 2 roads, since the road connecting it to the center already flows outward correctly.

![Moving the candidate capital across a single road only changes that road's own contribution, letting every candidate's cost be computed efficiently from its neighbor's.](../images/cf-219d-choosing-capital-for-treeland/1786438704904-514531573.png)

*Moving the candidate capital across a single road only changes that road's own contribution, letting every candidate's cost be computed efficiently from its neighbor's.*

### Example: why shifting the capital only changes 1 road

When the capital shifts from a city to 1 of its direct neighbors, every other road in the network is still being walked in exactly the same direction relative to the tree's shape as before, since only the connecting road between the old and new capital actually reverses its role from pointing away to pointing toward, or the other way around.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: fixing any 1 city as capital and walking outward through the tree visits every road exactly once, contributing 0 if it already points outward, or 1 if it needs reversing.  
>   
> Observation 2: computing this total cost for some 1 starting capital with a single walk gives a solid baseline.  
>   
> Observation 3: moving the candidate capital to a directly connected neighbor only changes the role of the single road connecting them, since every other road's relative direction in the tree stays the same.  
>   
> Observation 4: if that connecting road already contributed 0 to the original capital's cost, it must contribute 1 once the neighbor becomes capital instead, and if it contributed 1, it becomes 0 instead.  
>   
> Observation 5: propagating this single road adjustment outward from the initial capital to every other city computes every possible candidate's true cost efficiently.

![Adjusting only the single connecting road's contribution when shifting the candidate capital to a neighbor lets every city's true cost be computed from 1 initial walk.](../images/cf-219d-choosing-capital-for-treeland/1786438706724-316919937.png)

*Adjusting only the single connecting road's contribution when shifting the candidate capital to a neighbor lets every city's true cost be computed from 1 initial walk.*

This turns the problem into 1 initial walk computing a baseline cost, followed by a second pass adjusting it outward city by city.

---

## Brute Force Solution

A brute force approach might, for every possible candidate capital separately, walk the entire road network from scratch, counting how many roads point against the direction needed to reach every other city.

### Step by step algorithm

- For each possible candidate capital, start a fresh walk from it across the underlying tree shape.
- For every road encountered during this walk, check whether it points in the direction being walked or against it.
- Count 1 reversal for every road found pointing against the walk's direction.
- Record this candidate's total reversal count once the walk finishes covering every city.
- Repeat this entire process independently for every possible candidate capital.

![Recomputing every candidate capital's cost from scratch repeats work that reusing a neighbor's already known cost would avoid entirely.](../images/cf-219d-choosing-capital-for-treeland/1786438708490-145013013.png)

*Recomputing every candidate capital's cost from scratch repeats work that reusing a neighbor's already known cost would avoid entirely.*

**python**

```python
def brute_force(n, adj):
    best = None
    winners = []

    for candidate in range(1, n + 1):
        visited = {candidate}
        stack = [candidate]
        total = 0
        while stack:
            u = stack.pop()
            for v, needs_flip in adj[u]:
                if v not in visited:
                    visited.add(v)
                    total += needs_flip
                    stack.append(v)
        if best is None or total < best:
            best = total
            winners = [candidate]
        elif total == best:
            winners.append(candidate)

    return best, sorted(winners)
```

**java**

```java
static int[] bruteForce(int n, Map<Integer, List<int[]>> adj) {
    // Recompute every candidate capital's cost from scratch,
    // far too slow once the network grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return new int[]{0};
}
```

**cpp**

```cpp
pair<int, vector<int>> bruteForce(int n, unordered_map<int, vector<pair<int,int>>>& adj) {
    // Recompute every candidate capital's cost from scratch,
    // far too slow once the network grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {0, {}};
}
```

### Why the code is written this way

- Every possible candidate capital is checked directly, guaranteeing correctness by exhaustive recomputation.
- Walking the entire tree from each candidate matches the problem's own reachability requirement exactly.
- This approach works correctly, but recomputing the entire walk from scratch for every candidate repeats an enormous amount of shared work once the network grows large.

---

## Analyze the Brute Force

Recomputing every candidate capital's cost from scratch means the total work grows with the number of candidates multiplied by the size of the network, which becomes impractical once the network grows large, especially since neighboring candidates share almost their entire cost computation, differing only in the single road directly connecting them.

> **Time and Space Complexity**
> 
> Time: O(number of cities squared), from a full walk per candidate.  
> Space: O(number of cities), for a single walk's visited tracking.

This motivates computing 1 initial baseline cost, then adjusting it outward city by city using the single changed road each time.

---

## Optimize the Solution

Compute the total reversal cost for 1 fixed starting capital using a single walk across the underlying tree. Then, propagating outward from that starting capital, compute every other city's true cost by adjusting the starting city's cost using only the single road connecting them, flipping its contribution between 0 and 1 as appropriate.

![Computing 1 baseline cost and adjusting it outward by a single road at a time replaces recomputing every candidate's cost from scratch.](../images/cf-219d-choosing-capital-for-treeland/1786438710120-761337851.png)

*Computing 1 baseline cost and adjusting it outward by a single road at a time replaces recomputing every candidate's cost from scratch.*

- Build the underlying tree structure once, recording for each road whether traversing it in a given direction matches or requires reversing.
- Compute the total reversal cost for 1 fixed starting capital using a single walk, summing every road's contribution along the way.
- Propagate outward from this starting capital, and for each directly connected neighbor, compute its own cost by flipping the contribution of just the single road connecting them.
- Continue this propagation outward until every city's true cost has been computed.
- Find the smallest cost found across every city, and report every city achieving it.

---

## Optimized Solution

### Dry run for the earlier 4 city star example

Starting with city 4, the central hub, as the initial capital, every 1 of its 3 roads points inward against the needed outward direction, giving a starting cost of 3. Propagating outward to city 1, the single road connecting city 4 and city 1 flips its contribution from 1 to 0, giving city 1 a cost of 3 minus 1 equals 2. The same adjustment applies independently to cities 2 and 3, each also reaching a cost of 2, matching the earlier walkthrough exactly.

### Why This Works

Since the underlying network is a tree once directions are ignored, moving the candidate capital across any single road only changes that specific road's role from pointing toward the old capital to pointing away from the new 1, or the reverse, while every other road's relationship to the overall tree shape stays completely unchanged, so adjusting only that 1 road's contribution when propagating outward correctly and efficiently computes every possible candidate capital's true reversal cost using only information already known from its neighbor.

### Code walkthrough

**python**

```python
def solve(n, directed_edges):
    from collections import defaultdict

    adj = defaultdict(list)
    for a, b in directed_edges:
        adj[a].append((b, 0))
        adj[b].append((a, 1))

    parent = {1: -1}
    order = [1]
    stack, visited = [1], {1}
    edge_cost_to_child = {}
    while stack:
        u = stack.pop()
        for v, cost_here in adj[u]:
            if v not in visited:
                visited.add(v)
                parent[v] = u
                edge_cost_to_child[v] = cost_here
                order.append(v)
                stack.append(v)

    base_cost = sum(edge_cost_to_child[v] for v in order if v != 1)

    cost = {1: base_cost}
    for v in order[1:]:
        p = parent[v]
        c = edge_cost_to_child[v]
        cost[v] = cost[p] + (1 - c) - c

    best = min(cost.values())
    winners = sorted(v for v in range(1, n + 1) if cost[v] == best)
    return best, winners
```

**java**

```java
static int[] parent;
static int[] edgeCostToChild;
static int[] order;
static int orderSize;

static int[] solve(int n, int[][] edges) {
    List<List<int[]>> adj = new ArrayList<>();
    for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
    for (int[] e : edges) {
        adj.get(e[0]).add(new int[]{e[1], 0});
        adj.get(e[1]).add(new int[]{e[0], 1});
    }

    parent = new int[n + 1];
    Arrays.fill(parent, -2);
    parent[1] = -1;
    edgeCostToChild = new int[n + 1];
    boolean[] visited = new boolean[n + 1];
    visited[1] = true;
    order = new int[n];
    orderSize = 0;
    Deque<Integer> stack = new ArrayDeque<>();
    stack.push(1);
    while (!stack.isEmpty()) {
        int u = stack.pop();
        order[orderSize++] = u;
        for (int[] edge : adj.get(u)) {
            int v = edge[0], c = edge[1];
            if (!visited[v]) {
                visited[v] = true;
                parent[v] = u;
                edgeCostToChild[v] = c;
                stack.push(v);
            }
        }
    }

    int baseCost = 0;
    for (int i = 1; i < orderSize; i++) baseCost += edgeCostToChild[order[i]];

    int[] cost = new int[n + 1];
    cost[1] = baseCost;
    for (int i = 1; i < orderSize; i++) {
        int v = order[i], p = parent[v], c = edgeCostToChild[v];
        cost[v] = cost[p] + (1 - c) - c;
    }

    int best = Integer.MAX_VALUE;
    for (int v = 1; v <= n; v++) best = Math.min(best, cost[v]);
    return new int[]{best};
}
```

**cpp**

```cpp
pair<int, vector<int>> solve(int n, vector<pair<int,int>>& edges) {
    vector<vector<pair<int,int>>> adj(n + 1);
    for (auto& [a, b] : edges) {
        adj[a].push_back({b, 0});
        adj[b].push_back({a, 1});
    }

    vector<int> parent(n + 1, -2), edgeCostToChild(n + 1, 0);
    parent[1] = -1;
    vector<bool> visited(n + 1, false);
    visited[1] = true;
    vector<int> order = {1};
    vector<int> stack = {1};
    while (!stack.empty()) {
        int u = stack.back(); stack.pop_back();
        for (auto& [v, c] : adj[u]) {
            if (!visited[v]) {
                visited[v] = true;
                parent[v] = u;
                edgeCostToChild[v] = c;
                order.push_back(v);
                stack.push_back(v);
            }
        }
    }

    int baseCost = 0;
    for (size_t i = 1; i < order.size(); i++) baseCost += edgeCostToChild[order[i]];

    vector<int> cost(n + 1);
    cost[1] = baseCost;
    for (size_t i = 1; i < order.size(); i++) {
        int v = order[i], p = parent[v], c = edgeCostToChild[v];
        cost[v] = cost[p] + (1 - c) - c;
    }

    int best = *min_element(cost.begin() + 1, cost.end());
    vector<int> winners;
    for (int v = 1; v <= n; v++) if (cost[v] == best) winners.push_back(v);
    return {best, winners};
}
```

---

## Further Optimization (If Possible)

Since the initial walk and the outward propagation each visit every city and every road exactly once, this approach already runs in linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every road must be examined at least once to determine its contribution to the baseline cost, so no approach can skip fewer than 1 full pass over the network.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every candidate from scratch) | O(number of cities squared) | O(number of cities) | Correct but far too slow once the network grows large. |
| Re-rooting with a single road adjustment | O(number of cities) | O(number of cities), for the cost and traversal tracking | The expected and correct approach, reusing shared computation across every candidate. |

---

## Key Takeaways

The core idea is that shifting a candidate capital across a single road only ever changes that 1 road's own contribution to the total reversal count, letting every possible candidate's cost be derived efficiently from an already computed neighbor's cost.

### Common Mistakes

- Recomputing the entire walk from scratch for every candidate instead of reusing the single road adjustment.
- Getting the direction of the adjustment backward, forgetting that a road contributing 0 becomes 1 and vice versa when the capital shifts across it.
- Forgetting to collect every city achieving the minimum cost, reporting only 1 when several might tie.
- Mixing up which endpoint of a directed road corresponds to which contribution value when building the initial tree structure.

### Edge Cases

| Case | Detail |
|---|---|
| Every road already pointing outward from a single city | Correctly results in a minimum cost of 0, achieved uniquely at that city. |
| A star network with every road pointing into the center | Correctly results in every outer city tying for the minimum, each needing 1 fewer reversal than the center. |
| The smallest possible network with just 2 cities | Correctly results in a minimum cost of 0, achieved at whichever city the single road already points away from. |
| A long chain of roads all pointing the same direction | Correctly results in a minimum cost of 0, achieved uniquely at the chain's starting city. |

### Interview Tips

This problem rewards recognizing re-rooting as the natural technique whenever a per candidate cost needs to be evaluated for every possible root of a tree. Clearly explaining why shifting the root across a single edge only changes that edge's own local contribution demonstrates a strong grasp of this reusable computation pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if some roads were already 2 way instead of strictly 1 way, think about how those roads would simply never need reversing, always contributing 0 to any candidate's cost.  
>   
> If they say what if you needed the actual set of roads to reverse for a specific capital, not just the count, think about how the walk itself already identifies exactly which roads point the wrong way.  
>   
> If they say can you answer this efficiently if road directions could be updated later, think about which parts of the baseline and propagated costs would need to be recomputed after such a change.

### Interview Follow up Questions

- How would this approach change if some roads were already 2 way instead of strictly directed?
- How would you report the actual list of roads needing reversal for a specific chosen capital?
- What would change if road directions could be updated dynamically between queries?
- How would you adapt this approach if multiple separate road networks needed to be considered together?

### Pattern Connections

- Re-rooting dynamic programming, a foundational technique whenever a per candidate cost needs efficient evaluation across every possible root of a tree.
- Single edge adjustment propagation, a recurring idea whenever shifting a reference point by 1 step only changes a small, local piece of a larger computation.
- Directed tree reachability, a broader family of problems reasoning about which vertices are reachable given a mix of directed and potentially reversible edges.

> **Complexity Summary**
> 
> The re-rooting with a single road adjustment approach runs in O(number of cities) time, using O(number of cities) space for the cost and traversal tracking.

---

## Final Summary

- Pattern: re-rooting tree dynamic programming with a single edge adjustment per step.
- Core Idea: shifting the candidate capital across 1 road only changes that road's own contribution to the total reversal count.
- Time: O(number of cities), from 1 initial walk and 1 propagation pass.
- Space: O(number of cities), for the cost and traversal tracking.
- Most Important Observation: every road other than the 1 directly connecting old and new capital keeps exactly the same relative direction.
- Interview Difficulty: advanced, a rewarding exercise in reusing shared computation across every possible root choice.
- One line memory trick: compute 1 city's cost directly, then flip just the connecting road's contribution to get each neighbor's cost.

---

# Practice in the code editor

## Problem

The country Treeland consists of n cities, some pairs of which are connected by one way roads. There are exactly n - 1 roads, and if the directions of the roads are ignored, one can get from any city to any other one.

The council of the elders has decided to choose the capital of Treeland from one of the cities. After the capital is chosen, some roads may have to be inversed (reversed in direction) so that it is possible to get from the capital to every other city along the roads, respecting their directions.

The elders want to choose the capital so that the number of roads that need to be inversed is as small as possible. Find the minimum possible number of inversions and all the cities that can be chosen as the capital with that number of inversions.

Input format: The first line contains an integer n, the number of cities. Each of the next n - 1 lines contains two integers s_i and t_i, meaning there is a road directed from city s_i to city t_i. Cities are numbered from 1 to n.

Output format: On the first line print the minimum number of roads that must be inversed. On the second line print all cities that can be chosen as the capital with this number of inversions, in increasing order, separated by spaces.

## Examples

**Example 1**

```
Input:  n = 4, roads = [[1, 4], [2, 4], [3, 4]]
Output: 2
1 2 3
```

If city 1 is the capital, it reaches city 4 directly, but the roads 2 -> 4 and 3 -> 4 must be inversed to reach cities 2 and 3: 2 inversions. Cities 2 and 3 also need 2 inversions, while city 4 needs all 3 roads inversed. So the minimum is 2, achieved by cities 1, 2 and 3.
**Example 2**

```
Input:  n = 3, roads = [[2, 1], [2, 3]]
Output: 0
2
```

From city 2 both other cities can be reached without changing anything, so the minimum is 0 and city 2 is the only capital that achieves it.
**Example 3**

```
Input:  n = 2, roads = [[1, 2]]
Output: 0
1
```

City 1 reaches city 2 with no inversion, while city 2 would need the road reversed. The answer is 0 inversions with capital 1.

## Constraints

- `2 <= n <= 2 * 10^5`
- `1 <= s_i, t_i <= n`
- `s_i != t_i`
- `Ignoring directions, the roads form a tree`

## Hints

<details><summary>Hint 1</summary>

Fixing 1 capital and walking outward gives a baseline reversal cost with a single pass.

</details>

<details><summary>Hint 2</summary>

Shifting the capital across 1 road only changes that road's own contribution, flipping between 0 and 1.

</details>

<details><summary>Hint 3</summary>

Propagate this adjustment outward from the baseline city to compute every other city's true cost.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<pair<int,int>> edges(n - 1);
    for (auto &[s, t] : edges) cin >> s >> t;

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
        int[][] edges = new int[n - 1][2];
        for (int i = 0; i < n - 1; i++) {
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
    n = int(input())
    edges = [tuple(map(int, input().split())) for _ in range(n - 1)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const edges = [];
for (let i = 1; i <= n - 1; i++) edges.push(lines[i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
1 4
2 4
3 4
```

Expected output:

```
2
1 2 3
```

