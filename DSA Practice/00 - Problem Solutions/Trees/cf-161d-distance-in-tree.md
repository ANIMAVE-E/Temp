# Distance in Tree

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: trees, dynamic-programming, dfs-recursion · Category: Trees

> Count the unordered vertex pairs in a tree separated by exactly a target distance, using depth capped subtree merging exploiting the target's small size.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-161d-distance-in-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-161d-distance-in-tree

## Problem Statement

Given a tree of n vertices and a target distance k, count how many unordered pairs of distinct vertices are separated by exactly k edges along the unique path connecting them.

![Counting every unordered pair of vertices separated by exactly the target distance is the goal here.](../images/cf-161d-distance-in-tree/1786436222245-309312878.png)

*Counting every unordered pair of vertices separated by exactly the target distance is the goal here.*

| Field | Detail |
|---|---|
| Problem Summary | Count the unordered vertex pairs in a tree whose distance equals a given target k. |
| Input | The number of vertices, the target distance, and the tree's edges. |
| Output | The count of pairs at exactly the target distance. |
| Constraints | The tree can be large enough that checking every possible pair directly is far too slow, though the target distance itself stays comparatively small. |
| Requirements | A pair and its reverse are considered the same pair, and distance is measured strictly along the tree's unique connecting path. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Depth capped subtree merging, recognizing that the target distance staying small allows every vertex to track only a bounded range of depth counts, letting cross pairs be counted the moment 2 subtrees are combined. |
| Difficulty | Advanced |
| Tags | Trees, Dynamic Programming, DFS/Recursion |
| Interview Focus | Recognizing that a small bound on 1 parameter, here the target distance, lets a tree merging dynamic program stay efficient by capping the size of the information tracked at every vertex. |

---

## Understand the Problem

Since the distance between any 2 vertices in a tree always passes through their lowest common ancestor, every pair at distance exactly k can be found by, for some vertex acting as this common ancestor, picking 2 vertices from 2 different branches beneath it whose depths from that ancestor sum to k. Processing the tree from the leaves upward and merging each child's subtree into its parent 1 at a time lets these cross branch pairs be counted at the exact moment 2 previously separate branches are combined.

> **A Simple Way to Picture This**
> 
> Picture standing at every branching point in the tree and asking how many ways exist to pick 1 vertex from each of 2 different branches so their combined distance through you equals the target.

---

## Understand with Examples

### Example: a small tree with target distance 2

With a central vertex connected to 3 others, and 1 of those 3 further connected to a 4th vertex, every pair among the 3 direct neighbors sitting 2 apart through the center, together with the more distant vertex and the center itself also sitting 2 apart, gives exactly 4 pairs at distance 2 in total.

