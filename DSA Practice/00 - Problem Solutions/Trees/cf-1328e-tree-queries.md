# Tree Queries

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: trees, binary-lifting, lca · Category: Trees

> Determine, for each query's set of vertices, whether a single root-to-vertex path covers every listed vertex directly or as a neighbor, using binary lifting and 2 candidate endpoints per query.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1328e-tree-queries  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1328e-tree-queries

## Problem Statement

Given a tree of n vertices rooted at vertex 1, answer several queries, each providing a set of vertices. For each query, determine whether there exists some vertex u such that every listed vertex either lies on the path from the root to u, or is directly adjacent to some vertex on that path.

![For every query, deciding whether a single root-to-some-vertex path can cover every listed vertex, either directly or as a neighbor, is the goal here.](../images/cf-1328e-tree-queries/1786439087871-94372059.png)

*For every query, deciding whether a single root-to-some-vertex path can cover every listed vertex, either directly or as a neighbor, is the goal here.*

| Field | Detail |
|---|---|
| Problem Summary | For each query's set of vertices, determine whether some root-to-vertex path covers every listed vertex directly or as a neighbor. |
| Input | The tree's edges, followed by several queries each listing a set of vertices. |
| Output | For each query, whether such a covering path exists. |
| Constraints | The tree and the total size of all queries combined can be large enough that checking every possible path directly is far too slow. |
| Requirements | A vertex counts as covered if it lies exactly on the chosen path, or shares an edge with some vertex that does. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Binary lifting with a bounded candidate set, recognizing that only 2 possible path endpoints, built around the deepest listed vertex, ever need checking, and each check only needs fast ancestor jumping. |
| Difficulty | Advanced |
| Tags | Trees, Binary Lifting, LCA |
| Interview Focus | Recognizing that a seemingly open ended search over every possible path can often be narrowed down to a small, fixed number of promising candidates, determined by a single extremal element. |

---

## Understand the Problem

Since a covering path can never extend beyond the deepest listed vertex without wasting reach, and that deepest vertex must itself either sit exactly on the path or right next to it, only 2 candidate paths are ever worth considering, 1 ending exactly at the deepest listed vertex, and 1 ending just 1 step short of it. Checking whether every other listed vertex is covered by either of these 2 candidate paths only ever requires jumping a known number of steps upward from the candidate's own endpoint, a task that can be made very fast with the right preprocessing.

> **A Simple Way to Picture This**
> 
> Picture drawing a single line from the root down toward the deepest listed stop, either running the line exactly to that stop, or stopping it just short so the stop hangs off the very end, and checking whether every other listed vertex lands somewhere along or right beside that same line.

---

## Understand with Examples

### Example: a query where the deepest vertex sits at the very end

If every other listed vertex in a query happens to be an ancestor of the deepest listed vertex, then the path running exactly from the root down to that deepest vertex directly covers every one of them, since they all sit precisely along that path.

![Only 2 candidate paths, built around the deepest listed vertex, ever need checking, using fast ancestor jumping to verify coverage.](../images/cf-1328e-tree-queries/1786439090258-403490389.png)

*Only 2 candidate paths, built around the deepest listed vertex, ever need checking, using fast ancestor jumping to verify coverage.*

### Example: a query where 1 vertex only fits as a neighbor

If a listed vertex shares a parent with the deepest listed vertex, rather than being an ancestor of it, then the path ending exactly at the deepest vertex would fail to cover it directly, but the path stopping 1 step short, at that shared parent, would cover both the deepest vertex and this sibling as neighbors hanging off the very same endpoint.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a covering path can never usefully extend past the single deepest vertex listed in a query, since nothing deeper needs covering.  
>   
> Observation 2: this deepest vertex must itself be covered, either by sitting exactly on the path, meaning the path should end there, or by sitting right next to it, meaning the path should end at its parent instead.  
>   
> Observation 3: these 2 possibilities give exactly 2 candidate path endpoints worth checking for the entire query.  
>   
> Observation 4: checking whether some other listed vertex is covered by a candidate endpoint only requires comparing depths and jumping the right number of steps upward from that endpoint, either landing exactly on the vertex, or landing on its parent.  
>   
> Observation 5: precomputing fast ancestor jumping for the whole tree once lets every 1 of these checks run quickly across every query.

