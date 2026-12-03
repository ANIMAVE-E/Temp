# Harmonious Graph

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: dsu, union-find, interval-merging · Category: Dsu Union Find

> Find the minimum number of edges to add so every connected component forms an unbroken range of node numbers, using union find to find initial components and classic interval merging on their ranges.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1253d-harmonious-graph  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1253d-harmonious-graph

## Problem Statement

Given an undirected graph with n nodes and m edges, the graph is called harmonious if whenever some node l can reach some node r with l less than r, then l can also reach every single node strictly between l and r. Find the minimum number of edges that must be added to make the graph harmonious.

![A harmonious graph requires every connected group of nodes to cover an unbroken consecutive range of numbers, with no gaps and no overlaps between separate groups.](../images/cf-1253d-harmonious-graph/1786304011827-422783798.png)

*A harmonious graph requires every connected group of nodes to cover an unbroken consecutive range of numbers, with no gaps and no overlaps between separate groups.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of edges to add so every connected component becomes an unbroken range of consecutive node numbers. |
| Input | The number of nodes and edges, followed by the list of edges. |
| Output | A single integer, the minimum number of edges that must be added. |
| Constraints | n and m each up to 200000, with the graph guaranteed simple, no self loops and no repeated edges. |
| Requirements | Reachability between any 2 nodes must always also guarantee reachability to every node numbered strictly between them. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU used to find connected components, followed by merging any components whose node number ranges overlap, since the minimum edges needed to fully merge k separate components is always exactly k minus 1. |
| Difficulty | Advanced |
| Tags | DSU, Union-Find, Interval Merging |
| Interview Focus | Recognizing that a component being an unbroken consecutive range is equivalent to its minimum and maximum node numbers having no other overlapping component in between, and that this reduces cleanly to a classic interval merging sweep applied on top of the initial connected components. |

---

## Understand the Problem

A connected component satisfies the harmonious property on its own exactly when it forms an unbroken consecutive range of node numbers, meaning its minimum and maximum node values, together with every single number strictly in between, are entirely accounted for by that same component. If 2 separate components have overlapping node number ranges, meaning 1 component's range partially or fully overlaps another's, they must be merged together, since otherwise some node l could reach a node r skipping over some node m that ends up in a different, unmerged component. Since connecting k already internally connected components together always requires exactly k minus 1 additional edges, finding how many original components need to merge into each final unbroken range directly determines the total minimum number of edges needed.

> **A Simple Way to Picture This**
> 
> Picture several separate groups of numbered beads scattered along a number line, where some groups accidentally interleave with each other's number ranges. Merging every group with an interleaving range into 1 single group, then simply connecting each merged group internally, always costs exactly 1 fewer connection than the number of original groups combined into it.

---

## Understand with Examples

### Example: 14 nodes with edges forming groups {1,2,5,7}, {3,4,6,8}, {9}, {10}, {11,12}, {13}, {14}

The component covering nodes 1, 2, 5, 7 has a range from 1 to 7, and the component covering nodes 3, 4, 6, 8 has a range from 3 to 8. Since 3 falls within the range 1 to 7, these 2 components overlap and must be merged into 1 combined group covering the full range from 1 to 8. Every other component, covering just node 9, node 10, nodes 11 and 12 together, node 13, and node 14, has a range that does not overlap with any neighboring component, so each remains entirely separate. Merging 2 original components into 1 requires exactly 1 additional edge, matching the expected answer.

![Components with overlapping node number ranges must merge together, while non overlapping components remain entirely separate and need no adjustment at all.](../images/cf-1253d-harmonious-graph/1786304013901-416932394.png)

*Components with overlapping node number ranges must merge together, while non overlapping components remain entirely separate and need no adjustment at all.*

### Example: 200000 nodes with only 2 small multi node components {4,5} and {7,8,9}, everything else isolated

The component covering nodes 4 and 5 has a range from 4 to 5, and the component covering nodes 7, 8, and 9 has a range from 7 to 9. Neither range overlaps with each other or with any of the many isolated single node components scattered throughout the rest of the graph. Since every component's range is already a clean, non overlapping, unbroken segment on its own, no merging is needed anywhere, giving a final answer of 0, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a single connected component satisfies the harmonious property on its own exactly when its node numbers form an unbroken consecutive range with no gaps.  
>   
> Observation 2: 2 components with overlapping node number ranges must be merged together, since leaving them separate would violate the harmonious requirement for any pair of nodes spanning across both ranges.  
>   
> Observation 3: sorting every component by its minimum node number and sweeping through them while tracking the furthest reach seen so far correctly identifies every group of components that must merge together, extending the reach whenever a new overlapping component is absorbed.  
>   
> Observation 4: since merging k original components into 1 fully connected group always costs exactly k minus 1 additional edges, the final answer is simply the total number of original components minus the total number of final merged groups.

