# Begginer's Zelda

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: trees, greedy, dfs-recursion · Category: Trees

> Find the minimum number of path-compression operations needed to shrink a tree to 1 vertex, by counting leaves and pairing them up 2 at a time.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1905b-beginners-zelda  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1905b-beginners-zelda

## Problem Statement

Given a tree of n vertices, an operation selects any 2 vertices and compresses every vertex lying on the path between them into a single new vertex, reconnecting every outside neighbor of that path directly to this new vertex. Find the minimum number of such operations needed to shrink the entire tree down to just 1 vertex.

![Each operation compresses an entire path between 2 chosen vertices into a single vertex, and the goal is to shrink the whole tree down to 1 vertex in as few operations as possible.](../images/cf-1905b-beginners-zelda/1786433497385-37484526.png)

*Each operation compresses an entire path between 2 chosen vertices into a single vertex, and the goal is to shrink the whole tree down to 1 vertex in as few operations as possible.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of path-compression operations needed to shrink a tree down to a single vertex. |
| Input | The number of vertices, followed by the tree's edges. |
| Output | The minimum number of operations needed. |
| Constraints | The tree can be large enough that trying every possible sequence of operations directly is far too slow. |
| Requirements | Every operation compresses an entire connected path between 2 chosen vertices into 1 vertex, reconnecting outside neighbors appropriately. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Leaf pairing, recognizing that a single operation can eliminate 2 leaves at once by compressing the path between them, making leaf count the key quantity driving the answer. |
| Difficulty | Beginner |
| Tags | Trees, Greedy, DFS/Recursion |
| Interview Focus | Recognizing that an operation capable of affecting 2 endpoints at once should always be spent pairing up the scarcest, most constrained elements, here the tree's leaves, to minimize total operations. |

---

## Understand the Problem

Since compressing the path between 2 chosen vertices absorbs every vertex along that entire path, choosing 2 leaves as the endpoints lets a single operation sweep up both of those leaves together, along with everything connecting them. This means every operation can be spent eliminating 2 leaves at once, and the total number of operations needed is driven almost entirely by how many leaves the tree starts with.

> **A Simple Way to Picture This**
> 
> Picture the tree's leaves as loose ends needing to be tied off, and each operation as a piece of string that can tie together any 2 loose ends at once, pulling everything between them along with it.

---

## Understand with Examples

### Example: a tree with 3 leaves

Consider a tree where vertex 2 connects to vertices 1, 3, and 5, and vertex 3 also connects onward to vertex 4. The leaves here are vertices 1, 4, and 5, giving 3 leaves in total. Compressing the path from vertex 1 to vertex 4, which passes through vertices 1, 2, 3, and 4, merges all 4 of them into a single new vertex, while vertex 5's edge to vertex 2 now connects directly to this new vertex, leaving just 2 vertices remaining. A second operation then compresses this final remaining path, finishing the process in 2 operations total.

![Pairing up leaves 2 at a time, and compressing the path between each pair, is the most efficient way to spend every operation.](../images/cf-1905b-beginners-zelda/1786433499408-452137457.png)

*Pairing up leaves 2 at a time, and compressing the path between each pair, is the most efficient way to spend every operation.*

### Example: why an odd leaf count needs 1 extra operation

With 3 leaves, only 1 pair of them can be handled together in a single operation, leaving exactly 1 leaf still needing its own separate operation afterward, which is why the final count here works out to 2 operations rather than simply half of 3.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: an operation compressing the path between 2 leaves absorbs both leaves at once, along with everything on the path connecting them.  
>   
> Observation 2: since every operation can eliminate at most 2 leaves at a time, the number of operations needed is closely tied to how many leaves the tree has to begin with.  
>   
> Observation 3: pairing up leaves 2 at a time uses every operation as efficiently as possible.  
>   
> Observation 4: if the leaf count is odd, exactly 1 leaf is always left over after pairing, requiring 1 additional operation to finish absorbing it into the shrinking tree.  
>   
> Observation 5: this means the total number of operations needed is exactly half the leaf count, rounded up to the next whole number.

