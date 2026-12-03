# Remove Max Number of Edges to Keep Graph Fully Traversable

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: graph, union find · Category: Graphs

> Brute force to optimized: trying every edge subset directly versus two Union-Find structures with shared edges processed first.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/remove-max-number-of-edges-to-keep-graph-fully-traversable  
Code editor: https://algorithmxlr8.io/solve-dsa/remove-max-number-of-edges-to-keep-graph-fully-traversable

## 1. Problem Statement

**Problem Summary:** Alice and Bob need to fully traverse an undirected graph of n nodes independently. Each edge is type 1 (Alice only), type 2 (Bob only), or type 3 (both). Return the maximum number of edges that can be removed while both Alice and Bob can still fully traverse the entire graph (reach every node from any other), or -1 if not possible even with all edges present.

![](../images/remove-max-number-of-edges-to-keep-graph-fully-traversable/1785436102706-990657149.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n, edges typed 1/2/3 |
| Output | Maximum removable edges, or -1 |
| Key Insight | Greedily use type-3 edges FIRST (they help both people simultaneously), then only add type-1/type-2 edges where a person still needs additional connectivity |
| Constraints | Up to 10^5 edges |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Keep the minimum edges needed for TWO separate people to each fully traverse a graph" | Union-Find, with a greedy priority: shared (type-3) edges are strictly more valuable than single-use edges, so process them first |

---

## 3. Understand the Problem

Maintain TWO separate Union-Find structures, one for Alice's reachability and one for Bob's. Since a type-3 edge helps BOTH people simultaneously, it should always be used FIRST whenever it usefully connects two previously separate components in either person's structure (or both). Only AFTER exhausting the benefit of all type-3 edges should type-1 edges be added (only for Alice, only where still needed) and type-2 edges (only for Bob, only where still needed). The total number of edges actually needed is the "used" count; the answer is the total edge count minus this used count, or -1 if either person's structure never becomes fully connected.

> **Analogy: Building Shared and Private Roads to Connect Two Different Delivery Networks Cheaply**
> 
> Picture building roads to connect all cities for two separate delivery companies, where some roads can be used by BOTH companies, and some are restricted to just one. Building the shared roads first maximizes their value (helping both companies at once), only adding a company-specific road afterward if that company still has cities it cannot otherwise reach.

![](../images/remove-max-number-of-edges-to-keep-graph-fully-traversable/1785436104570-286149763.png)

*Use type-3 edges first (helping both), then add type-1/type-2 edges only where still needed*

---

## 4. Understand with Examples

### Example: n=4, edges=[[3,1,2],[3,2,3],[3,1,3],[1,2,4],[2,3,4]]

Result: 1 (the redundant type-3 edge [1,3] can be removed, since 1 and 3 are already connected via 2).

### Example: n=4, edges=[[3,2,3],[1,1,2],[2,3,4]]

Result: -1 (Bob has no way to connect node 1, since the only edges touching it are type-3 to node 2 and type-1, neither of which helps Bob reach node 1 from node 4... actually here Bob cannot fully traverse, hence impossible).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A type-3 edge is strictly more valuable than a type-1 or type-2 edge, since it can help connect components for BOTH Alice and Bob simultaneously with just one edge.  
>   
> Observation 2: Processing ALL type-3 edges first, using each one in BOTH Alice's and Bob's Union-Find structures (counting it as "used" if it usefully merges components in EITHER structure), maximizes the shared benefit before considering any single-purpose edges.  
>   
> Observation 3: After processing every type-3 edge, process type-1 edges (Alice only) and type-2 edges (Bob only), adding each only if it still USEFULLY connects two currently separate components in its respective structure.  
>   
> Observation 4: After processing everything, if either Alice's or Bob's structure has more than one remaining component (not fully connected), return -1; otherwise, the answer is the total edge count minus however many edges were actually "used" (needed) across both structures.

This leads to two Union-Find structures, processing type-3 edges first (greedily, for maximum shared benefit), then type-1/type-2 edges only where still needed.

---

## 6. Brute Force Solution

Conceptually, try every possible subset of edges to KEEP, checking whether both Alice's and Bob's reachability requirements are satisfied for each subset, keeping the smallest valid subset.

**python**

```python
# Conceptually: try every possible subset of edges to keep, checking
# for each subset whether Alice's graph (type 1 and 3 edges from the
# subset) is fully connected AND Bob's graph (type 2 and 3 edges from
# the subset) is fully connected, keeping the smallest valid subset
# size. Correct, but there are 2^(number of edges) subsets to consider,
# utterly infeasible for up to 10^5 edges.
```

**java**

```java
// Conceptually: try every possible subset of edges to keep, checking
// both Alice's and Bob's full connectivity for each subset. Correct,
// but 2^(edges) subsets is utterly infeasible.
```

### Why the code is written this way

- Trying every subset directly implements the definition of "find the minimum edges needed" literally.
- This costs O(2 raised to the number of edges), utterly infeasible for up to 10^5 edges; a greedy Union-Find approach, prioritizing shared edges, finds the optimal answer directly.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2 raised to edges) to enumerate all subsets.  
> **Space:** O(n) per subset check.

