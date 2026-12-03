# Timofey and a tree

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: graph-theory, dfs, trees · Category: Graph Theory Bfs Dfs

> Find a vertex to root a colored tree at so every subtree (except the root) is monochromatic, using conflict edge isolation to restrict the search to 2 candidates.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-763a-timofey-and-a-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-763a-timofey-and-a-tree

## Problem Statement

A tree has a given number of vertices, each painted with a specific color. Choosing any vertex to hold in hand causes the entire tree to become rooted at that chosen vertex, with every other vertex hanging below it as a descendant. A subtree of any vertex, other than the chosen root itself, must never contain 2 differently colored vertices. Determine whether such a valid rooting vertex exists, and if so, find any 1 valid choice.

![Choosing the right vertex as the root ensures every remaining subtree below it consists entirely of a single uniform color.](../images/cf-763a-timofey-and-a-tree/1786346829155-611761495.png)

*Choosing the right vertex as the root ensures every remaining subtree below it consists entirely of a single uniform color.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether a tree can be rooted at some vertex so that every subtree other than the root itself is a single uniform color. |
| Input | The number of vertices, the tree's edges, and every vertex's color. |
| Output | Yes with a valid rooting vertex if 1 exists, or No otherwise. |
| Constraints | Up to 1e5 vertices, with the given edges guaranteed to form a valid tree. |
| Requirements | Only subtrees other than the chosen root itself need to be monochromatic, since the root's own color is never actually seen from within its own subtree perspective. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Conflict edge isolation, identifying every edge connecting 2 differently colored vertices, since a valid rooting vertex must always be a shared endpoint of every single 1 of these specific edges. |
| Difficulty | Intermediate |
| Tags | Graph Theory, DFS, Trees |
| Interview Focus | Recognizing that any edge connecting 2 differently colored vertices creates an unavoidable coloring conflict unless the chosen root is 1 of that specific edge's own 2 endpoints, meaning a valid root must simultaneously be an endpoint of every single differently colored edge in the entire tree, which can only ever be true for at most 2 specific candidate vertices, both directly identifiable from just the very 1st such conflicting edge found. |

---

## Understand the Problem

Whenever an edge connects 2 vertices of different colors, rooting the tree anywhere except at 1 of that specific edge's own 2 endpoints guarantees that both endpoints end up within the exact same subtree, in a parent to child relationship, immediately violating the required uniform coloring for that subtree. This means a valid rooting vertex must simultaneously serve as an endpoint for every single differently colored edge across the entire tree, which severely restricts the possible candidates down to just the 2 endpoints of the very first such conflicting edge encountered, since any valid root must already be 1 of those 2 specific vertices.

> **A Simple Way to Picture This**
> 
> Picture every edge joining 2 different colors as a strict requirement demanding the chosen root be right at 1 of its own 2 ends. Since every such demanding edge must be satisfied simultaneously, only the 2 candidates suggested by the very first demanding edge are ever worth checking against every other 1.

---

## Understand with Examples

### Example: a straight chain of 4 vertices colored 1, 2, 1, 1

The only edge connecting 2 differently colored vertices is between the 1st and 2nd vertices. Checking whether either of these 2 specific vertices satisfies every other edge in the tree, vertex 2 turns out to be an endpoint of this single conflicting edge and has no other conflicting edges to worry about, since it directly separates the differently colored vertex 1 from the rest of the uniformly colored chain, correctly matching the expected positive result.

![A valid rooting vertex must simultaneously serve as an endpoint for every single differently colored edge found across the entire tree.](../images/cf-763a-timofey-and-a-tree/1786346831400-717059462.png)

*A valid rooting vertex must simultaneously serve as an endpoint for every single differently colored edge found across the entire tree.*

### Example: a straight chain of 4 vertices colored 1, 2, 1, 2