![Precomputing fast ancestor jumping once, then testing only the 2 candidate endpoints built around each query's deepest vertex, answers every query efficiently.](../images/cf-1328e-tree-queries/1786439092289-11554233.png)

*Precomputing fast ancestor jumping once, then testing only the 2 candidate endpoints built around each query's deepest vertex, answers every query efficiently.*

This turns the problem into 1 preprocessing step for fast ancestor jumping, followed by testing just 2 candidates per query.

---

## Brute Force Solution

A brute force approach might, for every query, try every possible vertex in the entire tree as the path's endpoint, building that path directly and checking whether it covers every listed vertex.

### Step by step algorithm

- For each query, consider every possible vertex in the tree as a candidate path endpoint.
- For each candidate, build the full path from the root down to that endpoint directly.
- Collect every vertex on this path, along with every vertex directly adjacent to any of them.
- Check whether every listed vertex in the query appears in this collected coverage set.
- Report the query as satisfiable if any candidate endpoint succeeds, and repeat this entire process for every query.

![Trying every possible path endpoint directly for every query repeats work that testing just 2 well chosen candidates would avoid entirely.](../images/cf-1328e-tree-queries/1786439094135-532374911.png)

*Trying every possible path endpoint directly for every query repeats work that testing just 2 well chosen candidates would avoid entirely.*

**python**

```python
def brute_force(n, adj, parent, queries):
    def covered_by(endpoint):
        path = set()
        cur = endpoint
        while cur != 0:
            path.add(cur)
            cur = parent[cur]
        covered = set(path)
        for p in path:
            covered.update(adj[p])
        return covered

    results = []
    for vertices in queries:
        ok = False
        for endpoint in range(1, n + 1):
            covered = covered_by(endpoint)
            if all(v in covered for v in vertices):
                ok = True
                break
        results.append(ok)
    return results
```

**java**

```java
static boolean[] bruteForce(int n, Map<Integer, List<Integer>> adj, int[] parent, List<List<Integer>> queries) {
    // Try every possible path endpoint directly for every query,
    // far too slow once the tree and queries grow large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return new boolean[queries.size()];
}
```

**cpp**

```cpp
vector<bool> bruteForce(int n, unordered_map<int, vector<int>>& adj, vector<int>& parent, vector<vector<int>>& queries) {
    // Try every possible path endpoint directly for every query,
    // far too slow once the tree and queries grow large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {};
}
```

### Why the code is written this way

- Every possible path endpoint is checked directly, guaranteeing correctness by exhaustive search.
- Collecting the path together with its neighbors matches the problem's own coverage definition exactly.
- This approach works correctly on tiny trees, but the number of possible endpoints, multiplied by the number of queries, becomes far too slow once both grow large.

---

## Analyze the Brute Force

Trying every possible path endpoint for every query means the total work grows with the tree's size multiplied by both the number of queries and the size of each query, which becomes impractical once these grow large, especially since only 2 specific candidate endpoints, built around each query's own deepest vertex, ever actually need checking.

> **Time and Space Complexity**
> 
> Time: O(number of vertices times number of queries times query size), from checking every endpoint.  
> Space: O(number of vertices), for a single path's coverage set.

This motivates precomputing fast ancestor jumping once, then testing only 2 candidates per query.

---

## Optimize the Solution

Precompute, for the entire tree, the ability to jump directly to any ancestor a given number of steps above any vertex, using a doubling technique built once at the start. For each query, find the listed vertex with the greatest depth, and test both that vertex itself and its direct parent as candidate path endpoints, checking every other listed vertex's coverage using fast ancestor jumps from each candidate.

![Precomputed fast ancestor jumping, combined with testing only 2 candidate endpoints per query, replaces trying every possible path directly.](../images/cf-1328e-tree-queries/1786439095927-913760822.png)

*Precomputed fast ancestor jumping, combined with testing only 2 candidate endpoints per query, replaces trying every possible path directly.*

- Build the tree's depth and parent information once with a single traversal from the root.
- Precompute a doubling table allowing any vertex's ancestor at any given number of steps above it to be found quickly.
- For each query, find the listed vertex with the greatest depth, and form 2 candidate endpoints, that vertex itself, and its direct parent.
- For each candidate endpoint, check every listed vertex by comparing depths and jumping upward from the endpoint, verifying it lands either exactly on the vertex or on the vertex's own parent.
- Report the query as satisfiable if either candidate endpoint successfully covers every listed vertex.

---

## Optimized Solution

### Dry run for a query listing vertices sharing an ancestor line

With the deepest listed vertex identified, testing the candidate ending exactly at that vertex first checks every other listed vertex by jumping upward the exact right number of steps and confirming it lands precisely on that vertex, succeeding whenever every listed vertex genuinely lies along that single ancestor line, exactly matching this problem's expected coverage.

### Why This Works

Since a covering path never needs to extend past the deepest listed vertex, and that vertex itself must be covered either directly or as a neighbor, checking only the 2 candidate endpoints built from it, the vertex itself and its parent, is guaranteed to include the true covering path whenever 1 exists, and verifying every other listed vertex against a fixed candidate endpoint reduces to a small, constant number of fast ancestor jumps, correctly and efficiently confirming coverage without ever needing to consider any other candidate path.

### Code walkthrough

**python**

```python
import sys

def build(n, edges, root=1):
    from collections import deque, defaultdict
    adj = defaultdict(list)
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)
    parent = [0] * (n + 1)
    depth = [0] * (n + 1)
    visited = [False] * (n + 1)
    visited[root] = True
    queue = deque([root])
    while queue:
        u = queue.popleft()
        for v in adj[u]:
            if not visited[v]:
                visited[v] = True
                parent[v] = u
                depth[v] = depth[u] + 1
                queue.append(v)
    return parent, depth

def build_lifting(n, parent, LOG=20):
    up = [[0] * (n + 1) for _ in range(LOG)]
    up[0] = parent[:]
    for k in range(1, LOG):
        for v in range(1, n + 1):
            up[k][v] = up[k - 1][up[k - 1][v]] if up[k - 1][v] else 0
    return up

def kth_ancestor(up, v, k, LOG=20):
    for i in range(LOG):
        if (k >> i) & 1:
            v = up[i][v]
            if v == 0:
                return 0
    return v

def covered(up, parent, depth, endpoint, v, LOG=20):
    d_end = depth[endpoint]
    d_v = depth[v]
    if d_v <= d_end and kth_ancestor(up, endpoint, d_end - d_v, LOG) == v:
        return True
    p = parent[v]
    if p and depth[p] <= d_end and kth_ancestor(up, endpoint, d_end - depth[p], LOG) == p:
        return True
    return v == endpoint

def solve(n, edges, queries):
    parent, depth = build(n, edges)
    up = build_lifting(n, parent)

    results = []
    for vertices in queries:
        far = max(vertices, key=lambda v: depth[v])
        candidates = [far]
        pf = kth_ancestor(up, far, 1)
        if pf:
            candidates.append(pf)

        ok = any(
            all(covered(up, parent, depth, e, v) for v in vertices)
            for e in candidates
        )
        results.append("YES" if ok else "NO")
    return results
```

**java**

```java
static int[] parent, depth;
static int[][] up;
static final int LOG = 20;

static int kthAncestor(int v, int k) {
    for (int i = 0; i < LOG && v != 0; i++) {
        if (((k >> i) & 1) == 1) v = up[i][v];
    }
    return v;
}

static boolean covered(int endpoint, int v) {
    int dEnd = depth[endpoint], dV = depth[v];
    if (dV <= dEnd && kthAncestor(endpoint, dEnd - dV) == v) return true;
    int p = parent[v];
    if (p != 0 && depth[p] <= dEnd && kthAncestor(endpoint, dEnd - depth[p]) == p) return true;
    return v == endpoint;
}

static String solveQuery(int[] vertices) {
    int far = vertices[0];
    for (int v : vertices) if (depth[v] > depth[far]) far = v;

    int[] candidates = {far, kthAncestor(far, 1)};
    for (int e : candidates) {
        if (e == 0) continue;
        boolean ok = true;
        for (int v : vertices) {
            if (!covered(e, v)) { ok = false; break; }
        }
        if (ok) return "YES";
    }
    return "NO";
}
```

**cpp**

```cpp
vector<int> parent, depth;
vector<vector<int>> up;
const int LOG = 20;

int kthAncestor(int v, int k) {
    for (int i = 0; i < LOG && v != 0; i++) {
        if ((k >> i) & 1) v = up[i][v];
    }
    return v;
}

bool covered(int endpoint, int v) {
    int dEnd = depth[endpoint], dV = depth[v];
    if (dV <= dEnd && kthAncestor(endpoint, dEnd - dV) == v) return true;
    int p = parent[v];
    if (p != 0 && depth[p] <= dEnd && kthAncestor(endpoint, dEnd - depth[p]) == p) return true;
    return v == endpoint;
}

string solveQuery(vector<int>& vertices) {
    int far = vertices[0];
    for (int v : vertices) if (depth[v] > depth[far]) far = v;

    vector<int> candidates = {far, kthAncestor(far, 1)};
    for (int e : candidates) {
        if (e == 0) continue;
        bool ok = true;
        for (int v : vertices) {
            if (!covered(e, v)) { ok = false; break; }
        }
        if (ok) return "YES";
    }
    return "NO";
}
```

---

## Further Optimization (If Possible)

Since the doubling table is built only once for the entire tree, and every query only ever tests 2 candidates using a small, logarithmic number of ancestor jumps per listed vertex, this approach already runs efficiently across every query, dominated only by the total size of all queries combined.

> **Why There Is Only One Real Rule Here**
> 
> Every listed vertex in a query must be checked against both candidate endpoints at least once, so no approach can skip fewer than this many checks per query.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every endpoint, every query) | O(vertex count times query count times query size) | O(vertex count) | Correct but far too slow once the tree and queries grow large. |
| Binary lifting with 2 candidates per query | O((vertex count plus total query size) times the logarithm of the vertex count) | O(vertex count times the logarithm of the vertex count), for the lifting table | The expected and correct approach, narrowing every query down to 2 candidates. |

