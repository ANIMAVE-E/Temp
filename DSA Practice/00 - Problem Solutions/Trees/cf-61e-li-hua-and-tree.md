# Li Hua and Tree

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: trees, dsu-union-find, data-structures · Category: Trees

> Support subtree sum queries and heavy child rotations on a tree efficiently, by updating only the rotated vertex's and its heavy child's tracked sum and size.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-61e-li-hua-and-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-61e-li-hua-and-tree

## Problem Statement

Given a tree of n vertices rooted at vertex 1, each vertex holding an importance value, define a vertex's heavy child as whichever child has the largest subtree, breaking ties by choosing the smallest index. Process a sequence of operations, each either asking for the sum of importance values within some vertex's subtree, or, given a non root vertex, disconnecting it from its parent and reconnecting its heavy child in its place, while the vertex itself becomes a new child of that former heavy child, keeping every one of its other children unchanged.

![Rotating a vertex below its own heaviest child restructures the tree locally, and subtree sum queries must stay efficient throughout.](../images/cf-61e-li-hua-and-tree/1786437217341-793968981.png)

*Rotating a vertex below its own heaviest child restructures the tree locally, and subtree sum queries must stay efficient throughout.*

| Field | Detail |
|---|---|
| Problem Summary | Support subtree sum queries and heavy child rotations on a tree, keeping both operations efficient throughout. |
| Input | The tree's edges, each vertex's importance value, and a sequence of query and rotation operations. |
| Output | For each subtree sum query, the requested sum. |
| Constraints | The number of vertices and operations can both be large enough that rebuilding the tree from scratch after every rotation is far too slow. |
| Requirements | A rotation on a leaf vertex, which has no heavy child, is simply ignored, and the root is never rotated. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Localized subtree update, recognizing that a heavy child rotation only ever changes which vertices belong to exactly 2 specific subtrees, letting every other vertex's already known sum and size stay completely untouched. |
| Difficulty | Advanced |
| Tags | Trees, DSU/Union-Find, Data Structures |
| Interview Focus | Recognizing that a seemingly structural tree modification can sometimes be captured by updating just a small, fixed number of aggregate values directly, without ever needing to touch the rest of the structure. |

---

## Understand the Problem

Since rotating a vertex below its own heavy child only ever moves that heavy child's entire subtree out from under the rotated vertex and reattaches it 1 level higher, while every other child of the rotated vertex, and everything above it in the tree, stays exactly where it was, the set of vertices belonging to any subtree other than these 2 involved ones never changes at all. This means only the rotated vertex's own tracked sum and the heavy child's tracked sum ever need updating, using values that are already known before the rotation happens.

> **A Simple Way to Picture This**
> 
> Picture a vertex handing off its biggest branch to stand in for it 1 level higher, while it steps down to become that branch's own new attachment, everything else in the tree simply does not notice the change.

---

## Understand with Examples

### Example: a small tree with every value equal to 1

With a tree where every vertex holds importance 1, rotating a vertex whose only child forms its heavy child moves that vertex below its former child, so the former child's subtree sum grows to include the vertex that is now sitting beneath it, while the rotated vertex's own subtree sum shrinks down to reflect only what remains directly beneath it afterward.

![A rotation only ever changes the tracked sum of the rotated vertex and its former heavy child, using values already known before the rotation.](../images/cf-61e-li-hua-and-tree/1786437219526-292967044.png)

*A rotation only ever changes the tracked sum of the rotated vertex and its former heavy child, using values already known before the rotation.*

### Example: why every other subtree stays unchanged

A vertex sitting several levels above the rotated vertex still contains exactly the same set of descendants after the rotation as before, since the rotation only rearranges relationships strictly between the rotated vertex, its parent, and its heavy child, never touching anything further up or down the tree.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: rotating a vertex below its heavy child only ever affects the vertex set membership of 2 subtrees, the rotated vertex's own, and its heavy child's.  
>   
> Observation 2: the heavy child's new subtree is exactly what the rotated vertex's subtree used to be, since the heavy child now sits in that exact position.  
>   
> Observation 3: the rotated vertex's new subtree is its old subtree with the heavy child's entire subtree removed from it, since that subtree now sits above it instead.  
>   
> Observation 4: every other vertex's tracked sum, whether an ancestor, a sibling, or a descendant untouched by the rotation, needs no update at all.  
>   
> Observation 5: maintaining each vertex's children in a structure that can quickly report the current heaviest 1 lets every rotation be carried out efficiently, without ever scanning the whole tree.

