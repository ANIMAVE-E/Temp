# Mahmoud and Ehab and the bipartiteness

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: trees, bfs-dfs, combinatorics · Category: Trees

> Count the missing edges that could be added to a tree without creating an odd length cycle, using a single 2 coloring pass and direct counting.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-862b-mahmoud-and-ehab-and-the-bipartiteness  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-862b-mahmoud-and-ehab-and-the-bipartiteness

## Problem Statement

Given a tree of n vertices, count how many new edges, not already present in the tree, could be added between 2 distinct vertices such that the resulting graph never contains a cycle of odd length.

![Adding a new edge to a tree should never create an odd length cycle, and the goal is to count how many such safe new edges exist.](../images/cf-862b-mahmoud-and-ehab-and-the-bipartiteness/1786434390145-332304393.png)

*Adding a new edge to a tree should never create an odd length cycle, and the goal is to count how many such safe new edges exist.*

| Field | Detail |
|---|---|
| Problem Summary | Count the missing edges that could be added to a tree without ever creating an odd length cycle. |
| Input | The number of vertices, followed by the tree's edges. |
| Output | The count of safe new edges that could be added. |
| Constraints | The tree can be large enough that testing every possible new edge directly is far too slow. |
| Requirements | An added edge must connect 2 distinct vertices that are not already directly connected. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | 2 coloring combined with counting, recognizing that every tree is naturally bipartite, and that adding an edge stays free of odd length cycles exactly when it connects 2 differently colored vertices. |
| Difficulty | Intermediate |
| Tags | Trees, BFS/DFS, Combinatorics |
| Interview Focus | Recognizing that a structural property, here bipartiteness, is automatically guaranteed for trees, and using a simple 2 coloring to reduce a graph question to straightforward counting. |

---

## Understand the Problem

Since a tree contains no cycles at all, it can always be split into exactly 2 groups by alternating colors along every edge, starting from any chosen vertex, and no edge of the tree ever connects 2 vertices sharing the same color. Adding a new edge to this structure creates an odd length cycle exactly when that edge connects 2 vertices sharing the same color, since the existing path between them, combined with the new edge, would then have an odd total length, while connecting 2 differently colored vertices always keeps every resulting cycle even in length instead.

> **A Simple Way to Picture This**
> 
> Picture coloring every vertex of the tree alternately black and white as you walk outward from any starting point, connecting 2 vertices of the same color always closes an odd loop, while connecting 2 differently colored vertices never does.

---

## Understand with Examples

### Example: a path of 5 vertices

Coloring a straight path of 5 vertices alternately gives 3 vertices of 1 color and 2 vertices of the other. Multiplying these 2 counts together gives 6 total pairs of differently colored vertices, and since the tree itself already uses 4 of these pairs as its own existing edges, exactly 2 new safe edges remain that could still be added without ever creating an odd length cycle.