---

## Key Takeaways

The core idea is that an apparently open ended search over every possible covering path narrows down to just 2 well chosen candidates, both built directly from the single deepest vertex in a query, letting fast ancestor jumping verify coverage efficiently.

### Common Mistakes

- Forgetting to also check the candidate ending 1 step short of the deepest vertex, missing queries where that vertex only fits as a neighbor.
- Checking only whether a vertex sits exactly on a candidate path, forgetting the neighbor case entirely.
- Mishandling the root's own lack of a parent when computing the second candidate endpoint.
- Using a linear climb instead of precomputed doubling, making each check far slower than necessary.

### Edge Cases

| Case | Detail |
|---|---|
| A query listing just the root alone | Correctly results in a yes, since the root trivially sits on any path starting there. |
| A query listing vertices scattered across entirely different branches | Correctly results in a no, since no single path could ever cover branches that diverge too early. |
| A query listing only the single deepest vertex in the tree | Correctly results in a yes, since a path ending exactly there trivially covers it. |
| Multiple listed vertices sharing the exact same maximum depth | Correctly handled, since either one could be chosen as the deepest vertex for testing candidates. |

### Interview Tips

This problem rewards recognizing that an extremal element, here the deepest listed vertex, can narrow an open ended search down to a small, fixed number of promising candidates. Clearly explaining why exactly 2 candidates, and not more, ever need checking demonstrates a solid grasp of bounding a search space using a single well chosen anchor point.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if coverage needed to include vertices within 2 steps of the path instead of just 1, think about how the candidate set and the ancestor jump distances would both need to expand accordingly.  
>   
> If they say what if you also needed to report the actual path achieving coverage, not just whether it exists, think about how the winning candidate endpoint already identifies it directly.  
>   
> If they say can you answer these queries if the tree itself could change between them, think about which parts of the precomputed lifting table would need to be rebuilt after such a change.

