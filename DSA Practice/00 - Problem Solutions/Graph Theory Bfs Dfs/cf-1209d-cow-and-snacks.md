# Cow and Snacks

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: graph-theory, dsu, union-find · Category: Graph Theory Bfs Dfs

> Minimize the number of sad guests when snacks run out, using a graph model of flavors as vertices and guests as edges, combined with a union find based spanning forest.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1209d-cow-and-snacks  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1209d-cow-and-snacks

## Problem Statement

There are a given number of snack flavors, each with exactly 1 remaining snack, and a given number of guests, each having exactly 2 favorite flavors. Guests approach the snacks 1 at a time in some chosen order, and each guest eats every remaining snack among their 2 favorite flavors. A guest becomes sad if neither of their favorite flavors still has a snack remaining when they arrive. Find the minimum possible number of sad guests, choosing the guest order optimally.

![Every guest corresponds to a connection between their 2 favorite snack flavors, and the order in which guests arrive determines how many of these connections get satisfied.](../images/cf-1209d-cow-and-snacks/1786342002755-133624851.png)

*Every guest corresponds to a connection between their 2 favorite snack flavors, and the order in which guests arrive determines how many of these connections get satisfied.*

| Field | Detail |
|---|---|
| Problem Summary | Minimize the number of sad guests, where each guest wants 1 of 2 favorite snack flavors and flavors run out as guests are served in a chosen order. |
| Input | The number of snack flavors, the number of guests, and each guest's 2 favorite flavors. |
| Output | A single integer, the minimum possible number of sad guests. |
| Constraints | Up to 1e5 flavors and up to 1e5 guests, with each guest wanting 2 distinct flavors. |
| Requirements | A guest is satisfied as long as at least 1 of their 2 favorite flavors still has a snack remaining when they arrive. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Graph modeling where flavors become vertices and guests become edges, combined with a union find based spanning forest construction, since the maximum number of satisfiable guests within any connected group of flavors equals exactly the size of a spanning tree over that group. |
| Difficulty | Intermediate |
| Tags | Graph Theory, DSU, Union Find |
| Interview Focus | Recognizing that treating flavors as vertices and guests as edges reduces the problem to finding, within every connected component, the maximum number of edges that can be included without ever revisiting an already fully connected group, which is exactly the classic spanning forest construction performed efficiently using a union find structure. |

---

## Understand the Problem

Modeling every snack flavor as a vertex and every guest as an edge connecting their 2 favorite flavors turns this into a graph problem. Within any single connected group of flavors, at most 1 fewer guest than the number of distinct flavors in that group can ever be satisfied, since satisfying a guest effectively corresponds to using up 1 of the 2 shared flavors permanently, similar to building a spanning tree where each added edge connects a previously unconnected vertex. Any additional guest edge beyond this spanning tree limit, one that connects 2 flavors already reachable from each other through previously satisfied guests, cannot possibly be satisfied, since both of that guest's favorite flavors are guaranteed to already be gone by the time every other guest in that same connected group has been processed.

> **A Simple Way to Picture This**
> 
> Picture every guest as trying to draw a connecting line between 2 flavor dots. Only enough lines to form a tree connecting every dot within a group can ever succeed without running into a shortage, and any extra line drawn within an already fully connected group is destined to find both its endpoints already used up.

---

## Understand with Examples

### Example: 5 flavors, guests wanting 1 and 2, 4 and 3, 1 and 4, 3 and 4

These 4 guests connect flavors 1, 2, 3, and 4 into a single connected group. The first 3 guests, wanting 1 and 2, 4 and 3, and 1 and 4, successfully connect all 4 flavors together using exactly 3 connections, matching a spanning tree over 4 vertices. The 4th guest, wanting 3 and 4, connects 2 flavors that are already reachable from each other through the previous 3 guests, meaning this guest inevitably finds both flavors already gone, becoming the 1 sad guest, matching the expected answer.