![Multiplying the sizes of the 2 color groups gives every pair of differently colored vertices, and subtracting the tree's own existing edges leaves only the new safe edges.](../images/cf-862b-mahmoud-and-ehab-and-the-bipartiteness/1786434392305-560076979.png)

*Multiplying the sizes of the 2 color groups gives every pair of differently colored vertices, and subtracting the tree's own existing edges leaves only the new safe edges.*

### Example: why same colored pairs are always excluded

Connecting the first and third vertices of that same path, both sharing the same color, would create a cycle covering 3 edges in total, an odd number, confirming that same colored pairs must always be excluded from the count of safe new edges.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since a tree has no cycles, it can always be split into exactly 2 groups by alternating colors along every edge, and every existing tree edge always connects 2 differently colored vertices.  
>   
> Observation 2: adding a new edge between 2 vertices of the same color always creates an odd length cycle, since the existing path between them, combined with the new edge, has an odd total length.  
>   
> Observation 3: adding a new edge between 2 differently colored vertices always keeps every resulting cycle even in length instead.  
>   
> Observation 4: multiplying the sizes of the 2 color groups together counts every possible pair of differently colored vertices, including the tree's own existing edges among them.  
>   
> Observation 5: subtracting the tree's own existing edge count from this product leaves exactly the count of new, currently missing, safe edges that could still be added.

![2 coloring the tree once and multiplying the 2 group sizes together, then subtracting the existing edges, directly gives the count of safe new edges.](../images/cf-862b-mahmoud-and-ehab-and-the-bipartiteness/1786434394025-685727815.png)

*2 coloring the tree once and multiplying the 2 group sizes together, then subtracting the existing edges, directly gives the count of safe new edges.*

This turns the problem into 1 pass 2 coloring the tree, followed by a simple multiplication and subtraction.

---

## Brute Force Solution

A brute force approach might test every possible pair of vertices not already connected directly, add that edge to the tree, and check the resulting graph for any odd length cycle.

### Step by step algorithm

- Consider every possible pair of vertices that are not already directly connected by an edge.
- For each such pair, temporarily add an edge between them.
- Check whether the resulting graph still contains no odd length cycle, using a fresh 2 coloring attempt.
- Count this pair as safe if the 2 coloring attempt succeeds without any conflict.
- Report the total count of safe pairs found across every possible choice.

![Testing every possible new edge and rechecking the whole graph each time repeats work that a single 2 coloring pass would avoid entirely.](../images/cf-862b-mahmoud-and-ehab-and-the-bipartiteness/1786434395601-688804691.png)

*Testing every possible new edge and rechecking the whole graph each time repeats work that a single 2 coloring pass would avoid entirely.*

**python**

```python
def brute_force(n, edges):
    from itertools import combinations
    from collections import defaultdict, deque

    existing = set()
    for a, b in edges:
        existing.add((min(a, b), max(a, b)))

    def stays_bipartite(extra):
        adj = defaultdict(list)
        for a, b in edges + [extra]:
            adj[a].append(b)
            adj[b].append(a)
        color = {}
        for start in range(1, n + 1):
            if start in color:
                continue
            color[start] = 0
            queue = deque([start])
            while queue:
                u = queue.popleft()
                for v in adj[u]:
                    if v not in color:
                        color[v] = 1 - color[u]
                        queue.append(v)
                    elif color[v] == color[u]:
                        return False
        return True

    count = 0
    for u, v in combinations(range(1, n + 1), 2):
        if (u, v) in existing:
            continue
        if stays_bipartite((u, v)):
            count += 1
    return count
```

**java**

```java
static long bruteForce(int n, int[][] edges) {
    // Test every possible new edge and recheck bipartiteness
    // directly, far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0L;
}
```

**cpp**

```cpp
long long bruteForce(int n, vector<pair<int,int>>& edges) {
    // Test every possible new edge and recheck bipartiteness
    // directly, far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every possible new edge is tested directly, guaranteeing correctness by exhaustive verification.
- Rechecking bipartiteness from scratch for each candidate matches the problem's own requirement exactly.
- This approach works correctly on tiny trees, but rechecking the entire graph for every possible pair becomes far too slow once the tree grows large.

---

## Analyze the Brute Force

Testing every possible new edge and rechecking bipartiteness each time means the total work grows with the square of the vertex count, multiplied further by the cost of each individual check, which becomes impractical once the tree grows large, especially since a single 2 coloring pass already determines every possible new edge's safety at once.

> **Time and Space Complexity**
> 
> Time: O(vertex count squared, times the cost of 1 bipartiteness check), from testing every pair.  
> Space: O(number of vertices), for the coloring.

This motivates 2 coloring the tree once and directly computing the answer through counting instead.

---

## Optimize the Solution

2 color the tree once using a single traversal from any starting vertex, alternating colors along every edge. Count how many vertices fall into each of the 2 colors, multiply these 2 counts together, and subtract the number of existing tree edges to get the final answer.

![A single 2 coloring pass, followed by multiplying the 2 group sizes and subtracting existing edges, replaces testing every possible new edge directly.](../images/cf-862b-mahmoud-and-ehab-and-the-bipartiteness/1786434397211-355724316.png)

*A single 2 coloring pass, followed by multiplying the 2 group sizes and subtracting existing edges, replaces testing every possible new edge directly.*

- Starting from any vertex, assign it 1 of 2 colors.
- Traverse the tree, assigning every neighbor the opposite color of the vertex currently being visited.
- Count how many vertices ended up with each of the 2 colors.
- Multiply these 2 counts together to get every possible pair of differently colored vertices.
- Subtract the number of existing tree edges from this product, since they are already included among these pairs, and report the result.

---

## Optimized Solution

### Dry run for the earlier 5 vertex path

2 coloring the path alternately gives 3 vertices of 1 color and 2 vertices of the other. Multiplying 3 by 2 gives 6 total differently colored pairs, and subtracting the 4 existing tree edges leaves 2, matching the earlier walkthrough exactly.

### Why This Works

Since a tree's natural 2 coloring guarantees every edge connects 2 differently colored vertices, and adding a new edge between 2 differently colored vertices can never create an odd length cycle while adding one between 2 same colored vertices always does, every safe new edge is exactly a pair of differently colored vertices that is not already an existing tree edge, so multiplying the 2 color group sizes together and subtracting the existing edge count correctly and completely counts every safe new edge without ever needing to test any of them individually.

### Code walkthrough

**python**

```python
from collections import defaultdict, deque

def solve(n, edges):
    adj = defaultdict(list)
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)

    color = {1: 0}
    queue = deque([1])
    while queue:
        u = queue.popleft()
        for v in adj[u]:
            if v not in color:
                color[v] = 1 - color[u]
                queue.append(v)

    count_a = sum(1 for c in color.values() if c == 0)
    count_b = n - count_a
    return count_a * count_b - (n - 1)