### Interview Follow up Questions

- How would this approach change if coverage needed to include vertices within 2 steps of the path, not just 1?
- How would you also report the actual covering path, not just whether one exists?
- What would change if the tree could have edges added or removed between queries?
- How would you adapt this approach if queries needed the shortest such covering path, rather than just any valid one?

### Pattern Connections

- Binary lifting for fast ancestor queries, a foundational technique whenever a tree needs efficient jumps to ancestors at arbitrary distances.
- Bounding a search by an extremal element, a recurring strategy whenever the single deepest, farthest, or largest item in a set determines the entire structure of a solution.
- Lowest common ancestor style reasoning, a broader family of techniques for answering structural questions about paths and ancestry in trees.

> **Complexity Summary**
> 
> The binary lifting with 2 candidates per query approach runs in O((vertex count plus total query size) times the logarithm of the vertex count) time, using O(vertex count times the logarithm of the vertex count) space for the lifting table.

---

## Final Summary

- Pattern: binary lifting combined with a search space bounded by a single extremal vertex.
- Core Idea: only 2 candidate path endpoints, built from a query's deepest vertex, ever need checking for coverage.
- Time: O((vertex count plus total query size) times the logarithm of the vertex count), from precomputed lifting and constant candidates per query.
- Space: O(vertex count times the logarithm of the vertex count), for the lifting table.
- Most Important Observation: a covering path never needs to extend past a query's single deepest listed vertex.
- Interview Difficulty: advanced, a rewarding exercise in bounding a search space using binary lifting.
- One line memory trick: test only the deepest vertex and its parent as path endpoints, using fast ancestor jumps to verify coverage.