![Counting the leaves once and pairing them up 2 at a time, with 1 leftover operation if the count is odd, directly gives the minimum number of operations needed.](../images/cf-1905b-beginners-zelda/1786433501770-393566266.png)

*Counting the leaves once and pairing them up 2 at a time, with 1 leftover operation if the count is odd, directly gives the minimum number of operations needed.*

This turns the problem into 1 pass counting leaves, followed by a simple rounding calculation.

---

## Brute Force Solution

A brute force approach might try every possible sequence of compress operations directly, simulating each one's effect on the shrinking tree, and tracking the fewest operations found across every possible choice and ordering.

### Step by step algorithm

- From the current tree, consider every possible pair of vertices as the next operation's endpoints.
- For each choice, simulate compressing the path between them into a single vertex, updating the tree accordingly.
- Recursively continue exploring from this smaller tree, trying every further possible operation.
- Track the fewest total operations found across every possible sequence, once the tree shrinks down to a single vertex.
- Report this smallest count as the final answer.

![Simulating every possible sequence of compress operations repeats work that simply counting leaves once and pairing them would avoid entirely.](../images/cf-1905b-beginners-zelda/1786433503433-955604430.png)

*Simulating every possible sequence of compress operations repeats work that simply counting leaves once and pairing them would avoid entirely.*

**python**

```python
def brute_force(edges, n):
    from itertools import combinations

    def path_between(adj, u, v):
        from collections import deque
        parent = {u: None}
        queue = deque([u])
        while queue:
            cur = queue.popleft()
            if cur == v:
                break
            for nb in adj[cur]:
                if nb not in parent:
                    parent[nb] = cur
                    queue.append(nb)
        path, cur = [], v
        while cur is not None:
            path.append(cur)
            cur = parent[cur]
        return path

    def compress(adj, u, v):
        path = set(path_between(adj, u, v))
        new_node = min(path)
        new_adj = {node: set() for node in adj if node not in path}
        new_adj[new_node] = set()
        for a in adj:
            for b in adj[a]:
                aa = new_node if a in path else a
                bb = new_node if b in path else b
                if aa != bb:
                    new_adj[aa].add(bb)
                    new_adj[bb].add(aa)
        return new_adj

    def search(adj, depth, best):
        if len(adj) == 1:
            return min(best, depth)
        nodes = list(adj.keys())
        for u, v in combinations(nodes, 2):
            best = search(compress(adj, u, v), depth + 1, best)
        return best

    adj = {i: set() for i in range(1, n + 1)}
    for a, b in edges:
        adj[a].add(b)
        adj[b].add(a)
    return search(adj, 0, float('inf'))
```

**java**

```java
static int bruteForce(int[][] edges, int n) {
    // Simulate every possible sequence of compress operations
    // directly, far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<pair<int,int>>& edges, int n) {
    // Simulate every possible sequence of compress operations
    // directly, far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible sequence of operations is explored directly, guaranteeing correctness by exhaustive search.
- Simulating the compression effect on the tree matches the problem's own operation definition exactly.
- This approach works correctly on tiny trees, but the number of possible sequences grows explosively as the tree grows.

---

## Analyze the Brute Force

Exploring every possible sequence of compress operations means the total number of sequences grows explosively with the tree's size, which becomes utterly impractical well before the given limits are reached, especially since the minimum number of operations is already fully determined by a single easily countable quantity, the tree's leaf count.

> **Time and Space Complexity**
> 
> Time: exponential in the number of vertices, from exploring every possible operation sequence.  
> Space: exponential, for tracking candidate sequences.

This motivates counting leaves once and directly computing the answer instead of simulating any operations at all.

---

## Optimize the Solution

Count how many leaves the tree has, then divide this count by 2, rounding up to the next whole number if it happens to be odd, to get the minimum number of operations needed.

![Counting leaves once and dividing by 2, rounding up, replaces simulating any operations on the tree at all.](../images/cf-1905b-beginners-zelda/1786433505011-885987445.png)

*Counting leaves once and dividing by 2, rounding up, replaces simulating any operations on the tree at all.*

- Compute the degree of every vertex in the tree by counting how many edges touch it.
- Count how many vertices have a degree of exactly 1, since these are the tree's leaves.
- Divide this leaf count by 2.
- If the leaf count is odd, round this division up to the next whole number.
- Report this rounded value as the minimum number of operations needed.

---

## Optimized Solution

### Dry run for the earlier 3 leaf tree

Counting degrees shows vertex 1 has degree 1, vertex 4 has degree 1, and vertex 5 has degree 1, giving exactly 3 leaves. Dividing 3 by 2 and rounding up gives 2, matching the earlier walkthrough exactly.

### Why This Works

Since compressing the path between 2 leaves eliminates both of them in a single operation, and no operation can ever eliminate more than 2 leaves at once, pairing up leaves as efficiently as possible is always optimal, and doing so uses exactly half the leaf count in operations, rounded up by 1 whenever the leaf count is odd to account for the single unpaired leaf left over, correctly matching both the best achievable strategy and the true minimum required.

### Code walkthrough

**python**

```python
def solve(edges, n):
    degree = [0] * (n + 1)
    for a, b in edges:
        degree[a] += 1
        degree[b] += 1

    leaves = sum(1 for i in range(1, n + 1) if degree[i] == 1)
    return (leaves + 1) // 2
