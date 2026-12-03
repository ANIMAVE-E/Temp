# Roads not only in Berland

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: trees, dsu-union-find, graph-theory · Category: Trees

> Find the minimum number of close-and-build operations to fully connect n cities given n-1 existing roads, using a single Union-Find scan to collect wasted roads and separate groups.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-25d-roads-not-only-in-berland  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-25d-roads-not-only-in-berland

## Problem Statement

There are n cities connected by exactly n minus 1 existing roads, though these roads might not connect every city together, and some of them might form unnecessary loops within an already connected group of cities. Each day, exactly 1 existing road may be closed and exactly 1 new road may be built between any 2 cities. Find the minimum number of days needed so that every city becomes reachable from every other city, and describe 1 valid plan achieving this.

![Closing 1 road and building 1 new one each day, the goal is to reach full connectivity between every city in as few days as possible.](../images/cf-25d-roads-not-only-in-berland/1786436536311-239382944.png)

*Closing 1 road and building 1 new one each day, the goal is to reach full connectivity between every city in as few days as possible.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of close-and-build operations needed to make all n cities reachable from each other, given n minus 1 existing roads. |
| Input | The number of cities, followed by the existing roads. |
| Output | The minimum number of operations, followed by 1 valid plan of which road to close and which to build each day. |
| Constraints | The existing roads might already leave the cities split into several separate groups, with some roads wasted on unnecessary loops. |
| Requirements | Every operation closes exactly 1 existing road and builds exactly 1 new road, and the final result must connect every city together. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Union-Find with wasted edge collection, recognizing that scanning the existing roads once while tracking connected groups directly identifies both how many groups remain and exactly which roads are safe to repurpose. |
| Difficulty | Advanced |
| Tags | Trees, DSU/Union-Find, Graph Theory (BFS/DFS) |
| Interview Focus | Recognizing that Union-Find naturally identifies both redundant edges within a structure and the separate components needing to be joined, letting a single scan solve what looks like a 2 part reconstruction problem. |

---

## Understand the Problem

Since every genuinely useful road merges 2 previously separate groups of cities into 1 larger group, and the starting point is n separate single city groups, exactly n minus (number of final groups) roads are ever truly useful, meaning the remaining roads among the given n minus 1 are wasted, forming loops within groups that are already connected. This directly gives a supply of removable roads exactly equal to 1 fewer than the number of separate groups, which is precisely the number of new roads needed to join every group together into 1.

> **A Simple Way to Picture This**
> 
> Picture several separate clusters of cities, each already internally connected, with a handful of unnecessary duplicate roads scattered inside some of them, exactly enough duplicates exist to build 1 new bridge between every pair of clusters that still needs joining.

---

## Understand with Examples

### Example: 7 cities split into 2 groups

With cities 1, 2, and 3 connected in a loop, and cities 4, 5, 6, and 7 connected in a simple chain, scanning the roads while tracking connected groups finds that the road forming the loop among 1, 2, and 3 is wasted, since those 3 cities were already connected without it. This leaves exactly 2 separate groups overall, and the 1 wasted road is repurposed to connect a city from 1 group to a city from the other, achieving full connectivity in a single day.

![Scanning the existing roads once while tracking connected groups directly identifies every wasted road and how many separate groups remain.](../images/cf-25d-roads-not-only-in-berland/1786436538543-27670590.png)

*Scanning the existing roads once while tracking connected groups directly identifies every wasted road and how many separate groups remain.*

### Example: why the wasted road count matches exactly

Since building a road that connects 2 cities already in the same group can never reduce the total number of separate groups, every such road is inherently wasted, and the total number of genuinely group reducing roads among the given ones is always exactly n minus the final group count, leaving precisely 1 fewer wasted road than the number of separate groups still needing to be joined together.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: starting from n separate single city groups, only a road connecting 2 currently different groups ever reduces the total group count, merging them into 1.  
>   
> Observation 2: any road connecting 2 cities already in the same group is wasted, forming an unnecessary loop rather than making progress toward full connectivity.  
>   
> Observation 3: scanning the given roads once while tracking group membership with a union find structure directly separates the useful roads from the wasted ones.  
>   
> Observation 4: the number of wasted roads collected this way is always exactly 1 fewer than however many separate groups remain once all given roads are processed.  
>   
> Observation 5: pairing up each wasted road with 1 remaining pair of separate groups still needing to be joined gives exactly enough operations to connect everything, using no more and no fewer days than necessary.

![Every wasted road collected during the scan is repurposed to join exactly 1 remaining pair of separate groups, using precisely as many days as groups minus 1.](../images/cf-25d-roads-not-only-in-berland/1786436540687-396453569.png)

*Every wasted road collected during the scan is repurposed to join exactly 1 remaining pair of separate groups, using precisely as many days as groups minus 1.*