![Once a connected group of flavors is fully linked by a spanning tree's worth of satisfied guests, every additional guest within that same group is destined to become sad.](../images/cf-1209d-cow-and-snacks/1786342004745-326496034.png)

*Once a connected group of flavors is fully linked by a spanning tree's worth of satisfied guests, every additional guest within that same group is destined to become sad.*

### Example: 6 flavors, guests wanting 2 and 3, 2 and 1, 3 and 4, 6 and 5, 4 and 5

These 5 guests connect all 6 flavors into a single connected group using exactly 5 connections, which exactly matches a spanning tree over 6 vertices, meaning every single guest can be satisfied with the right ordering, correctly giving the expected answer of 0 sad guests.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: modeling flavors as vertices and guests as edges turns the problem into finding, within every connected component, the maximum subset of edges that forms a valid spanning tree.  
>   
> Observation 2: a connected component containing V distinct flavors can have at most V minus 1 satisfied guests, since satisfying more would require a cycle, and any guest completing a cycle within an already connected group is guaranteed to find both favorite flavors already used up by the other guests in that same group.  
>   
> Observation 3: this spanning tree limit can be achieved constructively, by always ordering the guests within each connected group so that each 1 introduces at least 1 previously unconnected flavor, similar to a standard spanning tree construction.  
>   
> Observation 4: processing every guest edge one at a time and checking whether its 2 flavors already belong to the same connected group, using a union find structure, directly identifies which guests can be satisfied and which are doomed to be sad.  
>   
> Observation 5: summing the sad guests across every connected component, or equivalently counting every edge that fails to connect 2 previously separate groups, directly gives the minimum possible number of sad guests.

![Processing every guest edge with a union find structure and counting those that fail to connect 2 previously separate flavor groups directly gives the minimum number of sad guests.](../images/cf-1209d-cow-and-snacks/1786342007517-297945287.png)

*Processing every guest edge with a union find structure and counting those that fail to connect 2 previously separate flavor groups directly gives the minimum number of sad guests.*

This turns the problem into a direct union find based spanning forest construction, counting every guest edge that fails to merge 2 previously separate flavor groups as an unavoidably sad guest.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible ordering of the guests directly, simulating the snack eating process for each ordering, and tracking the minimum number of sad guests found across every possible ordering.

### Step by step algorithm

- Generate every possible ordering of the given guests.
- For every ordering, simulate the snack eating process, tracking which snacks remain and counting guests who arrive to find both their favorite flavors already gone.
- Track the minimum number of sad guests found across every simulated ordering.
- Report this minimum as the final answer.

![Trying every possible guest ordering works correctly but grows factorially with the number of guests, becoming completely impractical for anything beyond a tiny number of guests.](../images/cf-1209d-cow-and-snacks/1786342010535-524338819.png)

*Trying every possible guest ordering works correctly but grows factorially with the number of guests, becoming completely impractical for anything beyond a tiny number of guests.*

**python**

```python
from itertools import permutations

def brute_force(n, edges):
    k = len(edges)
    best = k
    for order in permutations(range(k)):
        snacks = set(range(1, n + 1))
        sad = 0
        for gi in order:
            a, b = edges[gi]
            ate = False
            if a in snacks:
                snacks.discard(a)
                ate = True
            if b in snacks:
                snacks.discard(b)
                ate = True
            if not ate:
                sad += 1
        best = min(best, sad)
    return best
```

**java**

```java
static int bruteForce(int n, int[][] edges) {
    // Try every possible ordering of the guests, simulating
    // the snack eating process for each one directly.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<pair<int,int>>& edges) {
    // Try every possible ordering of the guests, simulating
    // the snack eating process for each one directly.
    // Omitted here for brevity, mirrors the approach above.
    return 0;
}
```

### Why the code is written this way

- Every possible permutation of the guest order is generated explicitly.
- For each ordering, a direct simulation tracks which snacks remain and whether each guest finds at least 1 favorite flavor still available.
- The minimum sad guest count found across every simulated ordering is tracked and returned.

---

## Analyze the Brute Force

This method is correct, but trying every possible guest ordering leads to a running time that grows factorially with the number of guests, which becomes completely impractical given this problem's limit of up to 1e5 guests.

> **Time and Space Complexity**
> 
> Time: O(guest count factorial), from trying every possible ordering directly.  
> Space: O(flavor count) for tracking the remaining snacks during each simulation.

Since the maximum number of satisfiable guests within any connected group of flavors is exactly determined by a spanning tree structure, there is no need to ever simulate every possible guest ordering explicitly.

---

## Optimize the Solution

Model every flavor as a vertex and every guest as an edge, then process every guest edge using a union find structure, counting a guest as sad exactly when their 2 favorite flavors already belong to the same connected group before that guest is processed.

- Initialize a union find structure with every flavor as its own separate group.
- For every guest, check whether their 2 favorite flavors already belong to the same group using the union find structure.
- If the 2 flavors belong to different groups, merge those groups together, since this guest can be satisfied.
- If the 2 flavors already belong to the same group, count this guest as unavoidably sad, and report the total sad count across every guest.

---

## Optimized Solution

### Dry run for guests wanting 1 and 2, 4 and 3, 1 and 4, 3 and 4

Processing the first guest, flavors 1 and 2 start in separate groups, so they are merged and this guest is satisfied. The 2nd guest, wanting flavors 4 and 3, also starts in separate groups, merged and satisfied. The 3rd guest, wanting flavors 1 and 4, connects the 2 previously separate merged groups into 1 single group, satisfied. The 4th guest, wanting flavors 3 and 4, finds both flavors already in the exact same merged group from the previous steps, correctly counted as sad, giving a total of exactly 1 sad guest, matching the expected answer.

### Why This Works

Since satisfying a guest effectively removes 1 flavor's snack permanently, the maximum number of satisfiable guests within a connected group of flavors can never exceed 1 less than the total number of distinct flavors in that group, exactly matching the size of a spanning tree. A union find structure naturally tracks exactly this spanning tree construction, merging 2 previously separate groups whenever a guest connects them, and correctly identifying any guest whose 2 favorite flavors are already connected as one that cannot possibly be satisfied, since every other guest sharing that same connected group would already have consumed both flavors by the time this redundant guest arrives in the worst ordering, and no ordering can avoid this fundamental limit.

![A union find structure naturally constructs a spanning tree over each connected group of flavors, directly identifying every guest edge that cannot possibly be satisfied.](../images/cf-1209d-cow-and-snacks/1786342013613-248641662.png)

*A union find structure naturally constructs a spanning tree over each connected group of flavors, directly identifying every guest edge that cannot possibly be satisfied.*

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

    sad = 0
    for a, b in edges:
        ra, rb = find(a), find(b)
        if ra == rb:
            sad += 1
        else:
            parent[ra] = rb

    return sad
```

**java**

```java
static int solve(int n, int[][] edges) {
    int[] parent = new int[n + 1];
    for (int i = 0; i <= n; i++) parent[i] = i;

    int sad = 0;
    for (int[] e : edges) {
        int ra = find(parent, e[0]), rb = find(parent, e[1]);
        if (ra == rb) {
            sad++;
        } else {
            parent[ra] = rb;
        }
    }
    return sad;
}

static int find(int[] parent, int x) {
    while (parent[x] != x) { parent[x] = parent[parent[x]]; x = parent[x]; }
    return x;
}
```

**cpp**

```cpp
vector<int> parent;

int find(int x) {
    while (parent[x] != x) { parent[x] = parent[parent[x]]; x = parent[x]; }
    return x;
}

int solve(int n, vector<pair<int,int>>& edges) {
    parent.resize(n + 1);
    iota(parent.begin(), parent.end(), 0);

    int sad = 0;
    for (auto& [a, b] : edges) {
        int ra = find(a), rb = find(b);
        if (ra == rb) {
            sad++;
        } else {
            parent[ra] = rb;
        }
    }
    return sad;
}
```

---

## Further Optimization (If Possible)

Since processing every guest edge with a union find structure using path compression takes time very close to linear in the number of flavors and guests, this approach already runs in nearly linear time, matching the theoretical lower bound since every guest and every flavor must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every guest edge is correctly classified as either merging 2 previously separate flavor groups or connecting an already unified group, summing the redundant edges is already the simplest and fastest possible way to find the exact minimum number of sad guests.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible guest ordering) | O(guest count factorial) | O(flavor count) | Correct but completely impractical given the problem's constraints. |
| Optimized (union find based spanning forest) | O((flavor count plus guest count) times inverse Ackermann) | O(flavor count) | The expected answer, directly computing the spanning forest structure. |

---

## Key Takeaways

The core idea is that modeling flavors as vertices and guests as edges reduces the problem to a classic spanning forest construction, where every guest edge that fails to connect 2 previously separate flavor groups is unavoidably sad, found efficiently using a union find structure.

### Common Mistakes

- Attempting to simulate every possible guest ordering directly, leading to a running time far too slow given the problem's constraints.
- Forgetting that a guest can still be satisfied even if only 1 of their 2 favorite flavors remains, not requiring both.
- Using a slow union find implementation without path compression, risking a much slower running time on larger, heavily chained inputs.
- Forgetting that flavors with no guests at all simply do not participate in any component and require no special handling.

### Edge Cases

| Case | Detail |
|---|---|
| Every guest already forming a connected tree with no cycles | Correctly requires 0 sad guests, since every guest can be satisfied by an appropriate ordering. |
| Multiple guests sharing the exact same pair of favorite flavors | Correctly identified as redundant beyond the first such guest, since only 1 connection is ever needed between the same 2 flavors. |
| Several completely separate small connected groups of flavors | Correctly handled, since each group's spanning tree limit is computed independently through the same union find process. |
| A very large number of guests connecting only a small number of flavors | Correctly identifies many guests as sad, since the spanning tree limit for a small flavor group is quickly exhausted. |

### Interview Tips

This problem rewards recognizing that a seemingly procedural simulation question, guests eating snacks in some order, reduces directly to a classic graph theory spanning forest construction. Clearly explaining why the maximum satisfiable guests within a connected group exactly matches a spanning tree's edge count demonstrates a rigorous, proof backed graph modeling approach.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if each guest had 3 or more favorite flavors instead of exactly 2, think about how the clean graph edge based modeling would need to generalize into a hypergraph structure, significantly increasing the complexity.  
>   
> If they say can you reconstruct 1 valid optimal guest ordering, not just the minimum sad count, think about performing an actual spanning tree construction, such as a depth first search from each component's root, to derive a concrete satisfying order.  
>   
> If they say what if snacks could be restocked partway through, think about how the fixed spanning tree limit per component would need to be reconsidered entirely, since restocking would change which flavors remain available over time.

### Interview Follow up Questions

- How would this approach need to change if each guest had 3 or more favorite flavors instead of exactly 2?
- Can you reconstruct 1 valid optimal guest ordering, not just the minimum number of sad guests?
- What would happen to this approach if snacks could be restocked partway through the process?
- Why does the maximum number of satisfiable guests within a connected group of flavors exactly match a spanning tree's edge count?

### Pattern Connections

- Spanning forest construction using union find, a foundational technique across many graph theory problems involving cycle detection and connectivity.
- Modeling abstract pairwise relationships as graph edges, a broadly reusable technique whenever a problem's entities naturally form vertex and edge pairs.
- Greedy edge processing with cycle rejection, a pattern that recurs whenever redundant connections within an already connected group must be identified efficiently.

> **Complexity Summary**
> 
> The optimized method runs in nearly linear time using union find with path compression, with O(flavor count) additional space for the parent structure.

---

## Final Summary

- Pattern: graph modeling with flavors as vertices and guests as edges, combined with a union find based spanning forest construction.
- Core Idea: the minimum number of sad guests equals the number of guest edges that fail to connect 2 previously separate flavor groups.
- Time: O((flavor count plus guest count) times inverse Ackermann) for the optimized union find approach, compared to O(guest count factorial) for the brute force ordering search.
- Space: O(flavor count) for the union find parent structure.
- Most Important Observation: the maximum satisfiable guests within any connected group of flavors is exactly bounded by a spanning tree's edge count, 1 less than the number of distinct flavors involved.
- Interview Difficulty: intermediate, requiring recognition of the underlying spanning forest structure hidden within a procedural simulation description.
- One line memory trick: union find every guest edge, counting any edge that fails to merge as an unavoidably sad guest.

---

# Practice in the code editor

## Problem

There are n snack flavors, numbered 1 to n. Bessie has n snacks, exactly one snack of each flavor. There are k guests, and every guest has exactly two different favorite flavors.

The eating goes as follows. First, Bessie lines up the guests in some order. Then, in this order, the guests approach the snacks one by one. Each guest in their turn eats all remaining snacks of their favorite flavors (one or two snacks, if they are still there). If neither of a guest's favorite flavors is present when the guest comes up, that guest becomes very sad.

Help Bessie minimize the number of sad guests by lining up the guests in an optimal way, and print that minimum number.

Input format: The first line contains two integers n and k, the number of snacks and the number of guests. The i-th of the following k lines contains two integers x_i and y_i, the favorite flavors of the i-th guest.

Output format: Print a single integer, the smallest possible number of sad guests.

## Examples

**Example 1**

```
Input:  n = 5, k = 4, guests = [[1,2],[4,3],[1,4],[3,4]]
Output: 1
```

Order the guests 3, 1, 2, 4. Guest 3 eats snacks 1 and 4, guest 1 eats snack 2, guest 2 eats snack 3, and then guest 4 finds both 3 and 4 gone and is sad. The four guests only like flavors 1 to 4, and the first of them eats two snacks, so at most 3 guests can be happy. The answer is 1.
**Example 2**

```
Input:  n = 6, k = 5, guests = [[2,3],[2,1],[3,4],[6,5],[4,5]]
Output: 0
```

Order the guests (2,3), (2,1), (3,4), (4,5), (6,5). Each of them still finds at least one favorite snack: they eat {2,3}, {1}, {4}, {5} and {6}. Nobody is sad.

## Constraints

- `2 <= n <= 10^5`
- `1 <= k <= 10^5`
- `1 <= x_i, y_i <= n`
- `x_i != y_i`

## Hints

<details><summary>Hint 1</summary>

Model flavors as vertices and guests as edges.

</details>

<details><summary>Hint 2</summary>

The max satisfiable guests within a connected group equals a spanning tree's edge count.

</details>

<details><summary>Hint 3</summary>

Use union find: an edge that fails to merge two groups represents an unavoidably sad guest.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<pair<int,int>> edges(k);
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
        int n = sc.nextInt(), k = sc.nextInt();
        int[][] edges = new int[k][2];
        for (int i = 0; i < k; i++) {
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
    n, k = map(int, input().split())
    edges = [tuple(map(int, input().split())) for _ in range(k)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = lines[0].split(' ').map(Number);
const edges = [];
for (let i = 1; i <= k; i++) edges.push(lines[i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5 4
1 2
4 3
1 4
3 4
```

Expected output:

```
1
```
**Test 2**

Input:

```
6 5
2 3
2 1
3 4
6 5
4 5
```

Expected output:

```
0
```