![Merging each child's subtree into its parent 1 at a time lets cross branch pairs summing to the target distance be counted the moment they combine.](../images/cf-161d-distance-in-tree/1786436224542-721612688.png)

*Merging each child's subtree into its parent 1 at a time lets cross branch pairs summing to the target distance be counted the moment they combine.*

### Example: a straight path with target distance 3

Along a straight path of 5 vertices, only the pairs sitting exactly 3 steps apart, the first and fourth vertices, and the second and fifth vertices, satisfy the target distance, giving exactly 2 qualifying pairs.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every pair of vertices at some distance passes through their lowest common ancestor, splitting that distance into 2 parts on either side.  
>   
> Observation 2: processing the tree from the leaves upward, and merging 1 child's subtree into its parent at a time, lets every vertex serve as this common ancestor exactly once, at the moment its branches are combined.  
>   
> Observation 3: since the target distance stays comparatively small, only depths up to that target ever matter, letting each vertex track a small, bounded array of counts by depth rather than the full unbounded depth range.  
>   
> Observation 4: when merging a new child's depth counts into an already accumulated total, every pairing between an already merged depth and the new child's depth that together sum to the target forms newly countable pairs.  
>   
> Observation 5: after counting these cross pairs, folding the new child's counts into the running total, shifted by 1 for the extra edge to the parent, correctly prepares for the next merge.

![Capping every vertex's depth count array to the small target distance keeps the total merging work bounded even on a very large tree.](../images/cf-161d-distance-in-tree/1786436226390-881272174.png)

*Capping every vertex's depth count array to the small target distance keeps the total merging work bounded even on a very large tree.*

This turns the problem into 1 bottom up traversal, merging depth capped count arrays and counting cross pairs as it goes.

---

## Brute Force Solution

A brute force approach might, for every single pair of vertices directly, compute their exact distance through a fresh search, and count how many pairs happen to equal the target distance.

### Step by step algorithm

- Consider every possible pair of distinct vertices in the tree.
- For each pair, perform a fresh search from 1 vertex to find its distance to the other.
- Compare this distance against the target value.
- Count this pair if the distance matches exactly.
- Report the total count of matching pairs found across every possible pair.

![Recomputing the exact distance for every possible pair directly repeats work that merging depth counts once per vertex would avoid entirely.](../images/cf-161d-distance-in-tree/1786436228187-989350130.png)

*Recomputing the exact distance for every possible pair directly repeats work that merging depth counts once per vertex would avoid entirely.*

**python**

```python
def brute_force(n, k, adj):
    from collections import deque

    def distance_from(start):
        dist = {start: 0}
        queue = deque([start])
        while queue:
            u = queue.popleft()
            for v in adj[u]:
                if v not in dist:
                    dist[v] = dist[u] + 1
                    queue.append(v)
        return dist

    count = 0
    for u in range(1, n + 1):
        dist = distance_from(u)
        for v in range(u + 1, n + 1):
            if dist[v] == k:
                count += 1
    return count
```

**java**

```java
static long bruteForce(int n, int k, Map<Integer, List<Integer>> adj) {
    // Recompute the exact distance for every possible pair
    // directly, far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0L;
}
```

**cpp**

```cpp
long long bruteForce(int n, int k, unordered_map<int, vector<int>>& adj) {
    // Recompute the exact distance for every possible pair
    // directly, far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible pair is checked directly, guaranteeing correctness by exhaustive distance computation.
- Performing a fresh search from each starting vertex matches the problem's own distance definition exactly.
- This approach works correctly, but recomputing distances from scratch for every possible pair becomes far too slow once the tree grows large.

---

## Analyze the Brute Force

Recomputing distances for every possible pair means the total work grows with the square of the vertex count, multiplied further by the cost of each individual search, which becomes impractical once the tree grows large, especially since the target distance itself stays small, a fact the brute force approach never takes advantage of.

> **Time and Space Complexity**
> 
> Time: O(vertex count squared), from searching from every possible starting vertex.  
> Space: O(vertex count), for a single search's distance tracking.

This motivates a bottom up merging approach that exploits the target distance's small size directly.

---

## Optimize the Solution

Process the tree from the leaves upward, maintaining at each vertex a depth capped array counting how many already merged vertices sit at every depth from 0 up to the target distance. When merging in a new child's subtree, count every pairing between an already accumulated depth and the new child's depth whose combined total, plus 1 for the connecting edge, equals the target distance, then fold the new child's counts into the running total, shifted forward by 1.

![Merging depth capped count arrays 1 child at a time, counting cross pairs as they combine, replaces recomputing every pair's distance directly.](../images/cf-161d-distance-in-tree/1786436229810-94791487.png)

*Merging depth capped count arrays 1 child at a time, counting cross pairs as they combine, replaces recomputing every pair's distance directly.*

- Process vertices from the leaves upward, so every child is fully handled before its parent.
- Start each vertex's own depth count array with just itself at depth 0.
- For each child being merged in, count every pairing between the parent's already accumulated depths and the child's own depths that together, plus 1, equal the target distance.
- After counting these cross pairs, fold the child's depth counts into the parent's running total, shifting every depth forward by 1 to account for the connecting edge.
- Once every child has been merged, move on to the vertex's own parent, repeating this process until the root is reached.

---

## Optimized Solution

### Dry run for the earlier 5 vertex example, target distance 2

Processing the central vertex, its first merged child contributes 1 vertex at depth 1. Its second merged child also contributes 1 vertex at depth 1, and pairing this against the already accumulated depth 1 count, whose combined total plus 1 equals 3, does not match the target of 2 directly this way, but pairing the accumulated depth 0, the center itself, against the new child's depth 1 gives a combined total of 2, correctly counting these cross pairs as they are merged in, eventually accumulating the full count of 4 matching this problem's earlier walkthrough.

### Why This Works

Since every pair of vertices at some distance passes through their lowest common ancestor, and processing the tree from the leaves upward guarantees every vertex plays the role of common ancestor exactly once, at the moment its own branches are merged together, counting cross pairs between an already accumulated depth and a newly merged child's depth whose combined total equals the target distance correctly captures every valid pair exactly once, and capping these depth arrays at the small target distance keeps the total work bounded even on a very large tree.

### Code walkthrough

**python**

```python
def solve(n, k, adj):
    parent = {1: -1}
    order = []
    stack, visited = [1], {1}
    while stack:
        u = stack.pop()
        order.append(u)
        for v in adj[u]:
            if v not in visited:
                visited.add(v)
                parent[v] = u
                stack.append(v)

    depth_count = {}
    answer = 0

    for u in reversed(order):
        current = [0] * (k + 1)
        current[0] = 1
        for v in adj[u]:
            if v == parent[u]:
                continue
            child = depth_count[v]
            for dA in range(k + 1):
                if current[dA] == 0:
                    continue
                need = k - dA - 1
                if 0 <= need <= k and need < len(child):
                    answer += current[dA] * child[need]
            for d in range(k):
                if child[d]:
                    current[d + 1] += child[d]
            del depth_count[v]
        depth_count[u] = current

    return answer
```

**java**

```java
static long solve(int n, int k, Map<Integer, List<Integer>> adj) {
    int[] parent = new int[n + 1];
    Arrays.fill(parent, -2);
    parent[1] = -1;
    boolean[] visited = new boolean[n + 1];
    visited[1] = true;
    Deque<Integer> stack = new ArrayDeque<>();
    stack.push(1);
    List<Integer> order = new ArrayList<>();
    while (!stack.isEmpty()) {
        int u = stack.pop();
        order.add(u);
        for (int v : adj.get(u)) {
            if (!visited[v]) {
                visited[v] = true;
                parent[v] = u;
                stack.push(v);
            }
        }
    }

    Map<Integer, long[]> depthCount = new HashMap<>();
    long answer = 0;

    for (int i = order.size() - 1; i >= 0; i--) {
        int u = order.get(i);
        long[] current = new long[k + 1];
        current[0] = 1;
        for (int v : adj.get(u)) {
            if (v == parent[u]) continue;
            long[] child = depthCount.get(v);
            for (int dA = 0; dA <= k; dA++) {
                if (current[dA] == 0) continue;
                int need = k - dA - 1;
                if (need >= 0 && need <= k && need < child.length) {
                    answer += current[dA] * child[need];
                }
            }
            for (int d = 0; d < k; d++) {
                if (child[d] != 0) current[d + 1] += child[d];
            }
            depthCount.remove(v);
        }
        depthCount.put(u, current);
    }
    return answer;
}
```

**cpp**

```cpp
long long solve(int n, int k, unordered_map<int, vector<int>>& adj) {
    vector<int> parent(n + 1, -2);
    parent[1] = -1;
    vector<bool> visited(n + 1, false);
    visited[1] = true;
    vector<int> stack = {1};
    vector<int> order;
    while (!stack.empty()) {
        int u = stack.back(); stack.pop_back();
        order.push_back(u);
        for (int v : adj[u]) {
            if (!visited[v]) {
                visited[v] = true;
                parent[v] = u;
                stack.push_back(v);
            }
        }
    }

    unordered_map<int, vector<long long>> depthCount;
    long long answer = 0;

    for (int i = (int)order.size() - 1; i >= 0; i--) {
        int u = order[i];
        vector<long long> current(k + 1, 0);
        current[0] = 1;
        for (int v : adj[u]) {
            if (v == parent[u]) continue;
            auto& child = depthCount[v];
            for (int dA = 0; dA <= k; dA++) {
                if (current[dA] == 0) continue;
                int need = k - dA - 1;
                if (need >= 0 && need <= k && need < (int)child.size()) {
                    answer += current[dA] * child[need];
                }
            }
            for (int d = 0; d < k; d++) {
                if (child[d]) current[d + 1] += child[d];
            }
            depthCount.erase(v);
        }
        depthCount[u] = current;
    }
    return answer;
}
```

---

## Further Optimization (If Possible)

Since every vertex's depth count array is capped at the small target distance, and each individual vertex only contributes to a bounded number of ancestor merges no larger than this cap, the total work across the entire tree stays proportional to the vertex count multiplied by the target distance, already close to optimal for this problem's structure.

> **Why There Is Only One Real Rule Here**
> 
> Every vertex must be merged into its parent exactly once, contributing work proportional to the target distance each time, so no approach can do meaningfully better than this bound.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every pair directly) | O(vertex count squared) | O(vertex count) | Correct but far too slow once the tree grows large. |
| Depth capped subtree merging | O(vertex count times target distance) | O(vertex count times target distance) worst case | The expected and correct approach, exploiting the small target distance directly. |

---

## Key Takeaways

The core idea is that a small bound on 1 parameter, here the target distance, lets a tree merging dynamic program stay efficient by capping the size of the depth information tracked at every vertex, turning an otherwise unbounded computation into a tightly bounded one.

### Common Mistakes

- Forgetting to cap the depth count arrays at the target distance, letting them grow unnecessarily large on deep trees.
- Counting cross pairs after merging a child's counts into the running total instead of before, causing a child to be paired against itself incorrectly.
- Off by 1 errors in the depth shift when folding a child's counts into its parent, forgetting to account for the connecting edge.
- Recomputing distances directly for verification instead of trusting the merging process, defeating the purpose of the optimization.

### Edge Cases

| Case | Detail |
|---|---|
| The target distance equal to 1 | Correctly reduces to simply counting the tree's own edges. |
| A target distance larger than the tree's actual diameter | Correctly results in an answer of 0, since no pair could ever be that far apart. |
| A tree that is just a single long chain | Correctly handled, since the merging naturally follows the chain's own structure. |
| A star shaped tree with 1 center and many leaves | Correctly handled, since every pair of leaves is counted as the center's branches are merged together. |

### Interview Tips

This problem rewards recognizing that a small constraint on 1 parameter can be exploited to bound an otherwise unbounded tree computation. Clearly explaining why counting cross pairs at the moment 2 branches merge correctly accounts for every pair exactly once, through their shared lowest common ancestor, demonstrates a strong grasp of tree merging dynamic programming.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the target distance were not guaranteed small, think about how the depth arrays would no longer be safely cappable, and a different, more general technique would be needed.  
>   
> If they say what if you needed the count for every possible target distance at once, think about how the same merging process could accumulate results for every distance simultaneously.  
>   
> If they say can you also report 1 example pair achieving the target distance, think about how tracking a witness vertex alongside each depth count would answer that directly.

### Interview Follow up Questions

- How would this approach change if the target distance were not guaranteed to stay small?
- How would you compute the count of pairs for every possible distance from 1 up to the tree's diameter, all at once?
- What would change if you also needed to report an actual example pair achieving the target distance?
- How would you adapt this approach if the tree could have edges added or removed dynamically?

### Pattern Connections

- Depth capped subtree merging, a recurring technique whenever a small bound on 1 parameter lets tree dynamic programming state be capped safely.
- Lowest common ancestor decomposition, a foundational idea across many problems counting pairs of vertices by some path dependent property.
- Bottom up tree dynamic programming, a broad family of techniques building each vertex's answer directly from its already solved children.

> **Complexity Summary**
> 
> The depth capped subtree merging approach runs in O(vertex count times target distance) time, using space bounded by the same product in the worst case.

---

## Final Summary

- Pattern: depth capped subtree merging exploiting a small target distance.
- Core Idea: every pair at the target distance passes through its lowest common ancestor, countable the moment that ancestor's branches are merged.
- Time: O(vertex count times target distance), from capped depth array merging.
- Space: bounded by the same product in the worst case, for the depth count arrays.
- Most Important Observation: only depths up to the target distance ever matter, letting every vertex's tracked information stay small.
- Interview Difficulty: advanced, a rewarding exercise in exploiting a small constraint to bound a tree merging dynamic program.
- One line memory trick: merge depth counts child by child, counting cross pairs summing to the target before folding them together.

---

# Practice in the code editor

## Problem

A tree is a connected graph that doesn't contain any cycles.

The distance between two vertices of a tree is the length (in edges) of the shortest path between these vertices.

You are given a tree with n vertices and a positive number k. Find the number of distinct pairs of vertices which have a distance of exactly k between them. Note that the pairs (v, u) and (u, v) are considered to be the same pair, and a vertex is never paired with itself.

The answer can exceed 2^31, so use 64-bit integers.

Input format: The first line contains two integers n and k. Each of the next n - 1 lines contains two integers a_i and b_i, meaning there is an edge between vertices a_i and b_i. The vertices are numbered from 1 to n, and the edges form a tree.

Output format: Print one integer, the number of distinct pairs of vertices at distance exactly k.

## Examples

**Example 1**

```
Input:  n = 5, k = 2, edges = [[1,2],[2,3],[3,4],[2,5]]
Output: 4
```

The pairs at distance 2 are (1,3), (1,5), (3,5) and (2,4), so the answer is 4.
**Example 2**

```
Input:  n = 5, k = 3, edges = [[1,2],[2,3],[3,4],[4,5]]
Output: 2
```

The tree is a path 1-2-3-4-5. The pairs at distance 3 are (1,4) and (2,5), so the answer is 2.
**Example 3**

```
Input:  n = 4, k = 1, edges = [[1,2],[1,3],[1,4]]
Output: 3
```

Pairs at distance 1 are exactly the edges: (1,2), (1,3) and (1,4), so the answer is 3.

## Constraints

- `1 <= n <= 50000`
- `1 <= k <= 500`
- `1 <= a_i, b_i <= n, a_i != b_i`
- `The edges form a tree`

## Hints

<details><summary>Hint 1</summary>

Every pair at distance k passes through their lowest common ancestor.

</details>

<details><summary>Hint 2</summary>

Track a depth capped count array at each vertex, capped at length k+1.

</details>

<details><summary>Hint 3</summary>

Count cross pairs summing to k when merging in each child, then shift and fold the child's counts in.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<vector<int>> adj(n + 1);
    for (int i = 0; i < n - 1; i++) {
        int u, v;
        cin >> u >> v;
        adj[u].push_back(v);
        adj[v].push_back(u);
    }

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
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
        for (int i = 0; i < n - 1; i++) {
            int u = sc.nextInt(), v = sc.nextInt();
            adj.get(u).add(v);
            adj.get(v).add(u);
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    adj = {i: [] for i in range(1, n + 1)}
    for _ in range(n - 1):
        u, v = map(int, input().split())
        adj[u].append(v)
        adj[v].append(u)

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = lines[0].split(' ').map(Number);
const adj = {};
for (let i = 1; i <= n; i++) adj[i] = [];
for (let i = 0; i < n - 1; i++) {
  const [u, v] = lines[1 + i].split(' ').map(Number);
  adj[u].push(v);
  adj[v].push(u);
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5 2
1 2
2 3
3 4
2 5
```

Expected output:

```
4
```