![Sorting components by minimum node number and sweeping to merge overlapping ranges directly identifies every group that must be connected together.](../images/cf-1253d-harmonious-graph/1786304015534-177583153.png)

*Sorting components by minimum node number and sweeping to merge overlapping ranges directly identifies every group that must be connected together.*

This turns the whole problem into a union find construction to find the initial components, followed by a classic interval merging sweep applied to each component's node number range.

---

## Brute Force Solution

A more roundabout way to solve this is to, for every pair of node numbers, directly check whether 1 is reachable from the other, and if so, verify that every node strictly between them is also reachable, repeatedly adding edges wherever a violation is found until no violations remain.

### Step by step algorithm

- For every triple of node numbers l, m, r with l less than m less than r, check whether l can reach r but cannot reach m.
- Whenever such a violation is found, add an edge to fix it, then recheck the entire graph for any remaining violations.
- Repeat this process until no violating triple can be found anywhere in the graph.
- Count the total number of edges added throughout this entire process.

![Directly checking every possible triple of node numbers works correctly in principle but examines an enormous number of combinations unnecessarily.](../images/cf-1253d-harmonious-graph/1786304017091-943303925.png)

*Directly checking every possible triple of node numbers works correctly in principle but examines an enormous number of combinations unnecessarily.*

**python**

```python
def brute_force(n, m, edges):
    # Repeatedly scan every triple of node numbers for violations,
    # adding edges and rechecking until the graph becomes harmonious.
    # This becomes extremely slow, since checking every triple alone
    # already costs time proportional to the cube of the node count.
    pass
```

**java**

```java
static int bruteForce(int n, int m, int[][] edges) {
    // Repeatedly scan every triple of node numbers for violations.
    // Omitted here for brevity, mirrors the exhaustive check above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, int m, vector<pair<int,int>>& edges) {
    // Repeatedly scan every triple of node numbers for violations.
    // Omitted here for brevity, mirrors the exhaustive check above.
    return 0;
}
```

### Why the code is written this way

- Every possible triple of node numbers is directly checked for a harmonious property violation.
- Whenever a violation is found, an edge is conceptually added and the entire graph is rechecked from scratch.
- This approach becomes impractical extremely quickly, since the number of triples alone grows cubically with the node count.

---

## Analyze the Brute Force

This method is correct in principle but far too slow, since simply checking every triple of node numbers already costs time proportional to the cube of the total node count, and repeatedly rechecking the entire graph after every single fix makes this completely infeasible at this problem's scale of up to 200000 nodes.

> **Time and Space Complexity**
> 
> Time: at least O(n cubed) just for the triple checking, entirely impractical at this problem's scale.  
> Space: O(n) for tracking reachability information.

The key insight that makes this problem tractable is recognizing that checking every possible triple is entirely unnecessary, since the harmonious property reduces down to a much simpler condition about whether each connected component's node number range is unbroken and non overlapping with any other component.

---

## Optimize the Solution

Use a union find structure to find every initial connected component, compute each component's minimum and maximum node number, then sweep through these ranges sorted by minimum value, merging any overlapping ranges together, and compute the final answer from the difference between the original and final component counts.

- Build a union find structure and process every given edge to find the initial connected components.
- For every component, compute its minimum and maximum node number.
- Sort every component by its minimum node number, then sweep through them, merging any component whose range starts within the currently tracked reach, extending the reach as needed.
- The final answer is the total number of original components minus the total number of these final merged groups.

---

## Optimized Solution

### Dry run for the 14 node example

After processing every given edge, the initial components are found, with ranges 1 to 7, 3 to 8, 9 to 9, 10 to 10, 11 to 12, 13 to 13, and 14 to 14, giving 7 original components in total. Sorting by minimum value and sweeping through, the range 1 to 7 and the range 3 to 8 overlap, since 3 falls within 1 to 7, so they merge into a single combined range of 1 to 8. Every remaining range, 9 to 9, 10 to 10, 11 to 12, 13 to 13, and 14 to 14, does not overlap with the previous reach, so each remains its own separate final group, giving 6 final merged groups in total. The answer is 7 minus 6, which is exactly 1, matching the expected output.

### Why This Works