**Limitation:** the greedy strategy of using shared (type-3) edges first, only supplementing with single-purpose edges where still needed, is provably optimal and runs in near-linear time.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Maintain two separate Union-Find structures, aliceDSU and bobDSU. First, process every type-3 edge: union it in BOTH structures, and count it as "used" if it usefully merged components in EITHER structure. Then, process every type-1 edge, unioning it in aliceDSU only, counting it as used if it merged components; similarly process every type-2 edge in bobDSU only. After all processing, check if BOTH aliceDSU and bobDSU are fully connected (every node in one single component); if not, return -1. Otherwise, return the total edge count minus the total "used" count.

Use two Union-Find structures, processing shared type-3 edges first, then type-1/type-2 edges only where still needed.

---

## 9. Optimized Solution

### Dry run for n=4, edges=[[3,1,2],[3,2,3],[3,1,3],[1,2,4],[2,3,4]]

| Edge processed | Effect |
|---|---|
| [3,1,2] | unites 1,2 in BOTH structures, used=1 |
| [3,2,3] | unites {1,2},3 in BOTH structures, used=2 |
| [3,1,3] | already connected in both, NOT used (redundant) |
| [1,2,4] | unites 4 in aliceDSU, used=3 |
| [2,3,4] | unites 4 in bobDSU, used=4 |
| Final | both fully connected; answer = 5 edges total - 4 used = 1 |

**python**

```python
class DSU:
    def __init__(self, n):
        self.n = n
        self.parent = list(range(n + 1))
    def find(self, x):
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x
    def union(self, a, b):
        ra, rb = self.find(a), self.find(b)
        if ra == rb:
            return False
        self.parent[ra] = rb
        return True
    def connected(self):
        return all(self.find(i) == self.find(1) for i in range(2, self.n + 1))

def max_num_edges_to_remove(n, edges):
    alice, bob = DSU(n), DSU(n)
    used = 0
    for t, u, v in edges:
        if t == 3:
            a = alice.union(u, v)
            b = bob.union(u, v)
            if a or b:
                used += 1                                          # shared edges processed FIRST
    for t, u, v in edges:
        if t == 1 and alice.union(u, v):
            used += 1
        elif t == 2 and bob.union(u, v):
            used += 1
    if not alice.connected() or not bob.connected():
        return -1
    return len(edges) - used
```

**java**

```java
// Conceptually identical to Python: two DSU instances, process type-3
// edges first in both, then type-1 edges in Alice's DSU only and
// type-2 edges in Bob's DSU only, each time only if it usefully merges
// components. Check full connectivity for both at the end.
```

### Why This Works

Processing type-3 edges first is optimal because a shared edge can NEVER be worse than using two separate type-1 and type-2 edges to achieve the same two connections, so greedily using shared edges whenever they usefully merge components (in either structure) never wastes potential; only after exhausting this shared benefit are single-purpose edges added, and only where STILL strictly needed (a redundant edge, one connecting already-unified components, contributes nothing and is correctly left unused, becoming removable); the final connectivity check correctly detects whether the graph, even using every edge, can never satisfy both people's full traversal requirement.

> **Time and Space Complexity**
> 
> **Time:** O(edges times inverse Ackermann function), effectively linear.  
> **Space:** O(n) for each Union-Find structure.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every subset of edges to keep | O(2^edges) | O(n) per subset | Correct, but utterly infeasible. |
| Two Union-Find structures, greedy shared-edges-first | O(edges times inverse Ackermann) | O(n) | The expected, provably optimal solution. |

---

## 11. Key Takeaways

Remove Max Number of Edges to Keep Graph Fully Traversable is a strong example of a greedy Union-Find strategy: prioritize the most "valuable" (shared) resource first, only supplementing with single-purpose resources where strictly necessary.

### Common Mistakes