This turns the problem into 1 scan collecting wasted roads and identifying groups, followed by pairing them up directly.

---

## Brute Force Solution

A brute force approach might try every possible choice of which roads to close and which new roads to build, rechecking full connectivity after each candidate plan, and searching for the plan using the fewest operations.

### Step by step algorithm

- Consider every possible number of operations, starting from the smallest.
- For this many operations, try every possible combination of roads to close and new roads to build.
- For each candidate plan, check whether the resulting set of roads connects every city together.
- Stop at the first number of operations for which some valid plan is found.
- Report this operation count along with the valid plan discovered.

![Testing every possible combination of roads to close and build repeats work that a single scan tracking connected groups would avoid entirely.](../images/cf-25d-roads-not-only-in-berland/1786436542327-648252637.png)

*Testing every possible combination of roads to close and build repeats work that a single scan tracking connected groups would avoid entirely.*

**python**

```python
def brute_force(n, edges):
    from itertools import combinations

    def is_connected(edge_list):
        adj = {i: [] for i in range(1, n + 1)}
        for a, b in edge_list:
            adj[a].append(b)
            adj[b].append(a)
        visited = {1}
        stack = [1]
        while stack:
            u = stack.pop()
            for v in adj[u]:
                if v not in visited:
                    visited.add(v)
                    stack.append(v)
        return len(visited) == n

    for ops_count in range(len(edges) + 1):
        for closed in combinations(edges, ops_count):
            remaining = [e for e in edges if e not in closed]
            # try every possible set of new roads of this size (conceptually)
            # omitted here for brevity, grows far too explosively to implement directly
            pass
    return None
```

**java**

```java
static int bruteForce(int n, int[][] edges) {
    // Try every possible combination of roads to close and
    // rebuild, far too slow once the city count grows.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<pair<int,int>>& edges) {
    // Try every possible combination of roads to close and
    // rebuild, far too slow once the city count grows.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible combination of operations is considered directly, guaranteeing correctness by exhaustive search.
- Checking full connectivity after each candidate plan matches the problem's own requirement exactly.
- This approach works correctly only in principle, since the number of possible plans grows explosively even for small city counts, making it impractical to implement directly.

---

## Analyze the Brute Force

Trying every possible combination of roads to close and rebuild means the total number of candidate plans grows explosively with the number of cities, which becomes utterly impractical well before any meaningfully sized input, especially since a single scan tracking connected groups already identifies exactly which roads are wasted and how many groups remain, without needing to compare different plans against each other at all.

> **Time and Space Complexity**
> 
> Time: exponential in the number of roads, from considering every possible combination.  
> Space: exponential, for tracking candidate plans.

This motivates a single union find scan collecting wasted roads and separate groups directly.

---

## Optimize the Solution

Scan through the given roads once, using a union find structure to track which cities are already connected. Whenever a road connects 2 cities already in the same group, mark it as wasted. Once every road has been processed, identify 1 representative city from each remaining separate group, then pair up the wasted roads with consecutive pairs of these representatives to close each wasted road and build a new one joining that pair of groups.

![A single union find scan, collecting wasted roads and identifying separate groups, replaces testing every possible combination of operations.](../images/cf-25d-roads-not-only-in-berland/1786436544065-493283724.png)

*A single union find scan, collecting wasted roads and identifying separate groups, replaces testing every possible combination of operations.*

- Initialize every city as its own separate group.
- Scan through the given roads once, and for each road, check whether its 2 endpoints already belong to the same group.
- If they do, mark this road as wasted, since it forms an unnecessary loop rather than merging anything new.
- If they do not, merge their 2 groups together, since this road is genuinely useful.
- After processing every road, pick 1 representative city from each remaining separate group, and pair each wasted road with 1 pair of consecutive representatives to close and rebuild.

---

## Optimized Solution

### Dry run for the earlier 7 city example

Scanning the roads, the edge joining cities 1 and 3 is found to connect 2 cities already in the same group, since 1 and 3 were already joined through city 2, marking it as wasted. Every other road merges a genuinely new group. After the scan, 2 separate groups remain, represented by cities 1 and 4, and the single wasted road is repurposed to close the road between 1 and 3 and build a new road between the 2 group representatives, matching the earlier walkthrough exactly.

### Why This Works

Since a road connecting 2 cities already in the same group can never reduce the total number of separate groups, every such road is genuinely unnecessary and safe to remove without breaking any existing connectivity, and since the total number of wasted roads collected this way always exactly equals 1 fewer than the number of separate groups remaining, there is always exactly enough supply of wasted roads to build 1 new connecting road between every pair of groups still needing to be joined, achieving full connectivity using precisely the minimum possible number of operations.

### Code walkthrough

**python**

```python
def solve(n, edges):
    parent = list(range(n + 1))

    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a, b):
        ra, rb = find(a), find(b)
        if ra == rb:
            return False
        parent[ra] = rb
        return True

    wasted = []
    for a, b in edges:
        if not union(a, b):
            wasted.append((a, b))

    representatives = []
    seen = set()
    for city in range(1, n + 1):
        root = find(city)
        if root not in seen:
            seen.add(root)
            representatives.append(city)

    operations = []
    for i in range(len(representatives) - 1):
        old_a, old_b = wasted[i]
        new_a, new_b = representatives[i], representatives[i + 1]
        operations.append((old_a, old_b, new_a, new_b))

    return operations