```

**java**

```java
static long solve(int n, int[][] edges) {
    List<List<Integer>> adj = new ArrayList<>();
    for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
    for (int[] e : edges) {
        adj.get(e[0]).add(e[1]);
        adj.get(e[1]).add(e[0]);
    }

    int[] color = new int[n + 1];
    Arrays.fill(color, -1);
    color[1] = 0;
    Deque<Integer> queue = new ArrayDeque<>();
    queue.add(1);
    while (!queue.isEmpty()) {
        int u = queue.poll();
        for (int v : adj.get(u)) {
            if (color[v] == -1) {
                color[v] = 1 - color[u];
                queue.add(v);
            }
        }
    }

    long countA = 0;
    for (int i = 1; i <= n; i++) if (color[i] == 0) countA++;
    long countB = n - countA;
    return countA * countB - (n - 1);
}
```

**cpp**

```cpp
long long solve(int n, vector<pair<int,int>>& edges) {
    vector<vector<int>> adj(n + 1);
    for (auto& [a, b] : edges) {
        adj[a].push_back(b);
        adj[b].push_back(a);
    }

    vector<int> color(n + 1, -1);
    color[1] = 0;
    queue<int> q;
    q.push(1);
    while (!q.empty()) {
        int u = q.front(); q.pop();
        for (int v : adj[u]) {
            if (color[v] == -1) {
                color[v] = 1 - color[u];
                q.push(v);
            }
        }
    }

    long long countA = 0;
    for (int i = 1; i <= n; i++) if (color[i] == 0) countA++;
    long long countB = n - countA;
    return countA * countB - (n - 1);
}
```

---

## Further Optimization (If Possible)

Since the 2 coloring traversal already visits every vertex exactly once, and the final counting step only involves a single multiplication and subtraction, this approach already runs in linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every vertex must be visited at least once to determine its color, so no approach can do better than 1 full pass over the tree.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every candidate edge) | O(vertex count squared, times a bipartiteness check) | O(number of vertices) | Correct but far too slow once the tree grows large. |
| 2 coloring with direct counting | O(number of vertices) | O(number of vertices), for the coloring | The expected and correct approach, exploiting the tree's guaranteed bipartiteness. |

---

## Key Takeaways

The core idea is that a tree is always automatically bipartite through a simple 2 coloring, and this coloring alone determines exactly which new edges could ever be added without creating an odd length cycle, reducing a graph question to a straightforward counting formula.

### Common Mistakes

- Forgetting to subtract the existing tree edges, overcounting the safe new edges by including edges the tree already has.
- Mixing up which color group corresponds to which count, though the final multiplication is unaffected either way.
- Attempting to test individual candidate edges instead of recognizing the direct counting formula.
- Using signed integer arithmetic that overflows when multiplying the 2 color group sizes on a large tree.

### Edge Cases

| Case | Detail |
|---|---|
| A tree that is just a single path | Correctly handled, since the 2 coloring alternates cleanly along the entire path. |
| A star shaped tree with 1 center and many leaves | Correctly results in a large safe edge count, since every leaf shares the same color and the center is the only vertex of the other. |
| A tree with only 2 vertices | Correctly results in an answer of 0, since the only possible pair is already the tree's own single edge. |
| A perfectly balanced tree | Correctly handled, since the 2 coloring formula applies uniformly regardless of the tree's shape. |

### Interview Tips

This problem rewards recognizing that trees are automatically bipartite, and that this guaranteed structural property can be exploited directly through a simple 2 coloring rather than testing edges individually. Clearly explaining why same colored pairs always create odd cycles while differently colored pairs never do demonstrates a solid grasp of bipartite graph theory.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the input graph were not guaranteed to be a tree, think about how you would first need to check bipartiteness itself before this counting formula could even apply.  
>   
> If they say what if you needed to also list the actual safe new edges, not just count them, think about how pairing up vertices from the 2 known color groups directly generates them.  
>   
> If they say can you answer this efficiently after the tree itself changes, think about how the color groups themselves would need to be updated incrementally.

### Interview Follow up Questions

- How would this approach change if the input graph were not guaranteed to already be a tree?
- How would you list out the actual safe new edges, not just count how many exist?
- What would change if you needed edges that keep the graph bipartite but also limit the resulting degree of each vertex?
- How would you maintain this count efficiently if the tree could have edges added or removed dynamically?

### Pattern Connections

- 2 coloring for bipartiteness, a foundational technique whenever a graph's structure needs to be split into 2 mutually exclusive groups.
- Counting via multiplication of group sizes, a widely applicable strategy whenever pairs need to be counted across 2 known partitions.
- Complementary subtraction of existing structure, a common adjustment whenever a count includes elements that already exist and must be excluded.

> **Complexity Summary**
> 
> The 2 coloring with direct counting approach runs in O(number of vertices) time, using O(number of vertices) space for the coloring.

---

## Final Summary

- Pattern: 2 coloring combined with direct counting.
- Core Idea: a tree's natural 2 coloring determines exactly which new edges keep the graph free of odd length cycles.
- Time: O(number of vertices), from 1 coloring traversal.
- Space: O(number of vertices), for storing the coloring.
- Most Important Observation: a new edge avoids creating an odd length cycle exactly when it connects 2 differently colored vertices.
- Interview Difficulty: intermediate, a clean introduction to exploiting a tree's guaranteed bipartiteness.
- One line memory trick: multiply the 2 color group sizes, then subtract the tree's own edge count.

---

# Practice in the code editor

## Problem

Mahmoud and Ehab continue their adventures! As everybody in the evil land knows, Dr. Evil likes bipartite graphs, especially trees.

A tree is a connected acyclic graph. A bipartite graph is a graph whose vertices can be partitioned into 2 sets in such a way that for each edge (u, v) that belongs to the graph, u and v belong to different sets.

Dr. Evil gave Mahmoud and Ehab a tree consisting of n nodes and asked them to add edges to it in such a way that the graph is still bipartite. Besides, after adding these edges the graph should be simple (it must not contain loops or multiple edges). What is the maximum number of edges they can add?

A loop is an edge which connects a node with itself. A graph does not contain multiple edges when for each pair of nodes there is no more than one edge between them. A cycle and a loop are not the same.

Notes:
- A tree is bipartite in exactly one way (up to swapping the two sets), so every new edge must join the two sides of that split.
- The answer can exceed the range of a 32 bit integer.

Input format:
The first line contains a single integer n, the number of nodes. Each of the next n - 1 lines contains two integers u and v, meaning there is an edge between nodes u and v. The given graph is a tree.

Output format:
Print a single integer, the maximum number of edges that can be added so that the graph stays bipartite and simple.

## Examples

**Example 1**

```
Input:  n = 5, edges = [[1,2],[2,3],[3,4],[4,5]]
Output: 2
```

Coloring the path 1-2-3-4-5 alternately gives the sets {1, 3, 5} and {2, 4}. Edges may only join the two sets, which allows 3 * 2 = 6 edges, and 4 of them already exist. The new edges are 1-4 and 2-5, so the answer is 2.
**Example 2**

```
Input:  n = 4, edges = [[1,2],[1,3],[1,4]]
Output: 0
```

The sets are {1} and {2, 3, 4}. All 3 possible edges between them already exist, so no edge can be added.

## Constraints

- `1 <= n <= 10^5`
- `1 <= u, v <= n and u != v`
- `The edges form a tree`

## Hints

<details><summary>Hint 1</summary>

A tree is always bipartite through a simple 2 coloring.

</details>

<details><summary>Hint 2</summary>

A new edge avoids an odd cycle exactly when it connects 2 differently colored vertices.

</details>

<details><summary>Hint 3</summary>

Multiply the 2 color group sizes, then subtract the tree's own n-1 edges.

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
5
1 2
2 3
3 4
4 5
```

Expected output:

```
2
```