- Processing type-1 and type-2 edges BEFORE type-3 edges, potentially using a type-1 edge where a later type-3 edge would have made it redundant, missing an optimal removal.
- Forgetting to check BOTH Alice's and Bob's full connectivity at the end, missing the -1 case where one person cannot fully traverse.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No type-3 edges at all | Alice and Bob must each independently achieve full connectivity using only their own type-specific edges. |
| A node with no edges reaching it at all | Neither Alice nor Bob can ever fully traverse, correctly returning -1. |

### Interview Tips

Explicitly stating "process shared edges first, since they are strictly more valuable than single-purpose edges" demonstrates the key greedy insight and why it is provably optimal.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"minimize edges needed for two separate parties to each achieve full connectivity"**, think: two Union-Find structures, greedily processing shared edges before single-purpose ones.

### Interview Follow-up Questions

- How would you extend this to THREE or more parties, some edges shared among various subsets of them?

### Pattern Connections

- Accounts Merge and Number of Provinces, other Union-Find applications, though without this problem's greedy "process shared resources first" twist.

> **Complexity Summary**
> 
> The brute force subset search costs O(2 raised to edges), utterly infeasible; the greedy two-Union-Find approach costs effectively linear time, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** two Union-Find structures, with a greedy priority: process shared resources before single-purpose ones.
- **Core Idea:** type-3 edges help both people at once, so use them first; only add type-1/type-2 edges where still strictly needed afterward.
- **Time:** O(2^edges) for the brute force, effectively linear for the greedy Union-Find approach.
- **Space:** O(n) per subset for the brute force, O(n) for the greedy approach.
- **Most Important Observation:** a shared edge is never worse than two separate single-purpose edges achieving the same connections.
- **Interview Difficulty:** a hard, elegant greedy Union-Find problem.
- **One line memory trick:** shared edges first, then fill gaps per person.

---

# Practice in the code editor

## Problem

Alice and Bob have an undirected graph of n nodes, numbered from 1 to n, and three types of edges:
- Type 1: can be traversed by Alice only.
- Type 2: can be traversed by Bob only.
- Type 3: can be traversed by both Alice and Bob.

Given an array edges where edges[i] = [typei, ui, vi] represents a bidirectional edge of type typei between nodes ui and vi, find the maximum number of edges you can remove so that after removing the edges, the graph can still be fully traversed by both Alice and Bob. The graph is fully traversed by Alice and Bob if, starting from any node, they can reach all other nodes.

Alice may only use edges of type 1 and type 3, and Bob may only use edges of type 2 and type 3. So the edges kept for Alice must connect all n nodes, and the edges kept for Bob must also connect all n nodes. A type 3 edge serves both of them at once, so it is worth keeping a type 3 edge before a type 1 or type 2 edge.

Return the maximum number of edges you can remove, or return -1 if Alice and Bob cannot fully traverse the graph even when no edge is removed.

Input format: the first line contains two integers n and m, the number of nodes and the number of edges. Each of the next m lines contains three integers type, u and v describing one edge.

Output format: print a single integer, the maximum number of removable edges, or -1 if full traversal is impossible.

## Examples

**Example 1**

```
Input:  n = 4, edges = [[3,1,2],[3,2,3],[3,1,3],[1,2,4],[2,3,4]]
Output: 1
```

The type 3 edges [3,1,2] and [3,2,3] already connect nodes 1, 2 and 3 for both players, so [3,1,3] is redundant. Alice still needs [1,2,4] to reach node 4 and Bob needs [2,3,4]. Four edges are needed, so 5 - 4 = 1 edge can be removed.
**Example 2**

```
Input:  n = 4, edges = [[3,2,3],[1,1,2],[2,3,4]]
Output: -1
```

Alice can use [3,2,3] and [1,1,2], which connect nodes 1, 2 and 3, but no edge she can use touches node 4. Bob likewise cannot reach node 1. The graph cannot be fully traversed, so the answer is -1.

## Constraints

- `1 <= n <= 10^5`
- `1 <= edges.length <= min(10^5, 3 * n * (n - 1) / 2)`
- `edges[i].length == 3`
- `1 <= typei <= 3`
- `1 <= ui < vi <= n`
- `All tuples (typei, ui, vi) are distinct`

## Hints

<details><summary>Hint 1</summary>

Use two separate Union-Find structures, one for Alice, one for Bob.

</details>

<details><summary>Hint 2</summary>

Process type-3 (shared) edges first, in both structures.

</details>

<details><summary>Hint 3</summary>

Then process type-1 edges in Alice's structure and type-2 in Bob's, only where still needed.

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
4 5
3 1 2
3 2 3
3 1 3
1 2 4
2 3 4
```

Expected output:

```
1
```