```

**java**

```java
static int[] parent;

static int find(int x) {
    while (parent[x] != x) {
        parent[x] = parent[parent[x]];
        x = parent[x];
    }
    return x;
}

static boolean union(int a, int b) {
    int ra = find(a), rb = find(b);
    if (ra == rb) return false;
    parent[ra] = rb;
    return true;
}

static List<int[]> solve(int n, int[][] edges) {
    parent = new int[n + 1];
    for (int i = 0; i <= n; i++) parent[i] = i;

    List<int[]> wasted = new ArrayList<>();
    for (int[] e : edges) {
        if (!union(e[0], e[1])) wasted.add(e);
    }

    List<Integer> representatives = new ArrayList<>();
    Set<Integer> seen = new HashSet<>();
    for (int city = 1; city <= n; city++) {
        int root = find(city);
        if (seen.add(root)) representatives.add(city);
    }

    List<int[]> operations = new ArrayList<>();
    for (int i = 0; i < representatives.size() - 1; i++) {
        int[] old = wasted.get(i);
        int newA = representatives.get(i), newB = representatives.get(i + 1);
        operations.add(new int[]{old[0], old[1], newA, newB});
    }
    return operations;
}
```

**cpp**

```cpp
vector<int> parent;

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
    parent[ra] = rb;
    return true;
}