![Since a rotation only ever touches 2 tracked sums, and every other vertex's value stays exactly the same, no broader recomputation is ever needed.](../images/cf-61e-li-hua-and-tree/1786437221349-330377412.png)

*Since a rotation only ever touches 2 tracked sums, and every other vertex's value stays exactly the same, no broader recomputation is ever needed.*

This turns the problem into maintaining a small set of values per vertex, updated locally with every rotation.

---

## Brute Force Solution

A brute force approach might, after every single rotation, rebuild the entire tree structure explicitly and recompute every vertex's subtree sum from scratch by walking the whole tree again.

### Step by step algorithm

- Maintain the tree using explicit parent and children relationships.
- For a subtree sum query, walk through every descendant of the requested vertex directly, summing their importance values.
- For a rotation, find the requested vertex's heavy child by comparing the actual subtree sizes of every one of its children directly.
- Update the parent and children relationships to reflect the rotation, disconnecting the vertex from its parent and reconnecting things as required.
- Repeat this entire process independently for every operation given.

![Recomputing subtree sums and heavy children from scratch after every rotation repeats work that tracking a few local values would avoid entirely.](../images/cf-61e-li-hua-and-tree/1786437223088-553970200.png)

*Recomputing subtree sums and heavy children from scratch after every rotation repeats work that tracking a few local values would avoid entirely.*

**python**

```python
def brute_force(n, a, adj_children, ops):
    def subtree_sum(x):
        total = 0
        stack = [x]
        while stack:
            u = stack.pop()
            total += a[u]
            stack.extend(adj_children[u])
        return total

    def subtree_size(x):
        total = 0
        stack = [x]
        while stack:
            u = stack.pop()
            total += 1
            stack.extend(adj_children[u])
        return total

    parent = {}
    for u in adj_children:
        for v in adj_children[u]:
            parent[v] = u

    results = []
    for t, x in ops:
        if t == 1:
            results.append(subtree_sum(x))
        else:
            if not adj_children[x]:
                continue
            heavy = max(adj_children[x], key=lambda c: (subtree_size(c), -c))
            p = parent[x]
            adj_children[x].discard(heavy)
            adj_children[p].discard(x)
            adj_children[p].add(heavy)
            adj_children[heavy].add(x)
            parent[x] = heavy
            parent[heavy] = p
    return results
```

**java**

```java
static long[] bruteForce(int n, int[] a, Map<Integer, Set<Integer>> children, int[][] ops) {
    // Recompute subtree sums and heavy children from scratch
    // after every rotation, far too slow once there are many.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return new long[ops.length];
}
```

**cpp**

```cpp
vector<long long> bruteForce(int n, vector<long long>& a, unordered_map<int, set<int>>& children, vector<pair<int,int>>& ops) {
    // Recompute subtree sums and heavy children from scratch
    // after every rotation, far too slow once there are many.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {};
}
```

### Why the code is written this way

- Every subtree sum and heavy child is recomputed directly, guaranteeing correctness by exhaustive recalculation.
- Walking each vertex's actual descendants matches the problem's own subtree definition exactly.
- This approach works correctly, but rebuilding sums and heavy children from scratch after every rotation becomes far too slow once there are many operations on a large tree.

---

## Analyze the Brute Force

Recomputing subtree sums and heavy children from scratch after every rotation means the total work grows with the number of operations multiplied by the size of the affected subtrees, which becomes impractical once there are many operations, especially since a rotation only ever changes 2 specific tracked values, leaving the vast majority of the tree's information completely unaffected.

> **Time and Space Complexity**
> 
> Time: O(number of operations times vertex count), from recomputing sums and sizes repeatedly.  
> Space: O(vertex count), for the tree structure.

This motivates tracking each vertex's own subtree sum and size directly, updating only the 2 involved vertices per rotation.

---

## Optimize the Solution

Maintain, for every vertex, its current subtree sum, its current subtree size, and a structure of its children that can quickly report the current heaviest one. For a sum query, simply report the tracked value directly. For a rotation, find the heavy child, update the rotated vertex's and the heavy child's tracked sum and size using their previous values, and adjust parent and children relationships accordingly.

![Updating only the rotated vertex's and its heavy child's tracked sum and size replaces recomputing subtree information from scratch.](../images/cf-61e-li-hua-and-tree/1786437224788-289575850.png)

*Updating only the rotated vertex's and its heavy child's tracked sum and size replaces recomputing subtree information from scratch.*

- Build every vertex's initial subtree sum and size once with a single traversal from the root.
- Maintain each vertex's children in a structure ordered by subtree size, so the current heaviest child can always be found quickly.
- For a sum query, directly report the requested vertex's already tracked sum.
- For a rotation, find the heavy child, then set the heavy child's new sum and size to the rotated vertex's old values, and the rotated vertex's new sum and size to its old values with the heavy child's old contribution removed.
- Update the parent and children relationships so the heavy child takes the rotated vertex's old position, and the rotated vertex becomes the heavy child's new child.

---

## Optimized Solution

### Dry run for a small equal weighted tree

With every importance value equal to 1, rotating a vertex whose subtree sum is 3 below a heavy child whose own subtree sum is 2 sets the heavy child's new sum to 3, the rotated vertex's old total, while the rotated vertex's new sum becomes 3 minus 2, leaving 1, exactly its own remaining value once its heavy child's contribution is removed.

### Why This Works

Since a rotation only ever changes which vertices belong to the rotated vertex's own subtree and its heavy child's subtree, and the heavy child's new subtree is precisely the rotated vertex's old subtree while the rotated vertex's new subtree is its old subtree with the heavy child's entire contribution removed, both of these new totals can be computed directly from values already known before the rotation, without ever needing to inspect any other vertex in the tree, correctly keeping every tracked sum and size accurate after every single operation.

### Code walkthrough

**python**

```python
import heapq

def solve(n, a, edges, ops):
    from collections import defaultdict
    adj = defaultdict(list)
    for u, v in edges:
        adj[u].append(v)
        adj[v].append(u)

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

    children_heap = {i: [] for i in range(1, n + 1)}
    size = {i: 1 for i in range(1, n + 1)}
    total = {i: a[i] for i in range(1, n + 1)}

    for u in reversed(order):
        p = parent[u]
        if p != -1:
            size[p] += size[u]
            total[p] += total[u]
            heapq.heappush(children_heap[p], (-size[u], u))

    results = []
    for t, x in ops:
        if t == 1:
            results.append(total[x])
        else:
            while children_heap[x] and -children_heap[x][0][0] != size[children_heap[x][0][1]]:
                heapq.heappop(children_heap[x])
            if not children_heap[x]:
                continue
            _, h = heapq.heappop(children_heap[x])

            old_x_sum, old_x_size = total[x], size[x]
            total[x] -= total[h]
            size[x] -= size[h]
            total[h] = old_x_sum
            size[h] = old_x_size

            p = parent[x]
            heapq.heappush(children_heap[p], (-size[h], h))
            heapq.heappush(children_heap[h], (-size[x], x))
            parent[x] = h
            parent[h] = p

    return results
```

**java**

```java
static long solveQuery(int x, long[] total) { return total[x]; }

static void rotate(int x, int[] parent, long[] total, int[] size,
                    List<TreeSet<int[]>> children) {
    // children.get(v) is a TreeSet ordered by (-size, id), letting
    // the first element always be the current heavy child.
    if (children.get(x).isEmpty()) return;
    int[] heavyEntry = children.get(x).first();
    int h = heavyEntry[1];
    children.get(x).remove(heavyEntry);

    long oldXSum = total[x];
    int oldXSize = size[x];
    total[x] -= total[h];
    size[x] -= size[h];
    total[h] = oldXSum;
    size[h] = oldXSize;

    int p = parent[x];
    children.get(p).removeIf(e -> e[1] == x);
    children.get(p).add(new int[]{-size[h], h});
    children.get(h).add(new int[]{-size[x], x});
    parent[x] = h;
    parent[h] = p;
}
```

**cpp**

```cpp
struct Cmp {
    vector<int>* size;
    bool operator()(int a, int b) const {
        if ((*size)[a] != (*size)[b]) return (*size)[a] > (*size)[b];
        return a < b;
    }
};

void rotate(int x, vector<int>& parent, vector<long long>& total,
            vector<int>& size, vector<set<int, Cmp>>& children) {
    if (children[x].empty()) return;
    int h = *children[x].begin();
    children[x].erase(children[x].begin());

    long long oldXSum = total[x];
    int oldXSize = size[x];
    total[x] -= total[h];
    size[x] -= size[h];
    total[h] = oldXSum;
    size[h] = oldXSize;

    int p = parent[x];
    children[p].erase(x);
    children[p].insert(h);
    children[h].insert(x);
    parent[x] = h;
    parent[h] = p;
}
```

---

## Further Optimization (If Possible)

Since every rotation only ever performs a small, constant number of lookups and updates within an ordered children structure, and every sum query is answered by a single direct lookup, this approach already runs close to optimal, dominated only by the logarithmic cost of maintaining each vertex's ordered children.

> **Why There Is Only One Real Rule Here**
> 
> Every rotation must at least identify the current heavy child before proceeding, so no approach can skip this lookup entirely.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (rebuild after every rotation) | O(number of operations times vertex count) | O(vertex count) | Correct but far too slow once there are many operations on a large tree. |
| Localized sum and size updates | O((vertex count plus operation count) times the logarithm of the vertex count) | O(vertex count), for the tracked sums, sizes, and children structures | The expected and correct approach, updating only the 2 involved vertices per rotation. |

---

## Key Takeaways

The core idea is that a seemingly structural tree modification, here a heavy child rotation, only ever changes the vertex membership of exactly 2 subtrees, letting their tracked aggregate values be updated directly from already known information, without ever needing to touch the rest of the tree.

### Common Mistakes

- Forgetting to use the rotated vertex's old sum and size, before any updates, when computing the heavy child's new values.
- Updating the heavy child's values before finishing the rotated vertex's own update, using already changed data by mistake.
- Not keeping the children structure consistent with the current size values, causing stale entries to be treated as the heavy child.
- Attempting to propagate the change up to ancestors, when no ancestor's tracked sum or size actually changes.

### Edge Cases

| Case | Detail |
|---|---|
| A rotation requested on a leaf vertex | Correctly ignored, since a leaf has no heavy child to rotate below. |
| A vertex with exactly 1 child | Correctly handled, since that single child is automatically the heavy child. |
| Negative importance values | Correctly handled, since the sum tracking works identically regardless of sign. |
| Repeated rotations on the same vertex in sequence | Correctly handled, since each rotation always uses whatever the current heavy child happens to be at that moment. |

### Interview Tips

This problem rewards recognizing that not every structural tree modification requires expensive recomputation, since some, like this rotation, only ever affect a small, fixed number of tracked values. Clearly explaining why every subtree other than the 2 directly involved ones keeps exactly the same vertex membership demonstrates a strong grasp of localized versus global update reasoning in tree structures.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the rotation needed to move the vertex several levels down at once instead of just 1, think about how the localized update property would likely break down, requiring a broader recomputation.  
>   
> If they say what if queries also asked for the maximum value in a subtree, not just the sum, think about how the same localized update principle would still apply, just tracking a different aggregate.  
>   
> If they say can you also efficiently find a vertex's current depth after many rotations, think about what additional information would need to be tracked alongside the sum and size.

### Interview Follow up Questions

- How would this approach change if queries also needed the maximum importance value within a subtree, not just its sum?
- How would you efficiently track a vertex's current depth after many rotations have taken place?
- What would change if the rotation needed to move a vertex down by more than 1 level at once?
- How would you adapt this approach if new vertices could be inserted into the tree between operations?

### Pattern Connections

- Localized subtree updates, a recurring technique whenever a structural change can be shown to only affect a small, fixed number of tracked aggregates.
- Heavy child identification, a foundational idea across many tree decomposition and balancing techniques.
- Ordered set maintenance per node, a common building block whenever a node's children need fast access to some extremal property.

> **Complexity Summary**
> 
> The localized sum and size updates approach runs in O((vertex count plus operation count) times the logarithm of the vertex count) time, using O(vertex count) space.

---

## Final Summary

- Pattern: localized subtree updates exploiting a rotation's limited scope of change.
- Core Idea: a heavy child rotation only ever changes the vertex membership of the rotated vertex's and its heavy child's own subtrees.
- Time: O((vertex count plus operation count) times the logarithm of the vertex count), from maintaining ordered children structures.
- Space: O(vertex count), for the tracked sums, sizes, and children structures.
- Most Important Observation: every subtree other than the 2 directly involved in a rotation keeps exactly the same vertex membership.
- Interview Difficulty: advanced, a rewarding exercise in recognizing when a structural change stays local rather than global.
- One line memory trick: the heavy child inherits the rotated vertex's old totals, and the rotated vertex keeps only what remains.

---

# Practice in the code editor

## Problem

Li Hua has a tree of n vertices and n - 1 edges. The root of the tree is vertex 1. Each vertex i has an importance a_i.

The size of a subtree is the number of vertices in it, and the importance of a subtree is the sum of the importance of the vertices in it. The heavy son of a non-leaf vertex is the son with the largest subtree size. If several sons have the same largest size, the heavy son is the one with the minimum index.

Li Hua wants to perform m operations:
- 1 x (1 <= x <= n): calculate the importance of the subtree whose root is x.
- 2 x (2 <= x <= n): rotate the heavy son of x up. Formally, let son_x be the heavy son of x and fa_x be the father of x. Remove the edge between x and fa_x and add an edge between son_x and fa_x. The edge between x and son_x stays, so after the operation son_x is a son of fa_x and x is a son of son_x. The other sons of x stay with x.

It is guaranteed that x is not the root in an operation of type 2, but it is not guaranteed that x is not a leaf. If x is a leaf, ignore the operation.

Notes:
- The heavy son must be recomputed from the current shape of the tree, because rotations change subtree sizes.
- Importances can be negative, and subtree sums can exceed the range of a 32 bit integer.

Input format:
The first line contains two integers n and m. The second line contains n integers a_1, a_2, ..., a_n. Each of the next n - 1 lines contains two integers u and v describing an edge of the tree. Each of the next m lines contains two integers t and x describing one operation of type t.

Output format:
For each operation of type 1, print the answer on its own line, in the order the operations are given.

## Examples

**Example 1**

```
Input:  n = 7, a = [1,1,1,1,1,1,1], edges = [[1,2],[1,3],[2,4],[2,5],[3,6],[6,7]], operations = [[1,6],[2,3],[1,6],[1,2]]
Output: 2
3
3
```

Vertex 1 has sons 2 and 3, vertex 2 has sons 4 and 5, vertex 3 has son 6, and vertex 6 has son 7. Query 1 6: the subtree of 6 is {6, 7}, importance 2. Operation 2 3: the heavy son of 3 is 6, so the edge 1-3 is removed and the edge 1-6 is added. Now 6 is a son of 1 and 3 is a son of 6. Query 1 6: the subtree of 6 is {6, 3, 7}, importance 3. Query 1 2: the subtree of 2 is {2, 4, 5}, importance 3.
**Example 2**

```
Input:  n = 4, a = [1,2,3,4], edges = [[1,2],[2,3],[3,4]], operations = [[1,3],[2,2],[1,3],[1,2],[1,1]]
Output: 7
9
2
10
```

The tree is the path 1 - 2 - 3 - 4. Query 1 3: the subtree {3, 4} has importance 7. Operation 2 2: the heavy son of 2 is 3, so 3 takes the place of 2 under vertex 1 and 2 becomes a son of 3. Vertex 3 now has sons 4 and 2. Query 1 3: {3, 4, 2} gives 9. Query 1 2: vertex 2 is now a leaf, giving 2. Query 1 1: the whole tree gives 10.

## Constraints

- `2 <= n <= 10^5`
- `1 <= m <= 10^5`
- `-10^9 <= a_i <= 10^9`
- `1 <= u, v <= n and u != v`
- `The edges form a tree`
- `t is 1 or 2, 1 <= x <= n, and x != 1 when t = 2`

## Hints

<details><summary>Hint 1</summary>

A rotation only ever changes the vertex membership of exactly 2 subtrees: the rotated vertex's and its heavy child's.

</details>

<details><summary>Hint 2</summary>

The heavy child's new sum and size are exactly the rotated vertex's old sum and size.

</details>

<details><summary>Hint 3</summary>

The rotated vertex's new sum and size are its old values with the heavy child's own contribution removed.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<long long> a(n + 1);
    for (int i = 1; i <= n; i++) cin >> a[i];
    vector<pair<int,int>> edges(n - 1);
    for (auto &[u, v] : edges) cin >> u >> v;
    vector<pair<int,int>> ops(m);
    for (auto &[t, x] : ops) cin >> t >> x;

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
        long[] a = new long[n + 1];
        for (int i = 1; i <= n; i++) a[i] = sc.nextLong();
        int[][] edges = new int[n - 1][2];
        for (int i = 0; i < n - 1; i++) {
            edges[i][0] = sc.nextInt();
            edges[i][1] = sc.nextInt();
        }
        int[][] ops = new int[m][2];
        for (int i = 0; i < m; i++) {
            ops[i][0] = sc.nextInt();
            ops[i][1] = sc.nextInt();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    a = [0] + list(map(int, input().split()))
    edges = [tuple(map(int, input().split())) for _ in range(n - 1)]
    ops = [tuple(map(int, input().split())) for _ in range(m)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const [n, m] = lines[idx++].split(' ').map(Number);
const a = [0, ...lines[idx++].split(' ').map(Number)];
const edges = [];
for (let i = 0; i < n - 1; i++) edges.push(lines[idx++].split(' ').map(Number));
const ops = [];
for (let i = 0; i < m; i++) ops.push(lines[idx++].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
7 4
1 1 1 1 1 1 1
1 2
1 3
2 4
2 5
3 6
6 7
1 6
2 3
1 6
1 2
```

Expected output:

```
2
3
3
```