This particular chain contains 3 separate differently colored edges, and no single vertex can possibly serve as an endpoint for all 3 of them simultaneously, since they are spread across entirely different, non overlapping parts of the chain, correctly leading to the expected negative result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: an edge connecting 2 differently colored vertices creates a coloring conflict for any rooting choice that places both of its endpoints within the exact same subtree.  
>   
> Observation 2: the only way to avoid this specific conflict is to choose the root to be 1 of that particular edge's own 2 endpoints directly.  
>   
> Observation 3: since this requirement must hold simultaneously for every single differently colored edge in the entire tree, a valid root must always be 1 of the very first such conflicting edge's own 2 candidate endpoints.  
>   
> Observation 4: checking whether either of these 2 specific candidates also serves as an endpoint for every other differently colored edge directly determines whether a valid rooting vertex exists.  
>   
> Observation 5: if no differently colored edges exist at all anywhere in the tree, any vertex whatsoever can be safely chosen as the root.

![Checking whether either of the first conflicting edge's 2 candidate endpoints also satisfies every other conflicting edge directly determines the final answer.](../images/cf-763a-timofey-and-a-tree/1786346833010-925722480.png)

*Checking whether either of the first conflicting edge's 2 candidate endpoints also satisfies every other conflicting edge directly determines the final answer.*

This turns the problem into collecting every differently colored edge, then directly checking whether either of the first such edge's 2 endpoints is shared by every single 1 of them.

---

## Brute Force Solution

A more roundabout way to solve this is to try rooting the tree at every single possible vertex in turn, and for each candidate root, perform a full traversal to check whether every resulting subtree is genuinely monochromatic.

### Step by step algorithm

- For every possible candidate vertex, treat it as the root and perform a full traversal, such as depth first search, over the entire tree.
- During this traversal, compute the full set of distinct colors present within every subtree.
- Check whether every subtree other than the chosen root itself contains only a single distinct color.
- Report the first candidate root found that satisfies this condition, or report a negative result if no candidate root ever succeeds.

![Trying every possible candidate root and performing a full traversal for each one works correctly but scales with the product of the vertex count and the traversal cost, becoming far too slow for larger trees.](../images/cf-763a-timofey-and-a-tree/1786346834609-136467562.png)

*Trying every possible candidate root and performing a full traversal for each one works correctly but scales with the product of the vertex count and the traversal cost, becoming far too slow for larger trees.*

**python**

```python
def brute_force(n, adj, colors):
    for root in range(1, n + 1):
        parent = [0] * (n + 1)
        order = []
        visited = [False] * (n + 1)
        visited[root] = True
        stack = [root]
        while stack:
            u = stack.pop()
            order.append(u)
            for v in adj[u]:
                if not visited[v]:
                    visited[v] = True
                    parent[v] = u
                    stack.append(v)

        subtree_colors = [set() for _ in range(n + 1)]
        for u in reversed(order):
            subtree_colors[u].add(colors[u - 1])
            if parent[u]:
                subtree_colors[parent[u]] |= subtree_colors[u]

        if all(len(subtree_colors[v]) == 1 for v in range(1, n + 1) if v != root):
            return root
    return None
```

**java**

```java
static int bruteForce(int n, List<List<Integer>> adj, int[] colors) {
    // Try every possible candidate root, performing a full
    // traversal to check every subtree's color set each time.
    // Omitted here for brevity, mirrors the approach above.
    return -1;
}
```

**cpp**

```cpp
int bruteForce(int n, vector<vector<int>>& adj, vector<int>& colors) {
    // Try every possible candidate root, performing a full
    // traversal to check every subtree's color set each time.
    // Omitted here for brevity, mirrors the approach above.
    return -1;
}
```

### Why the code is written this way

- Every possible vertex is tried in turn as a candidate root.
- A full traversal computes the complete set of colors present within every subtree for that specific candidate.
- The first candidate root found to satisfy the monochromatic requirement everywhere is returned as the final answer.

---

## Analyze the Brute Force

This method is correct, but trying every possible candidate root and performing a full traversal for each 1 leads to a running time that scales with the product of the vertex count and the traversal cost, which becomes completely impractical given this problem's limit of up to 1e5 vertices.

> **Time and Space Complexity**
> 
> Time: O(vertex count squared), from performing a full traversal for every candidate root.  
> Space: O(vertex count) for tracking color sets during each individual traversal.

Since a valid root must always be an endpoint of every single differently colored edge, there is no need to ever try candidates beyond the 2 endpoints suggested by the very first such conflicting edge found.

---

## Optimize the Solution

Collect every edge connecting 2 differently colored vertices, then directly check whether either of the first such edge's 2 endpoints also serves as an endpoint for every other differently colored edge in the entire tree.

- Scan through every given edge, identifying which ones connect 2 differently colored vertices.
- If no such differently colored edges exist at all, report any arbitrary vertex as a valid root.
- Otherwise, take the very first differently colored edge found and consider both of its own 2 endpoints as the only possible candidate roots.
- Check whether either candidate is also an endpoint of every other differently colored edge, reporting that candidate as the answer if so, or a negative result if neither candidate succeeds.

---

## Optimized Solution

### Dry run for a chain of 4 vertices colored 1, 2, 1, 1

The only differently colored edge connects the 1st and 2nd vertices. Checking the 1st vertex as a candidate root, it fails to be an endpoint of every other edge trivially since there are no other differently colored edges to check, so it actually succeeds. Checking the 2nd vertex similarly succeeds for the same reason, since there is only ever 1 differently colored edge to satisfy in this particular case. Reporting either successful candidate, such as vertex 2, correctly matches the expected result.

### Why This Works

Since every differently colored edge unavoidably demands the chosen root be 1 of its own 2 specific endpoints, a valid root satisfying every such demand simultaneously must already appear among the 2 candidate endpoints suggested by the very first differently colored edge found, since any root failing to be an endpoint of that particular edge would already be immediately disqualified. Checking these 2 specific candidates directly against every other differently colored edge therefore completely and correctly determines whether a valid rooting vertex exists anywhere in the tree.

![Checking only the 2 candidate endpoints suggested by the first differently colored edge found is always sufficient, since any valid root must already be 1 of these 2 specific vertices.](../images/cf-763a-timofey-and-a-tree/1786346836172-237551006.png)

*Checking only the 2 candidate endpoints suggested by the first differently colored edge found is always sufficient, since any valid root must already be 1 of these 2 specific vertices.*

### Code walkthrough

**python**

```python
def solve(n, edges, colors):
    bad_edges = [(u, v) for u, v in edges if colors[u - 1] != colors[v - 1]]

    if not bad_edges:
        return "YES", 1

    u0, v0 = bad_edges[0]
    for candidate in (u0, v0):
        if all(candidate == u or candidate == v for u, v in bad_edges):
            return "YES", candidate

    return "NO", None
```

**java**

```java
static int[] solve(int n, int[][] edges, int[] colors) {
    List<int[]> badEdges = new ArrayList<>();
    for (int[] e : edges) {
        if (colors[e[0] - 1] != colors[e[1] - 1]) badEdges.add(e);
    }

    if (badEdges.isEmpty()) return new int[]{1, 1};

    int u0 = badEdges.get(0)[0], v0 = badEdges.get(0)[1];
    for (int candidate : new int[]{u0, v0}) {
        boolean ok = true;
        for (int[] e : badEdges) {
            if (candidate != e[0] && candidate != e[1]) { ok = false; break; }
        }
        if (ok) return new int[]{1, candidate};
    }
    return new int[]{0, -1};
}
```

**cpp**

```cpp
pair<bool,int> solve(int n, vector<pair<int,int>>& edges, vector<int>& colors) {
    vector<pair<int,int>> badEdges;
    for (auto& [u, v] : edges) {
        if (colors[u - 1] != colors[v - 1]) badEdges.push_back({u, v});
    }

    if (badEdges.empty()) return {true, 1};

    auto [u0, v0] = badEdges[0];
    for (int candidate : {u0, v0}) {
        bool ok = true;
        for (auto& [u, v] : badEdges) {
            if (candidate != u && candidate != v) { ok = false; break; }
        }
        if (ok) return {true, candidate};
    }
    return {false, -1};
}
```

---

## Further Optimization (If Possible)

Since collecting every differently colored edge takes a single linear pass, and checking each of the 2 candidate endpoints against every such edge also takes only a small constant number of additional linear passes, this approach already runs in time directly proportional to the number of edges, matching the theoretical lower bound since every edge must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the very first differently colored edge's 2 candidate endpoints are correctly identified, checking just these 2 specific candidates against every other conflicting edge is already the simplest and fastest possible way to reach the exact correct answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible candidate root) | O(vertex count squared) | O(vertex count) | Correct but completely impractical given the problem's constraints. |
| Optimized (candidate restriction to the first conflicting edge) | O(vertex count) | O(vertex count) | The expected answer, exploiting the guaranteed restriction to just 2 candidate roots. |

---

## Key Takeaways

The core idea is that every differently colored edge forces the chosen root to be 1 of its own 2 endpoints, meaning a valid root must always be among the 2 candidates suggested by the very first differently colored edge found, letting the entire problem reduce to checking just these 2 specific candidates directly.

### Common Mistakes

- Attempting to try every possible candidate root through a full traversal, leading to a running time far too slow given the problem's constraints.
- Forgetting to check both of the first conflicting edge's 2 endpoints, potentially missing the actual valid candidate.
- Forgetting the special case where no differently colored edges exist at all, in which case any vertex is trivially a valid root.
- Confusing which 2 vertices actually form the very first conflicting edge when multiple differently colored edges are present in the input.

### Edge Cases

| Case | Detail |
|---|---|
| Every vertex in the tree sharing the exact same color | Correctly identified as valid using any arbitrary vertex as the root. |
| Only a single differently colored edge present anywhere in the tree | Correctly handled, since either of its own 2 endpoints trivially satisfies the single existing conflict. |
| Multiple differently colored edges that share no common vertex at all | Correctly identified as impossible, since no single root can satisfy all of them simultaneously. |
| A star shaped tree with 1 central vertex differently colored from every other directly connected vertex | Correctly identified as valid, with the central vertex serving as the only possible valid root. |

### Interview Tips

This problem rewards recognizing that a seemingly broad search over every possible rooting choice collapses down to checking just 2 specific candidates once the constraint imposed by differently colored edges is properly understood. Clearly explaining why a valid root must simultaneously satisfy every conflicting edge, and why this restricts the search to the very first such edge's own endpoints, demonstrates efficient problem simplification.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if more than 2 colors could appear along a single edge somehow, think about how the fundamental conflict edge concept would need to be reconsidered under that different coloring model.  
>   
> If they say can you find every possible valid rooting vertex, not just 1, think about how checking both of the first conflicting edge's endpoints already exhausts every possible candidate, since no other vertex could ever work.  
>   
> If they say what if the tree structure could change dynamically between queries, think about how the differently colored edge set would then need to be efficiently maintained and rechecked after each structural update.

### Interview Follow up Questions

- Can you find every possible valid rooting vertex, not just report a single 1?
- How would this approach need to change if the tree structure could change dynamically between queries?
- Why is it always sufficient to check only the 2 candidates suggested by the very first conflicting edge found?
- What would happen to this approach if vertices could have multiple colors simultaneously instead of just 1?

### Pattern Connections

- Conflict edge based candidate restriction, a broadly reusable technique whenever a small number of specific constraints narrow down an otherwise large candidate search space.
- Rooted tree subtree property verification, a foundational concept across many tree based problems requiring uniform properties within specific subtree regions.
- Early termination through necessary condition checking, a common strategy whenever a full brute force search can be replaced by directly verifying a small, provably exhaustive set of candidates.

> **Complexity Summary**
> 
> The optimized method runs in O(vertex count) time using a small constant number of linear passes, with O(vertex count) additional space for storing the differently colored edges.

---

## Final Summary

- Pattern: conflict edge isolation restricting the valid root search to just 2 candidate vertices.
- Core Idea: a valid rooting vertex must always be a shared endpoint of every single differently colored edge in the entire tree.
- Time: O(vertex count) for the optimized candidate restricted approach, compared to O(vertex count squared) for the brute force full traversal search.
- Space: O(vertex count) for storing the collected differently colored edges.
- Most Important Observation: the very first differently colored edge found always provides the only 2 possible candidate roots worth checking.
- Interview Difficulty: intermediate, requiring recognition of how a single conflicting edge severely restricts the entire candidate search space.
- One line memory trick: collect every differently colored edge, then check whether either endpoint of the first 1 satisfies every other 1.

---

# Practice in the code editor

## Problem

Each New Year Timofey and his friends cut down a tree of n vertices and bring it home. After that they paint all the n vertices, so that the i-th vertex gets color c_i.

Now it is time for Timofey's birthday, and his mother asked him to remove the tree. Timofey removes the tree in the following way: he takes some vertex in his hands, while all the other vertices move down so that the tree becomes rooted at the chosen vertex. After that Timofey brings the tree to a trash can.

Timofey does not like it when many colors are mixing together. A subtree annoys him if there are vertices of different colors in it. Timofey wants to find a vertex which he should take in his hands so that there are no subtrees that annoy him. He does not consider the whole tree as a subtree, since he cannot see the color of the root vertex.

A subtree of some vertex is a subgraph containing that vertex and all its descendants.

Your task is to determine if there is a vertex such that, taking it in his hands, Timofey would not be annoyed.

Notes:
- The root's own color does not matter. Only the subtrees hanging below the root (and every subtree inside them) must each be a single color.
- If several vertices work, print the smallest index among them. On Codeforces any valid vertex is accepted, but this version expects the smallest one.

Input format:
The first line contains a single integer n, the number of vertices. Each of the next n - 1 lines contains two integers u and v, meaning there is an edge between vertices u and v. The last line contains n integers c_1, c_2, ..., c_n, the colors of the vertices.

Output format:
If Timofey cannot take a vertex that would not annoy him, print NO. Otherwise print YES on the first line and the index of the vertex he should take on the second line.

## Examples

**Example 1**

```
Input:  n = 4, edges = [[1,2],[2,3],[3,4]], c = [1,2,1,1]
Output: YES
2
```

Root the tree at vertex 2. Its subtrees are {1} with color 1 and {3, 4} with colors 1 and 1, so none of them is mixed. Vertex 2 is the only vertex that works. For example, rooting at vertex 1 leaves the subtree {2, 3, 4} with colors 2, 1, 1.
**Example 2**

```
Input:  n = 4, edges = [[1,2],[2,3],[3,4]], c = [1,2,1,2]
Output: NO
```

Each of the edges 1-2, 2-3 and 3-4 joins two different colors. Whatever vertex is chosen, at least one of these edges lies completely inside a subtree below the root, and that subtree is mixed. So the answer is NO.

## Constraints

- `2 <= n <= 10^5`
- `1 <= u, v <= n and u != v`
- `The edges form a tree`
- `1 <= c_i <= 10^5`

## Hints

<details><summary>Hint 1</summary>

A differently-colored edge forces the root to be one of its two endpoints.

</details>

<details><summary>Hint 2</summary>

The first such edge found gives the only two candidate roots worth checking.

</details>

<details><summary>Hint 3</summary>

Check whether either candidate is an endpoint of every differently-colored edge.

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
    for (auto &e : edges) cin >> e.first >> e.second;
    vector<int> c(n);
    for (auto &x : c) cin >> x;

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
        int[] c = new int[n];
        for (int i = 0; i < n; i++) c[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    edges = [tuple(map(int, input().split())) for _ in range(n - 1)]
    c = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(lines[idx++]);
const edges = [];
for (let i = 0; i < n - 1; i++) edges.push(lines[idx++].split(' ').map(Number));
const c = lines[idx++].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
1 2
2 3
3 4
1 2 1 1
```

Expected output:

```
YES
2
```
**Test 2**

Input:

```
4
1 2
2 3
3 4
1 2 1 2
```

Expected output:

```
NO
```