vector<array<int,4>> solve(int n, vector<pair<int,int>>& edges) {
    parent.resize(n + 1);
    for (int i = 0; i <= n; i++) parent[i] = i;

    vector<pair<int,int>> wasted;
    for (auto& [a, b] : edges) {
        if (!unite(a, b)) wasted.push_back({a, b});
    }

    vector<int> representatives;
    vector<bool> seen(n + 1, false);
    for (int city = 1; city <= n; city++) {
        int root = find(city);
        if (!seen[root]) {
            seen[root] = true;
            representatives.push_back(city);
        }
    }

    vector<array<int,4>> operations;
    for (int i = 0; i + 1 < (int)representatives.size(); i++) {
        auto [oa, ob] = wasted[i];
        operations.push_back({oa, ob, representatives[i], representatives[i + 1]});
    }
    return operations;
}
```

---

## Further Optimization (If Possible)

Since every road is examined exactly once during the scan, and identifying representatives and pairing them takes time proportional to the number of cities, this approach already runs in close to linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every given road must be examined at least once to determine whether it is wasted, so no approach can skip fewer than 1 full pass over the roads.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every possible plan) | Exponential in the number of roads | Exponential, for tracking candidate plans | Correct only in principle, utterly infeasible to implement directly. |
| Union-Find scan collecting wasted roads | O(number of cities), with a near constant factor per operation | O(number of cities), for the union find structure | The expected and correct approach, identifying wasted roads and groups in 1 pass. |

---

## Key Takeaways

The core idea is that Union-Find naturally identifies both which given roads are wasted and how many separate groups remain, in the very same single scan, letting these 2 pieces of information be paired up directly to reach full connectivity in the fewest possible operations.

### Common Mistakes

- Forgetting that a wasted road's exact original endpoints must be reported when closing it, not just its existence.
- Miscounting the number of separate groups, forgetting to include groups made of just a single unconnected city.
- Pairing representatives incorrectly, leaving 2 groups unjoined or attempting to join a group to itself.
- Assuming the given roads always form a single connected structure, when they might already be split into several separate groups from the start.

### Edge Cases

| Case | Detail |
|---|---|
| The given roads already connect every city | Correctly results in 0 operations needed, since no wasted roads or separate groups exist. |
| Every given road wasted, connecting cities within a single already connected group | Correctly handled, since this situation cannot actually occur given exactly n minus 1 total roads and n cities. |
| The smallest possible input with just 2 cities | Correctly results in 0 operations if the 1 given road already connects them. |
| Many small separate groups scattered throughout | Correctly handled, since each wasted road is paired with exactly 1 pair of groups still needing to be joined. |

### Interview Tips

This problem rewards recognizing that Union-Find is not just for checking connectivity, but also naturally surfaces redundant edges as a side effect of its own operation, letting a single scan solve what initially looks like 2 separate subproblems. Clearly explaining why the count of wasted roads always exactly matches the number of new roads needed demonstrates a strong grasp of this dual role Union-Find plays.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the new roads needed to satisfy some additional cost constraint, think about how the choice of which wasted road to pair with which group pair might then matter, rather than any pairing being equally valid.  
>   
> If they say what if the input could contain more roads than cities allow for a simple structure, think about how the wasted road count would then need to be recalculated relative to that different total.  
>   
> If they say can you also verify the given input is valid before processing it, think about how checking the given road count against the city count directly confirms the expected structure.

### Interview Follow up Questions

- How would this approach change if each possible new road had an associated cost to minimize?
- How would you verify that the given input truly consists of exactly n minus 1 roads before processing it?
- What would change if multiple separate reconstruction plans needed to be compared for some secondary property?
- How would you adapt this approach if operations could close and build more than 1 road pair per day?

### Pattern Connections

- Union-Find for both connectivity and redundant edge detection, a dual use pattern common across many graph reconstruction problems.
- Minimum spanning structure reasoning, a foundational idea whenever excess edges need to be identified and redirected.
- Component counting and pairing, a widely applicable technique whenever separate groups need to be joined using a limited supply of available resources.

> **Complexity Summary**
> 
> The Union-Find scan collecting wasted roads approach runs in O(number of cities) time with a near constant factor per operation, using O(number of cities) space for the union find structure.

---

## Final Summary

- Pattern: Union-Find scan collecting wasted edges alongside separate groups.
- Core Idea: the number of wasted roads collected during the scan always exactly equals the number of new roads needed to join every remaining group together.
- Time: O(number of cities), from 1 scan through the roads with near constant time union find operations.
- Space: O(number of cities), for the union find structure.
- Most Important Observation: a road connecting 2 cities already in the same group can never help connectivity, making it safe to repurpose.
- Interview Difficulty: advanced, a rewarding exercise in recognizing Union-Find's dual role in both connectivity and redundancy detection.
- One line memory trick: collect wasted roads while unioning, then pair each 1 with a pair of remaining group representatives.

---

# Practice in the code editor

## Problem

There are n cities in Berland and the neighbouring countries in total, numbered from 1 to n, and exactly n - 1 two way roads between them. Because of the roads that exist, it may not be possible to travel from every city to every other city: the cities can be split into several groups that are not connected to each other.

The government wants to rebuild the roads so that every city can reach every other city. Money is short, so a new road can only be built if an existing road is closed. Every day it is possible to close one existing road and immediately build one new road between any two cities.

Find the minimum number of days needed so that all cities become connected, and give a plan: for every day, which road is closed and which road is built.

Since there are n - 1 roads, every road that joins two cities which are already connected through other roads is a spare road. Closing a spare road never disconnects anything, and if the cities form t + 1 separate groups there are exactly t spare roads, so the minimum number of days is t.

Codeforces accepts any valid plan. This site expects one specific plan, built like this:
- Go through the roads in input order while joining cities with a union find. A road whose two cities are already connected by earlier roads is a spare road. The spare roads are closed in input order, and each one is written exactly as it appears in the input.
- Order the connected groups of the original network by their smallest city, so the first group contains city 1. Let m_k be the smallest city of the k-th group.
- On day k, close the k-th spare road and build a new road between city 1 and city m_(k+1).

Input format: the first line contains an integer n. Each of the next n - 1 lines contains two integers a_i and b_i, a road between cities a_i and b_i.

Output format: on the first line print t, the minimum number of days. Then print t lines, one per day, each with four integers i j u v: the road between cities i and j is closed and a new road between cities u and v is built.

## Examples

**Example 1**

```
Input:  n = 7, roads = [[1,2],[2,3],[3,1],[4,5],[5,6],[6,7]]
Output: 1
3 1 1 4
```

Roads 1 2 and 2 3 already connect cities 1, 2 and 3, so the road 3 1 is spare. Roads 4 5, 5 6 and 6 7 connect cities 4 to 7. There are two groups whose smallest cities are 1 and 4, so one day is enough: close road 3 1 and build a road between cities 1 and 4.
**Example 2**

```
Input:  n = 2, roads = [[1,2]]
Output: 0
```

The single road already connects both cities, so no day is needed and the answer is 0 with no plan lines.

## Constraints

- `2 <= n <= 1000`
- `exactly n - 1 roads are given`
- `1 <= a_i, b_i <= n, a_i != b_i`
- `there is at most one road between any pair of cities`

## Hints

<details><summary>Hint 1</summary>

A road connecting 2 cities already in the same group is wasted and safe to remove.

</details>

<details><summary>Hint 2</summary>

The number of wasted roads always equals 1 fewer than the number of separate groups.

</details>

<details><summary>Hint 3</summary>

Pair each wasted road with 1 pair of separate group representatives to join.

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
7
1 2
2 3
3 1
4 5
5 6
6 7
```

Expected output:

```
1
3 1 1 4
```