---

# Practice in the code editor

## Problem

You are given a rooted tree consisting of n vertices numbered from 1 to n. The root of the tree is vertex 1. A tree is a connected undirected graph with n - 1 edges.

You are given m queries. The i-th query consists of a set of k_i distinct vertices v_i[1], v_i[2], ..., v_i[k_i]. Your task is to say whether there is a path from the root to some vertex u such that each of the given k_i vertices either belongs to this path or is at distance 1 from some vertex of this path.

The path always starts at the root and goes down to u; u may be the root itself.

Input format: the first line contains two integers n and m, the number of vertices and the number of queries. Each of the next n - 1 lines contains two integers u and v describing an edge of the tree. Each of the next m lines describes a query: it starts with an integer k_i, followed by k_i distinct vertices v_i[1], ..., v_i[k_i].

Output format: for each query print one line containing YES if the required path exists, and NO otherwise.

## Examples

**Example 1**

```
Input:  n = 10, m = 6, edges = [[1,2],[1,3],[1,4],[2,5],[2,6],[3,7],[7,8],[7,9],[9,10]], queries = [[3,8,9,10],[2,4,6],[2,1,5],[4,8,2],[6,10],[5,4,7]]
Output: YES
YES
YES
YES
NO
NO
```

Query 1: the path 1 -> 3 -> 7 -> 9 -> 10 contains 3, 9, 10 and 8 is adjacent to 7. Query 2: the path 1 -> 2 -> 6 contains 2 and 6, and 4 is adjacent to 1. Query 3: the path 1 -> 2 -> 5 works. Query 4: the path 1 -> 3 -> 7 -> 8 covers 8, 4 and 2 are adjacent to the root. Query 5: 6 and 10 lie in different subtrees far from the root, so no path covers both. Query 6: 5 needs the path to reach 2 and 7 needs it to reach 3, impossible together.
**Example 2**

```
Input:  n = 6, m = 1, edges = [[1,2],[1,3],[1,4],[2,5],[3,6]], queries = [[5,6]]
Output: NO
```

Vertex 5 can only be covered if the path reaches 2, and vertex 6 only if it reaches 3. A root path cannot enter both subtrees, so the answer is NO.

## Constraints

- `2 <= n <= 2 * 10^5`
- `1 <= m <= 2 * 10^5`
- `1 <= k_i <= n`
- `The vertices in one query are distinct`
- `The sum of k_i over all queries does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

A covering path never needs to extend past a query's single deepest listed vertex.

</details>

<details><summary>Hint 2</summary>

Only 2 candidate endpoints, that vertex and its parent, ever need checking.

</details>

<details><summary>Hint 3</summary>

Precompute binary lifting once to check coverage with fast ancestor jumps.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<pair<int,int>> edges(n - 1);
    for (auto &[a, b] : edges) cin >> a >> b;
    vector<vector<int>> queries(m);
    for (auto &q : queries) {
        int k;
        cin >> k;
        q.resize(k);
        for (auto &v : q) cin >> v;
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
        int n = sc.nextInt(), m = sc.nextInt();
        int[][] edges = new int[n - 1][2];
        for (int i = 0; i < n - 1; i++) {
            edges[i][0] = sc.nextInt();
            edges[i][1] = sc.nextInt();
        }
        int[][] queries = new int[m][];
        for (int i = 0; i < m; i++) {
            int k = sc.nextInt();
            queries[i] = new int[k];
            for (int j = 0; j < k; j++) queries[i][j] = sc.nextInt();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    edges = [tuple(map(int, input().split())) for _ in range(n - 1)]
    queries = []
    for _ in range(m):
        parts = list(map(int, input().split()))
        queries.append(parts[1:])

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
for (let i = 0; i < n - 1; i++) edges.push(lines[idx++].split(' ').map(Number));
const queries = [];
for (let i = 0; i < m; i++) {
  const parts = lines[idx++].split(' ').map(Number);
  queries.push(parts.slice(1));
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
10 6
1 2
1 3
1 4
2 5
2 6
3 7
7 8
7 9
9 10
4 3 8 9 10
3 2 4 6
3 2 1 5
3 4 8 2
2 6 10
3 5 4 7
```

Expected output:

```
YES
YES
YES
YES
NO
NO
```

