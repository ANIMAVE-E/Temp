# Apple Tree

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: trees, dfs-recursion, combinatorics · Category: Trees

> Count achievable landing pairs for 2 independently wandering apples on a tree, using precomputed subtree leaf counts multiplied per query.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1843d-apple-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1843d-apple-tree

## Problem Statement

Given a tree rooted at vertex 1, whenever the tree is shaken, every apple currently sitting at some vertex either moves to any 1 of that vertex's children, chosen freely, or falls off the tree if that vertex has no children. For each query giving 2 starting vertices, 1 apple begins at each, and both apples move completely independently of each other, eventually each falling off at some leaf. Count how many distinct ordered pairs of landing leaves are achievable across every possible combination of choices.

![2 apples starting at given vertices wander independently down to some leaf, and the goal is to count every achievable pair of landing spots.](../images/cf-1843d-apple-tree/1786435532211-924490037.png)

*2 apples starting at given vertices wander independently down to some leaf, and the goal is to count every achievable pair of landing spots.*

| Field | Detail |
|---|---|
| Problem Summary | For each query giving 2 starting vertices, count the achievable ordered pairs of leaves the 2 independently wandering apples could land on. |
| Input | The tree's edges, followed by several queries each giving 2 starting vertices. |
| Output | For each query, the count of achievable landing pairs. |
| Constraints | The tree and the number of queries can both be large enough that tracing every possible path directly is far too slow. |
| Requirements | The 2 apples in a query move entirely independently, and their landing leaves may coincide. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Subtree leaf counting combined with independent multiplication, recognizing that a single apple's reachable landing spots are exactly the leaves of its own starting subtree, and 2 independent choices multiply together. |
| Difficulty | Beginner |
| Tags | Trees, DFS/Recursion, Combinatorics |
| Interview Focus | Recognizing that an unconstrained downward wandering process reaches exactly the leaves of the current subtree, turning a seemingly probabilistic question into a simple precomputed counting formula. |

---

## Understand the Problem

Since an apple sitting at some vertex may move to any 1 of its children at every single shake, and this choice is made completely freely each time, the apple can eventually reach any leaf that lies within that vertex's own subtree, and it can never reach a leaf outside of it, since it only ever moves downward toward its own descendants. This means the number of distinct landing spots reachable from any given starting vertex is exactly the number of leaves inside that vertex's subtree, including the vertex itself if it happens to already be a leaf.

> **A Simple Way to Picture This**
> 
> Picture dropping a ball into 1 branch of a tree shaped maze, it can roll down through any sequence of forks it likes, but it can never end up in a completely different branch than the 1 it started falling into.

---

## Understand with Examples

### Example: a chain leading to 2 leaves

With the root connected down through a single chain to a vertex that then splits into 2 leaves, an apple starting anywhere along this chain can eventually reach either of the 2 leaves, giving a reachable count of 2 for every vertex along that chain, and a reachable count of 1 for each leaf itself, since a leaf has nowhere left to wander.