Since union find correctly and efficiently discovers every true initial connected component regardless of the order edges are processed in, and sorting these components by their minimum node number allows a single sweep to correctly identify every group of components whose ranges overlap and therefore must be merged, this approach exactly mirrors the well known classic technique for merging overlapping intervals. Because connecting k already internally connected components together always costs exactly k minus 1 additional edges, subtracting the final merged group count from the original component count directly gives the true minimum number of edges required.

![Sweeping through components sorted by minimum node number, merging overlapping ranges, correctly identifies every group requiring connection.](../images/cf-1253d-harmonious-graph/1786304018703-841733616.png)

*Sweeping through components sorted by minimum node number, merging overlapping ranges, correctly identifies every group requiring connection.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n):
        self.parent = list(range(n + 1))
        self.rank = [0] * (n + 1)

    def find(self, x):
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x

    def union(self, x, y):
        rx, ry = self.find(x), self.find(y)
        if rx == ry:
            return
        if self.rank[rx] < self.rank[ry]:
            rx, ry = ry, rx
        self.parent[ry] = rx
        if self.rank[rx] == self.rank[ry]:
            self.rank[rx] += 1


def solve(n, m, edges):
    dsu = DSU(n)
    for u, v in edges:
        dsu.union(u, v)

    comp_min = {}
    comp_max = {}
    for i in range(1, n + 1):
        root = dsu.find(i)
        if root not in comp_min:
            comp_min[root] = i
        comp_max[root] = i

    ranges = sorted((comp_min[r], comp_max[r]) for r in comp_min)
    original_count = len(ranges)

    merged_count = 0
    i = 0
    while i < len(ranges):
        cur_max = ranges[i][1]
        j = i + 1
        while j < len(ranges) and ranges[j][0] <= cur_max:
            cur_max = max(cur_max, ranges[j][1])
            j += 1
        merged_count += 1
        i = j

    return original_count - merged_count