```

**java**

```java
static int solve(int[][] edges, int n) {
    int[] degree = new int[n + 1];
    for (int[] e : edges) {
        degree[e[0]]++;
        degree[e[1]]++;
    }

    int leaves = 0;
    for (int i = 1; i <= n; i++) if (degree[i] == 1) leaves++;
    return (leaves + 1) / 2;
}
```

**cpp**

```cpp
int solve(vector<pair<int,int>>& edges, int n) {
    vector<int> degree(n + 1, 0);
    for (auto& [a, b] : edges) {
        degree[a]++;
        degree[b]++;
    }

    int leaves = 0;
    for (int i = 1; i <= n; i++) if (degree[i] == 1) leaves++;
    return (leaves + 1) / 2;
}
```

---

## Further Optimization (If Possible)

Since computing every vertex's degree and counting leaves both take time proportional to the number of vertices, this approach already runs in linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every vertex must be examined at least once to determine its degree, so no approach can do better than 1 linear pass over the tree.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every operation sequence) | Exponential in the number of vertices | Exponential, for tracking candidate sequences | Correct only on tiny trees, utterly infeasible otherwise. |
| Leaf counting with pairing | O(number of vertices) | O(number of vertices), for storing degrees | The expected and correct approach, exploiting that each operation can absorb 2 leaves at once. |

---

## Key Takeaways

The core idea is that when a single operation can affect 2 scarce elements at once, here 2 leaves through a path compression, the minimum number of operations needed is driven directly by how many of those scarce elements exist, paired up as efficiently as possible.

### Common Mistakes

- Forgetting to round up when the leaf count is odd, undercounting the operations actually needed.
- Miscounting a vertex's degree, especially forgetting that a leaf always has degree exactly 1.
- Assuming operations must be spent 1 leaf at a time, missing that a single operation can absorb 2 leaves together.
- Trying to simulate the tree's shrinking process directly instead of recognizing the answer only depends on the leaf count.

### Edge Cases

| Case | Detail |
|---|---|
| A tree that is just a single path | Correctly results in 1 operation, since a path always has exactly 2 leaves. |
| A star shaped tree with 1 center and many leaves | Correctly results in half the leaf count, rounded up, since every non-center vertex is a leaf. |
| An odd number of leaves overall | Correctly rounds the operation count up by 1 to account for the single unpaired leaf. |
| The smallest possible tree with just 2 vertices | Correctly results in exactly 1 operation, since both vertices are leaves of a single edge. |

### Interview Tips

This problem rewards recognizing that an operation capable of affecting 2 elements at once should always be spent pairing up the most constrained resource available, here the tree's leaves. Clearly explaining why no operation can ever eliminate more than 2 leaves simultaneously demonstrates a solid grasp of the lower bound argument that makes the leaf counting formula provably optimal.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if an operation could compress more than just a single path at once, think about how the leaf pairing argument would need to be rebuilt around whatever new operation is allowed.  
>   
> If they say what if you also needed to output the actual sequence of operations, think about how pairing up leaves 1 by 1 directly gives a valid sequence to report.  
>   
> If they say can you solve this without explicitly building an adjacency list, think about whether only counting degrees directly from the edge list would suffice.

### Interview Follow up Questions

- How would you also output the actual sequence of vertex pairs used to achieve the minimum number of operations?
- How would this approach change if an operation could compress more than 1 path at a time?
- What would change if some vertices were marked as unable to ever be operation endpoints?
- How would you adapt this approach if the graph were not guaranteed to be a tree, but could contain cycles?

### Pattern Connections

- Leaf counting as the key driver of an answer, a recurring theme whenever tree operations specifically target or absorb leaves.
- Greedy pairing to spend a limited resource efficiently, a widely applicable strategy whenever 1 operation can affect 2 elements at once.
- Degree based leaf identification, a foundational technique across many tree structure problems.

> **Complexity Summary**
> 
> The leaf counting with pairing approach runs in O(number of vertices) time, using O(number of vertices) space for storing degrees.

---

## Final Summary

- Pattern: leaf pairing to spend each path-compression operation as efficiently as possible.
- Core Idea: a single operation can eliminate 2 leaves at once, so the minimum operations needed is half the leaf count, rounded up.
- Time: O(number of vertices), from 1 pass counting degrees.
- Space: O(number of vertices), for storing degrees.
- Most Important Observation: no single operation can ever eliminate more than 2 leaves simultaneously.
- Interview Difficulty: beginner, a clean introduction to greedy pairing arguments on trees.
- One line memory trick: count the leaves, divide by 2, and round up.

---

# Practice in the code editor

## Problem

You are given a tree with n vertices. A tree is a connected undirected graph without cycles.

In one zelda operation you can do the following:
- choose two vertices of the tree u and v;
- compress all the vertices on the path from u to v into one vertex. In other words, all the vertices on the path from u to v are erased from the tree and a new vertex w is created. Then, for every vertex s that had an edge to a vertex on the path from u to v, an edge from s to w is created.

After each operation the graph is still a tree. Determine the minimum number of zelda operations required for the tree to have only one vertex.

Input format: The first line contains an integer t, the number of test cases. Each test case starts with a line containing an integer n, the number of vertices. Each of the next n - 1 lines contains two integers u_i and v_i, an edge of the tree.

Output format: For each test case print one line with a single integer: the minimum number of zelda operations needed to reduce the tree to a single vertex.

## Examples

**Example 1**

```
Input:  n = 5, edges = [[1, 2], [2, 3], [3, 4], [2, 5]]
Output: 2
```

The tree has three leaves: 1, 4 and 5. Compressing the path from 1 to 4 merges vertices 1, 2, 3 and 4 into one vertex w, which is joined to vertex 5. Compressing the path from w to 5 leaves a single vertex. One operation is not enough because a single path can contain at most two of the three leaves, so the answer is 2.
**Example 2**

```
Input:  n = 2, edges = [[1, 2]]
Output: 1
```

Compressing the path from 1 to 2 turns the whole tree into one vertex, so 1 operation is enough.
**Example 3**

```
Input:  n = 4, edges = [[1, 2], [1, 3], [1, 4]]
Output: 2
```

The star has three leaves. The first operation can compress at most the path between two leaves, for example 2 - 1 - 3, leaving the new vertex connected to 4. A second operation finishes the job, so the answer is 2.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 10^5`
- `1 <= u_i, v_i <= n, u_i != v_i`
- `The given edges form a tree.`
- `The sum of n over all test cases does not exceed 10^5.`

## Hints

<details><summary>Hint 1</summary>

A single operation can compress the path between 2 leaves, eliminating both at once.

</details>

<details><summary>Hint 2</summary>

No operation can ever eliminate more than 2 leaves simultaneously.

</details>

<details><summary>Hint 3</summary>

Count the leaves, then the answer is that count divided by 2, rounded up.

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
1
5
1 2
2 3
3 4
2 5
```

Expected output:

```
2
```