![Precomputing the leaf count of every vertex's subtree once lets each query be answered directly by multiplying 2 already known values.](../images/cf-1843d-apple-tree/1786435534568-187430459.png)

*Precomputing the leaf count of every vertex's subtree once lets each query be answered directly by multiplying 2 already known values.*

### Example: why independence means multiplication

If 1 apple starting vertex has 2 reachable leaves and another starting vertex also has 2 reachable leaves, then since the 2 apples' choices are made completely independently of each other, every 1 of the first apple's 2 possible landings can be freely combined with every 1 of the second apple's 2 possible landings, giving 4 total achievable ordered pairs.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: an apple starting at some vertex can only ever move downward toward its own descendants, never anywhere outside its starting subtree.  
>   
> Observation 2: since every child can be freely chosen at every step, the apple can eventually reach any leaf within its starting subtree, and every such leaf is genuinely achievable.  
>   
> Observation 3: the count of achievable landing spots for a starting vertex is therefore exactly the number of leaves contained in that vertex's own subtree.  
>   
> Observation 4: since the 2 apples in a query move entirely independently, every achievable landing spot for the first can be paired with every achievable landing spot for the second.  
>   
> Observation 5: this means each query's answer is simply the product of the 2 starting vertices' own leaf counts, both of which can be precomputed once for the entire tree.

![An apple's reachable landing spots are exactly the leaves of its own starting subtree, and 2 independent apples' achievable pairs multiply these 2 counts together.](../images/cf-1843d-apple-tree/1786435536415-434180092.png)

*An apple's reachable landing spots are exactly the leaves of its own starting subtree, and 2 independent apples' achievable pairs multiply these 2 counts together.*

This turns the problem into 1 traversal precomputing leaf counts, followed by answering every query with a single multiplication.

---

## Brute Force Solution

A brute force approach might, for every query, explicitly explore every possible path each apple could take from its starting vertex, collecting every leaf reachable this way, and then counting every combination of a reachable leaf for the first apple with a reachable leaf for the second.

### Step by step algorithm

- For each query's first starting vertex, explore its entire subtree to collect every leaf reachable from it.
- Repeat this same exploration separately for the second starting vertex.
- Multiply the number of leaves found for the first vertex by the number found for the second.
- Report this product as the answer for the current query.
- Repeat this entire process independently for every query given.

![Re-exploring each starting vertex's subtree from scratch for every query repeats work that precomputing leaf counts once would avoid entirely.](../images/cf-1843d-apple-tree/1786435538430-338313049.png)

*Re-exploring each starting vertex's subtree from scratch for every query repeats work that precomputing leaf counts once would avoid entirely.*

**python**

```python
def brute_force(n, adj, queries):
    def count_leaves(start, parent):
        children = [v for v in adj[start] if v != parent]
        if not children:
            return 1
        return sum(count_leaves(c, start) for c in children)

    results = []
    for x, y in queries:
        results.append(count_leaves(x, -1) * count_leaves(y, -1))
    return results
```

**java**

```java
static long[] bruteForce(int n, List<List<Integer>> adj, int[][] queries) {
    // Re-explore each starting vertex's subtree from scratch
    // for every query, far too slow once queries pile up.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return new long[queries.length];
}
```

**cpp**

```cpp
vector<long long> bruteForce(int n, vector<vector<int>>& adj, vector<pair<int,int>>& queries) {
    // Re-explore each starting vertex's subtree from scratch
    // for every query, far too slow once queries pile up.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {};
}
```

### Why the code is written this way

- Every query re-explores its starting vertices directly, guaranteeing correctness by exhaustive counting.
- Recursively summing leaf counts from children matches the problem's own subtree structure exactly.
- This approach works correctly, but repeating this exploration separately for every single query becomes far too slow once there are many queries on a large tree.

---

## Analyze the Brute Force

Re-exploring each starting vertex's subtree for every single query means the total work grows with the number of queries multiplied by the size of the tree, which becomes impractical once both grow large, especially since a vertex's own leaf count never changes between queries and only ever needs to be computed once for the entire tree.

> **Time and Space Complexity**
> 
> Time: O(number of queries times tree size), from re-exploring subtrees repeatedly.  
> Space: O(tree size), for the recursion.

This motivates precomputing every vertex's own leaf count once, before answering any queries at all.

---

## Optimize the Solution

Compute the leaf count of every vertex's subtree once, using a single traversal from the leaves upward, where a leaf's own count is 1 and every other vertex's count is the sum of its children's counts. Then answer each query directly by multiplying the 2 relevant precomputed leaf counts together.

![Precomputing leaf counts once and multiplying them per query replaces re-exploring subtrees for every single query.](../images/cf-1843d-apple-tree/1786435540198-394153476.png)

*Precomputing leaf counts once and multiplying them per query replaces re-exploring subtrees for every single query.*

- Root the tree at vertex 1 and determine every vertex's children.
- Process vertices from the leaves upward, setting a leaf's own count to 1.
- For every other vertex, sum the leaf counts of all of its children to get its own leaf count.
- Once every vertex's leaf count is known, answer each query by multiplying the leaf counts of its 2 given starting vertices.
- Report this product as the answer for every query.

---

## Optimized Solution

### Dry run for a small tree

With a chain from the root down to a vertex splitting into 2 leaves, the leaf count of every vertex along the chain is 2, and the leaf count of each leaf itself is 1. A query starting both apples at the branching vertex gives 2 times 2 equals 4 achievable pairs, while a query starting 1 apple at a leaf and the other at the branching vertex gives 1 times 2 equals 2 achievable pairs.

### Why This Works

Since an apple can only ever move downward within its own starting subtree, and every child can be freely chosen at each step, every single leaf inside that subtree is genuinely achievable as a final landing spot, making the leaf count of a vertex's subtree exactly equal to its number of achievable outcomes, and since the 2 apples in a query move entirely independently of each other, every achievable outcome for 1 can be freely paired with every achievable outcome for the other, making the final answer exactly the product of their 2 individual leaf counts.

### Code walkthrough

**python**

```python
def solve(n, adj, queries):
    parent = [0] * (n + 1)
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

    leaf_count = [0] * (n + 1)
    has_child = [False] * (n + 1)
    for u in order:
        if parent[u] != 0:
            has_child[parent[u]] = True

    for u in reversed(order):
        if not has_child[u]:
            leaf_count[u] = 1
        if parent[u] != 0:
            leaf_count[parent[u]] += leaf_count[u]

    results = []
    for x, y in queries:
        results.append(leaf_count[x] * leaf_count[y])
    return results
```

**java**

```java
static long[] solve(int n, List<List<Integer>> adj, int[][] queries) {
    int[] parent = new int[n + 1];
    int[] order = new int[n];
    boolean[] visited = new boolean[n + 1];
    visited[1] = true;
    Deque<Integer> stack = new ArrayDeque<>();
    stack.push(1);
    int idx = 0;
    while (!stack.isEmpty()) {
        int u = stack.pop();
        order[idx++] = u;
        for (int v : adj.get(u)) {
            if (!visited[v]) {
                visited[v] = true;
                parent[v] = u;
                stack.push(v);
            }
        }
    }

    boolean[] hasChild = new boolean[n + 1];
    for (int u : order) if (parent[u] != 0) hasChild[parent[u]] = true;

    long[] leafCount = new long[n + 1];
    for (int i = idx - 1; i >= 0; i--) {
        int u = order[i];
        if (!hasChild[u]) leafCount[u] = 1;
        if (parent[u] != 0) leafCount[parent[u]] += leafCount[u];
    }

    long[] results = new long[queries.length];
    for (int i = 0; i < queries.length; i++) {
        results[i] = leafCount[queries[i][0]] * leafCount[queries[i][1]];
    }
    return results;
}
```

**cpp**

```cpp
vector<long long> solve(int n, vector<vector<int>>& adj, vector<pair<int,int>>& queries) {
    vector<int> parent(n + 1, 0);
    vector<int> order;
    vector<bool> visited(n + 1, false);
    visited[1] = true;
    vector<int> stack = {1};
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

    vector<bool> hasChild(n + 1, false);
    for (int u : order) if (parent[u] != 0) hasChild[parent[u]] = true;

    vector<long long> leafCount(n + 1, 0);
    for (int i = (int)order.size() - 1; i >= 0; i--) {
        int u = order[i];
        if (!hasChild[u]) leafCount[u] = 1;
        if (parent[u] != 0) leafCount[parent[u]] += leafCount[u];
    }

    vector<long long> results;
    for (auto& [x, y] : queries) {
        results.push_back(leafCount[x] * leafCount[y]);
    }
    return results;
}
```

---

## Further Optimization (If Possible)

Since every vertex's leaf count is computed exactly once during the single upward pass, and every query is then answered in constant time using these precomputed values, this approach already runs close to optimal, dominated only by the unavoidable cost of reading the tree and the queries.

> **Why There Is Only One Real Rule Here**
> 
> Every vertex must be visited at least once to determine whether it is a leaf, so no approach can skip fewer than 1 full pass over the tree.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (re-explore per query) | O(number of queries times tree size) | O(tree size), for the recursion | Correct but far too slow once queries pile up on a large tree. |
| Precomputed leaf counts, multiplied per query | O(tree size plus number of queries) | O(tree size), for storing leaf counts | The expected and correct approach, answering every query in constant time. |

---

## Key Takeaways

The core idea is that an unconstrained downward wandering process reaches exactly the leaves of its starting subtree, turning what looks like a complex reachability question into a simple precomputed leaf counting formula, with independent choices combining through multiplication.

### Common Mistakes

- Recomputing leaf counts separately for every query instead of precomputing them once for the entire tree.
- Forgetting that the 2 apples' landing leaves are allowed to coincide, and undercounting as a result.
- Using a numeric type too small to hold the product of 2 large leaf counts, causing overflow.
- Miscounting a vertex with children as a leaf, or vice versa, due to an off by 1 error in detecting children.

### Edge Cases

| Case | Detail |
|---|---|
| Both starting vertices being the exact same vertex | Correctly results in that vertex's own leaf count squared. |
| A starting vertex that is itself already a leaf | Correctly results in a leaf count of 1 for that vertex, meaning it always lands on itself. |
| The root itself as a starting vertex | Correctly results in the leaf count of the entire tree, since the apple could wander anywhere within it. |
| A tree that is just a single long chain | Correctly results in a leaf count of 1 for every vertex along the chain, since only 1 leaf exists at its very end. |

### Interview Tips

This problem rewards recognizing that an unconstrained, freely chosen downward process reaches exactly the full set of leaves within its starting subtree, nothing more and nothing less. Clearly explaining why independence between the 2 apples turns the final counting question into a simple multiplication demonstrates a solid grasp of combining independent counting results.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the 2 apples needed to land on different leaves, think about how the simple multiplication would need to subtract out the cases where both land on the exact same leaf.  
>   
> If they say what if there were 3 or more independent apples instead of just 2, think about how the same multiplication idea extends directly to a product of 3 or more leaf counts.  
>   
> If they say can you also report the actual reachable leaves, not just their count, think about how a single traversal collecting them directly would answer that.

### Interview Follow up Questions

- How would this approach change if the 2 apples were required to land on 2 different leaves?
- How would you extend this approach to 3 or more independently wandering apples in a single query?
- What would change if you needed to report the actual set of reachable leaves, not just their count?
- How would you adapt this approach if the tree could have vertices added or removed between queries?

### Pattern Connections

- Subtree leaf counting, a foundational computation across many tree based reachability and counting problems.
- Independent event multiplication, a widely applicable counting principle whenever 2 unrelated choices need to be combined.
- Precomputation before queries, a common strategy whenever the same underlying structure is queried repeatedly.

> **Complexity Summary**
> 
> The precomputed leaf counts, multiplied per query approach runs in O(tree size plus number of queries) time, using O(tree size) space for storing leaf counts.

---

## Final Summary

- Pattern: subtree leaf counting combined with independent multiplication.
- Core Idea: an apple's reachable landing spots are exactly the leaves of its own starting subtree, and 2 independent apples' outcomes multiply together.
- Time: O(tree size plus number of queries), from 1 precomputation pass and constant time queries.
- Space: O(tree size), for storing leaf counts.
- Most Important Observation: an unconstrained downward wandering process reaches every leaf within its starting subtree, and none outside it.
- Interview Difficulty: beginner, a clean introduction to subtree leaf counting combined with independent event multiplication.
- One line memory trick: precompute each vertex's leaf count once, then multiply the 2 relevant counts per query.

---

# Practice in the code editor

## Problem

Timofey has an apple tree growing in his garden. It is a rooted tree of n vertices with the root at vertex 1 (the vertices are numbered from 1 to n). The tree grows with its root upwards, so the children of a vertex hang below it.

The apple tree is quite young, so only two apples will grow on it. Apples will grow at certain vertices (these vertices may be the same). After the apples grow, Timofey starts shaking the apple tree until the apples fall. Each time Timofey shakes the tree, the following happens to each of the apples independently:
- let the apple currently be at vertex u;
- if vertex u has a child, the apple moves to one of its children (if there are several, it can move to any of them);
- otherwise, u is a leaf and the apple falls from the tree.

It can be shown that after a finite time both apples fall from the tree, and an apple always falls from a leaf of the subtree of the vertex where it grew.

Timofey has q assumptions about where the apples can grow. In each assumption the apples grow at vertices x and y, and he wants to know the number of pairs of vertices (a, b) from which the apples can fall, where a is a vertex from which the apple from x can fall and b is a vertex from which the apple from y can fall. Pairs are ordered, so (a, b) and (b, a) are counted separately when a != b.

This version contains a single tree with its queries, not several test cases.

Input format: The first line contains an integer n, the number of vertices. Each of the next n - 1 lines contains two integers u and v, an edge of the tree (edges are undirected; the tree is rooted at vertex 1). The next line contains an integer q, the number of assumptions. Each of the next q lines contains two integers x and y, the vertices where the apples grow.

Output format: Print q lines. The i-th line must contain a single integer: the number of pairs of vertices from which the two apples can fall for the i-th assumption. The answer can exceed 2^31, so use 64 bit integers.

## Examples

**Example 1**

```
Input:  n = 5, edges = [[1, 2], [3, 4], [5, 3], [3, 2]], queries = [[3, 4], [5, 1], [4, 4], [1, 3]]
Output: 2
2
1
4
```

Rooted at 1, the tree is 1 -> 2 -> 3, and 3 has the two leaves 4 and 5. An apple at 3 or at 1 can fall from 4 or 5 (2 options); an apple at 4 or 5 falls only from itself.
Query (3, 4): 2 * 1 = 2 pairs, (4, 4) and (5, 4).
Query (5, 1): 1 * 2 = 2.
Query (4, 4): 1 * 1 = 1.
Query (1, 3): 2 * 2 = 4.
**Example 2**

```
Input:  n = 3, edges = [[1, 2], [1, 3]], queries = [[1, 1], [2, 3], [3, 1]]
Output: 4
1
2
```

Vertex 1 has the two leaves 2 and 3 below it. Query (1, 1): each apple can fall from 2 or 3, so 2 * 2 = 4 pairs. Query (2, 3): 1 * 1 = 1. Query (3, 1): 1 * 2 = 2.
**Example 3**

```
Input:  n = 2, edges = [[1, 2]], queries = [[1, 2]]
Output: 1
```

Both apples can only end at leaf 2, so there is exactly 1 pair.

## Constraints

- `2 <= n <= 2 * 10^5`
- `1 <= u, v <= n, u != v`
- `The given edges form a tree.`
- `1 <= q <= 2 * 10^5`
- `1 <= x, y <= n`

## Hints

<details><summary>Hint 1</summary>

An apple can reach any leaf within its starting vertex's own subtree, and no leaf outside it.

</details>

<details><summary>Hint 2</summary>

Precompute the leaf count of every vertex's subtree with a single traversal.

</details>

<details><summary>Hint 3</summary>

Each query's answer is the product of the 2 starting vertices' leaf counts.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<vector<int>> adj(n + 1);
    for (int i = 0; i < n - 1; i++) {
        int u, v;
        cin >> u >> v;
        adj[u].push_back(v);
        adj[v].push_back(u);
    }
    int q;
    cin >> q;
    vector<pair<int,int>> queries(q);
    for (auto &[x, y] : queries) cin >> x >> y;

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
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
        for (int i = 0; i < n - 1; i++) {
            int u = sc.nextInt(), v = sc.nextInt();
            adj.get(u).add(v);
            adj.get(v).add(u);
        }
        int q = sc.nextInt();
        int[][] queries = new int[q][2];
        for (int i = 0; i < q; i++) {
            queries[i][0] = sc.nextInt();
            queries[i][1] = sc.nextInt();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    adj = {i: [] for i in range(1, n + 1)}
    for _ in range(n - 1):
        u, v = map(int, input().split())
        adj[u].append(v)
        adj[v].append(u)
    q = int(input())
    queries = [tuple(map(int, input().split())) for _ in range(q)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(lines[idx++]);
const adj = {};
for (let i = 1; i <= n; i++) adj[i] = [];
for (let i = 0; i < n - 1; i++) {
  const [u, v] = lines[idx++].split(' ').map(Number);
  adj[u].push(v);
  adj[v].push(u);
}
const q = parseInt(lines[idx++]);
const queries = [];
for (let i = 0; i < q; i++) queries.push(lines[idx++].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
1 2
3 4
5 3
3 2
4
3 4
5 1
4 4
1 3
```

Expected output:

```
2
2
1
4
```