```

**java**

```java
static int solve(int n, int m, int[][] edges) {
    // Build the initial components with union find, sort them by
    // minimum node number, sweep to merge overlapping ranges, then
    // return the original count minus the final merged group count.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
int solve(int n, int m, vector<pair<int,int>>& edges) {
    // Build the initial components with union find, sort them by
    // minimum node number, sweep to merge overlapping ranges, then
    // return the original count minus the final merged group count.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since union find with path compression and union by rank runs in nearly constant time per operation, and sorting the components by minimum node number costs O(n log n) while the merging sweep itself runs in linear time afterward, this approach already runs efficiently enough to comfortably handle this problem's largest allowed constraints, with sorting being the dominant remaining cost.

> **Why There Is Only One Real Rule Here**
> 
> Once every component's true range is correctly identified and overlapping ranges are correctly merged, subtracting the final group count from the original component count is already the simplest possible way to compute the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every triple, repeatedly fix violations) | At least O(n cubed) | O(n) | Correct in principle but entirely infeasible at this problem's scale. |
| Optimized (union find, then interval merging sweep) | O(n log n) dominated by sorting | O(n) | The expected answer, cleanly combining DSU based components with classic interval merging. |

---

## Key Takeaways

The core idea is that the harmonious property reduces to every connected component forming an unbroken, non overlapping range of node numbers, and finding the initial components with union find, then merging any overlapping ranges through a classic sweep, directly reveals the minimum number of edges needed.

### Common Mistakes

- Attempting to check every possible triple directly, which is correct but far too slow to ever finish at this problem's scale.
- Forgetting to sort components by their minimum node number before sweeping, which is essential for the merging logic to work correctly.
- Miscounting the final answer, forgetting that merging k original components together always costs exactly k minus 1 additional edges, not k edges.
- Not correctly extending the tracked reach during the sweep when a newly absorbed component's maximum extends further than what was previously tracked.

### Edge Cases

| Case | Detail |
|---|---|
| A graph with no edges at all | Every node forms its own single node component, and since no ranges overlap, 0 edges are needed if the components happen not to interleave, though generally many merges could still be required depending on structure. |
| A graph that is already fully harmonious | Every component's range is already unbroken and non overlapping with every other, requiring 0 additional edges. |
| A single component spanning almost the entire graph, missing just 1 isolated node in the middle | That isolated node's range falls entirely within the larger component's range, forcing a merge. |
| Many small components with ranges that chain together transitively | The sweep must correctly extend its tracked reach through the entire chain, not stop early after just the first overlap. |

### Interview Tips

This problem rewards recognizing that a seemingly complex property, defined over every possible triple of node numbers, actually reduces to a much simpler and more familiar interval merging condition once framed correctly around each component's minimum and maximum node number. Clearly explaining why merging k components always costs exactly k minus 1 edges, a standard spanning tree argument, demonstrates solid foundational graph theory reasoning layered on top of the union find and sorting technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if node numbers were not guaranteed distinct or sequential, think about how the entire range based reasoning would need to be reworked around whatever labeling scheme is actually used instead.  
>   
> If they say can you also report exactly which edges to add, think about connecting any 1 representative node from each original component being merged directly to another representative within the same final merged group.  
>   
> If they say what if edges could also be removed instead of only added, think about how this becomes a fundamentally different and generally much harder optimization problem.

### Interview Follow up Questions

- How would you also report exactly which specific edges should be added to achieve the minimum count?
- What if the harmonious property needed to hold only for some given subset of node triples instead of every possible triple?
- Can you explain precisely why merging k separate components always requires exactly k minus 1 additional edges?
- How would this problem change if edges could also be removed, not only added?

### Pattern Connections

- Union find for discovering initial connected components, a foundational technique before applying further structural analysis.
- Classic interval or range merging, a widely applicable technique whenever overlapping ranges need to be consolidated together.
- Spanning tree edge counting arguments, where connecting k separate groups always costs exactly k minus 1 edges.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time dominated by sorting the components by minimum node number, using O(n) space for the union find structure and component tracking.

---

## Final Summary

- Pattern: DSU for initial connected components, combined with classic interval merging on each component's node number range.
- Core Idea: a harmonious graph requires every component to form an unbroken, non overlapping range of node numbers.
- Time: O(n log n) for the optimized method, dominated by sorting, compared to a cubic or worse brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: merging k original components into 1 final group always costs exactly k minus 1 additional edges.
- Interview Difficulty: advanced, requiring the key translation from a triple based property into a range merging problem.
- One line memory trick: find components with union find, merge overlapping ranges, answer is original count minus final group count.

---

# Practice in the code editor

## Problem

You are given an undirected graph with n nodes and m edges. The nodes are numbered from 1 to n.

The graph is called harmonious if and only if the following property holds: for every triple of integers (l, m, r) such that 1 <= l < m < r <= n, if there is a path from node l to node r, then there is also a path from node l to node m.

In other words, in a harmonious graph, if from a node l you can reach a node r with l < r, then you must also be able to reach every node l + 1, l + 2, ..., r - 1 between them. Equivalently, every connected component must consist of a contiguous range of node numbers.

You may add new edges to the graph (an added edge connects two different nodes). Find the minimum number of edges you need to add to make the graph harmonious.

Input format: the first line contains two integers n and m, the number of nodes and the number of edges. Each of the next m lines contains two integers u_i and v_i, meaning there is an undirected edge between nodes u_i and v_i. The graph is simple: there are no self loops and no two edges connect the same pair of nodes.

Output format: print a single integer, the minimum number of edges that must be added so that the graph becomes harmonious.

## Examples

**Example 1**

```
Input:  n = 14, m = 8, edges = [[1,2],[2,7],[3,4],[6,3],[5,7],[3,8],[6,8],[11,12]]
Output: 1
```

Node 1 can reach node 7 (1 -> 2 -> 7) but cannot reach node 3, so the graph is not harmonious. Adding the single edge (2,4) merges the components {1,2,5,7} and {3,4,6,8} into {1,...,8}, which is a contiguous range; {11,12} and the isolated nodes are already fine. It is impossible with 0 edges, so the answer is 1.
**Example 2**

```
Input:  n = 200000, m = 3, edges = [[7,9],[9,8],[4,5]]
Output: 0
```

The non-trivial components are {7,8,9} and {4,5}; both are contiguous ranges and all other nodes are isolated, so the graph is already harmonious.

## Constraints

- `3 <= n <= 200000`
- `1 <= m <= min(n * (n - 1) / 2, 200000)`
- `1 <= u_i, v_i <= n`
- `u_i != v_i`
- `There are no self loops and no multiple edges`

## Hints

<details><summary>Hint 1</summary>

A harmonious component's node numbers must form an unbroken consecutive range.

</details>

<details><summary>Hint 2</summary>

Find initial components with union find, then compute each one's min and max node number.

</details>

<details><summary>Hint 3</summary>

Sort by minimum value and merge overlapping ranges; the answer is original components minus final merged groups.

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
        int n = sc.nextInt(), m = sc.nextInt();
        int[][] edges = new int[m][2];
        for (int i = 0; i < m; i++) { edges[i][0] = sc.nextInt(); edges[i][1] = sc.nextInt(); }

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
14 8
1 2
2 7
3 4
6 3
5 7
3 8
6 8
11 12
```

Expected output:

```
1
```
**Test 2**

Input:

```
200000 3
7 9
9 8
4 5
```

Expected output:

```
0
```

