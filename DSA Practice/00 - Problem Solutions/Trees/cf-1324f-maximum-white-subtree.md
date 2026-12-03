# Maximum White Subtree

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: trees, dynamic-programming, dfs-recursion · Category: Trees

> Find, for every vertex, the maximum white minus black count achievable over a connected group containing it, using a 2 pass re-rooting tree dynamic program.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1324f-maximum-white-subtree  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1324f-maximum-white-subtree

## Problem Statement

Given a tree of n vertices, each colored either white or black, find, for every vertex independently, the maximum value of white vertex count minus black vertex count achievable by any connected group of vertices that includes it.

![For every vertex, finding the best connected group containing it that maximizes white count minus black count is the goal here.](../images/cf-1324f-maximum-white-subtree/1786438494821-971287008.png)

*For every vertex, finding the best connected group containing it that maximizes white count minus black count is the goal here.*

| Field | Detail |
|---|---|
| Problem Summary | For every vertex, find the maximum white minus black count achievable over any connected group of vertices containing it. |
| Input | The number of vertices, each vertex's color, and the tree's edges. |
| Output | For every vertex, its best achievable white minus black score. |
| Constraints | The tree can be large enough that exploring every possible connected group for every vertex directly is far too slow. |
| Requirements | The chosen group of vertices must always form a single connected piece of the tree. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Re-rooting tree dynamic programming, recognizing that a first pass computing each vertex's best downward only score can be reused in a second pass to account for the direction through its parent too. |
| Difficulty | Advanced |
| Tags | Trees, Dynamic Programming, DFS/Recursion |
| Interview Focus | Recognizing that computing an answer independently from every vertex's own perspective often reduces to 2 passes, 1 gathering information inward, and 1 redistributing it outward using values already computed. |

---

## Understand the Problem

Since the best connected group containing a given vertex might extend both downward into its descendants and upward through its parent, computing this fully for every vertex from scratch would repeat an enormous amount of shared work. Instead, computing each vertex's best possible score using only its own descendants first, then reusing this information to figure out what lies beyond it in every other direction, lets every vertex's true answer be built from information that has already been computed elsewhere.

> **A Simple Way to Picture This**
> 
> Picture standing at each fork in the tree and asking which nearby branches are worth including, a branch that overall nets a negative score should always be left out, since including it can only ever hurt, never help.

---

## Understand with Examples

### Example: a branch that helps versus one that hurts

If a vertex has 2 children, 1 whose own best downward score is positive and 1 whose own best downward score is negative, the optimal connected group containing that vertex should include the positive branch entirely, since it only adds to the total, while excluding the negative branch entirely, since including it would only subtract from the total.

![A first pass computes each vertex's best score using only its own descendants, keeping only branches that contribute positively.](../images/cf-1324f-maximum-white-subtree/1786438497182-55796514.png)

*A first pass computes each vertex's best score using only its own descendants, keeping only branches that contribute positively.*

### Example: why the parent's direction also matters

A leaf vertex with a poor own color might still achieve a good overall score if the group is allowed to extend upward through its parent into a richer part of the tree, something a purely downward computation alone could never capture on its own.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for a single vertex, the best group built using only its own descendants keeps exactly the child branches whose own best downward score is positive, discarding any that would net negative.  
>   
> Observation 2: computing this downward only score for every vertex, working from the leaves upward, gives a solid first pass of information.  
>   
> Observation 3: the true best score for a vertex might also extend through its parent, into parts of the tree its downward only score never considered.  
>   
> Observation 4: a parent's own true best score already accounts for every branch worth keeping, including possibly the very child being considered, so removing that child's own downward contribution from the parent's total reveals exactly what lies beyond the child through the parent.  
>   
> Observation 5: combining a vertex's downward only score with this extra contribution from its parent's direction, keeping it only if positive, gives every vertex's true final answer.

![A second pass reuses each parent's already computed true best score, subtracting out a specific child's own contribution to reveal what lies beyond it.](../images/cf-1324f-maximum-white-subtree/1786438498991-900216592.png)

*A second pass reuses each parent's already computed true best score, subtracting out a specific child's own contribution to reveal what lies beyond it.*

This turns the problem into 2 traversals, 1 gathering downward only information, and 1 redistributing the full picture outward.

---

## Brute Force Solution

A brute force approach might, for every vertex separately, explore every possible connected group of vertices containing it, tracking the best white minus black score found.

### Step by step algorithm

- For each vertex, consider every possible connected group of vertices that includes it.
- For each such group, compute the count of white vertices minus the count of black vertices within it.
- Track the largest score found across every possible group.
- Report this largest score as the answer for that vertex.
- Repeat this entire process independently for every vertex in the tree.

![Exploring every possible connected group separately for every vertex repeats work that 2 reusable traversal passes would avoid entirely.](../images/cf-1324f-maximum-white-subtree/1786438501006-794480667.png)

*Exploring every possible connected group separately for every vertex repeats work that 2 reusable traversal passes would avoid entirely.*

**python**

```python
def brute_force(n, colors, adj):
    def score(group):
        return sum(1 if colors[v] == 1 else -1 for v in group)

    def all_connected_groups_containing(start):
        best = -10**9
        for mask in range(1, 1 << n):
            if not (mask & (1 << (start - 1))):
                continue
            group = [v for v in range(1, n + 1) if mask & (1 << (v - 1))]
            group_set = set(group)
            visited = {group[0]}
            stack = [group[0]]
            while stack:
                u = stack.pop()
                for w in adj[u]:
                    if w in group_set and w not in visited:
                        visited.add(w)
                        stack.append(w)
            if len(visited) == len(group):
                best = max(best, score(group))
        return best

    return [all_connected_groups_containing(v) for v in range(1, n + 1)]
```

**java**

```java
static int[] bruteForce(int n, int[] colors, Map<Integer, List<Integer>> adj) {
    // Explore every possible connected group separately for
    // every vertex, far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<int>& colors, unordered_map<int, vector<int>>& adj) {
    // Explore every possible connected group separately for
    // every vertex, far too slow once the tree grows large.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {};
}
```

### Why the code is written this way

- Every possible connected group is checked directly, guaranteeing correctness by exhaustive search.
- Verifying connectivity before scoring a group matches the problem's own requirement exactly.
- This approach works correctly on tiny trees, but the number of possible groups grows explosively as the tree grows, and this repeats independently for every single vertex.

---

## Analyze the Brute Force

Exploring every possible connected group for every vertex separately means the total work grows exponentially with the tree's size, multiplied further by the number of vertices, which becomes utterly impractical well before the given limits are reached, especially since a vertex's best score shares an enormous amount of structure with its neighbors' own best scores.

> **Time and Space Complexity**
> 
> Time: exponential in the number of vertices, repeated for every vertex.  
> Space: O(number of vertices), for tracking a candidate group.

This motivates a 2 pass approach, first gathering downward only information, then redistributing it outward to every vertex.

---

## Optimize the Solution

Perform a first traversal from the leaves upward, computing each vertex's best score using only its own descendants, keeping a child's contribution only when it is positive. Then perform a second traversal from the root outward, computing each vertex's true final score by combining its own downward only score with whatever extra positive contribution comes from its parent's direction, found by removing the vertex's own contribution from the parent's already known true score.

![A downward pass followed by an outward redistribution pass replaces exploring every possible connected group separately for every vertex.](../images/cf-1324f-maximum-white-subtree/1786438502843-593057974.png)

*A downward pass followed by an outward redistribution pass replaces exploring every possible connected group separately for every vertex.*

- Process vertices from the leaves upward, computing each vertex's downward only best score as its own color value plus the positive contributions of its children.
- Set the root's true final score equal to its own downward only score, since it has no parent to extend through.
- Process vertices from the root outward, and for each child, compute the extra contribution available through the parent by subtracting the child's own positive contribution from the parent's true score, keeping it only if positive.
- Add this extra contribution to the child's own downward only score to get the child's true final score.
- Repeat this outward redistribution until every vertex's true final score has been computed.

---

## Optimized Solution

### Dry run for a small tree with mixed colors

Computing downward only scores from the leaves upward correctly identifies which branches are worth keeping at every vertex. Redistributing outward from the root, a leaf whose own downward only score is negative might still gain a positive true final score once the extra contribution available through its parent's own richer surroundings is added in, exactly the sort of situation a purely downward computation alone could never capture.

### Why This Works

Since a vertex's downward only score already correctly identifies the best possible group using just its descendants, and a parent's own true final score already accounts for every worthwhile branch including the vertex itself, subtracting the vertex's own contribution from that parent's total correctly isolates exactly what remains available through the parent's other directions, and combining this extra contribution with the vertex's own downward only score, keeping it only when positive, correctly produces the true best score achievable from anywhere in the tree.

### Code walkthrough

**python**

```python
def solve(n, colors, edges):
    adj = {i: [] for i in range(1, n + 1)}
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

    value = {i: (1 if colors[i] == 1 else -1) for i in range(1, n + 1)}
    down = {}
    for u in reversed(order):
        children = [v for v in adj[u] if v != parent[u]]
        down[u] = value[u] + sum(max(0, down[c]) for c in children)

    answer = {1: down[1]}
    for u in order:
        children = [v for v in adj[u] if v != parent[u]]
        for c in children:
            extra = max(0, answer[u] - max(0, down[c]))
            answer[c] = down[c] + extra

    return [answer[i] for i in range(1, n + 1)]
```

**java**

```java
static int[] solve(int n, int[] colors, int[][] edges) {
    List<List<Integer>> adj = new ArrayList<>();
    for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
    for (int[] e : edges) {
        adj.get(e[0]).add(e[1]);
        adj.get(e[1]).add(e[0]);
    }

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

    int[] value = new int[n + 1];
    for (int i = 1; i <= n; i++) value[i] = colors[i] == 1 ? 1 : -1;

    int[] down = new int[n + 1];
    for (int i = order.size() - 1; i >= 0; i--) {
        int u = order.get(i);
        int sum = value[u];
        for (int v : adj.get(u)) {
            if (v != parent[u]) sum += Math.max(0, down[v]);
        }
        down[u] = sum;
    }

    int[] answer = new int[n + 1];
    answer[1] = down[1];
    for (int u : order) {
        for (int c : adj.get(u)) {
            if (c == parent[u]) continue;
            int extra = Math.max(0, answer[u] - Math.max(0, down[c]));
            answer[c] = down[c] + extra;
        }
    }

    int[] result = new int[n];
    for (int i = 1; i <= n; i++) result[i - 1] = answer[i];
    return result;
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<int>& colors, vector<pair<int,int>>& edges) {
    vector<vector<int>> adj(n + 1);
    for (auto& [u, v] : edges) {
        adj[u].push_back(v);
        adj[v].push_back(u);
    }

    vector<int> parent(n + 1, -2);
    parent[1] = -1;
    vector<bool> visited(n + 1, false);
    visited[1] = true;
    vector<int> stack = {1}, order;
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

    vector<int> value(n + 1);
    for (int i = 1; i <= n; i++) value[i] = colors[i] == 1 ? 1 : -1;

    vector<int> down(n + 1, 0);
    for (int i = (int)order.size() - 1; i >= 0; i--) {
        int u = order[i];
        int sum = value[u];
        for (int v : adj[u]) {
            if (v != parent[u]) sum += max(0, down[v]);
        }
        down[u] = sum;
    }

    vector<int> answer(n + 1, 0);
    answer[1] = down[1];
    for (int u : order) {
        for (int c : adj[u]) {
            if (c == parent[u]) continue;
            int extra = max(0, answer[u] - max(0, down[c]));
            answer[c] = down[c] + extra;
        }
    }

    return vector<int>(answer.begin() + 1, answer.end());
}
```

---

## Further Optimization (If Possible)

Since each of the 2 traversal passes visits every vertex and every edge exactly once, this approach already runs in linear time overall, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every vertex must be visited at least once in each pass to compute both its downward only score and its true final score, so no approach can skip fewer than 2 full traversals.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every group, every vertex) | Exponential in the number of vertices, repeated per vertex | O(number of vertices) | Correct only on tiny trees, utterly infeasible otherwise. |
| Re-rooting with 2 traversal passes | O(number of vertices) | O(number of vertices), for the downward and final score arrays | The expected and correct approach, reusing shared computation across every vertex. |

---

## Key Takeaways

The core idea is that computing an independent answer from every vertex's own perspective often reduces to 2 reusable passes, 1 gathering information from descendants, and 1 redistributing the full picture outward using values already known from the first pass.

### Common Mistakes

- Forgetting to discard a negative scoring branch, since including it can only ever hurt the total, never help.
- Double counting a child's own contribution when computing the extra amount available through its parent's other directions.
- Computing the second pass before the first pass has fully finished, using incomplete downward only scores.
- Forgetting that the root has no parent, and mishandling its true final score as though it needed the same redistribution as every other vertex.

### Edge Cases

| Case | Detail |
|---|---|
| Every vertex sharing the same color | Correctly results in every vertex's answer equal to the count of vertices in the entire tree, or its negative, depending on the shared color. |
| A single vertex with no neighbors | Correctly results in an answer equal to just that vertex's own color value. |
| A tree that is just a single long chain | Correctly handled, since the downward and outward passes both naturally follow the chain's own structure. |
| A vertex whose every neighboring branch scores negatively | Correctly results in an answer equal to just that vertex's own color value, since no branch is worth including. |

### Interview Tips

This problem rewards recognizing re-rooting as a general technique whenever an answer needs to be computed independently from every vertex's own viewpoint in a tree. Clearly explaining why subtracting a child's own contribution from its parent's already known total correctly isolates what remains beyond that child demonstrates a strong grasp of this reusable computation pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the tree could have its colors updated dynamically between queries, think about how the 2 pass approach would need to be redone, or replaced with a more dynamic structure, after each update.  
>   
> If they say what if you needed to also report the actual best group of vertices, not just its score, think about how tracking which branches were kept during both passes would answer that directly.  
>   
> If they say can you adapt this to maximize a different aggregate, not white minus black, think about which parts of the re-rooting logic depend on the specific scoring rule versus which stay general.

### Interview Follow up Questions

- How would you handle repeated updates to individual vertex colors, followed by fresh queries after each one?
- How would you also report the actual best group of vertices achieving each answer, not just its score?
- What would change if you needed the best score using at most some given number of vertices, rather than any number?
- How would you adapt this re-rooting technique to maximize a different per vertex value instead of white minus black?

### Pattern Connections

- Re-rooting dynamic programming, a foundational technique whenever an answer needs to be computed independently from every vertex's own perspective in a tree.
- Discarding negative contributions greedily, a recurring idea whenever optional branches can be freely included or excluded to maximize a sum.
- 2 pass tree traversal, a widely applicable pattern combining a gathering phase with a redistribution phase.

> **Complexity Summary**
> 
> The re-rooting with 2 traversal passes approach runs in O(number of vertices) time, using O(number of vertices) space for the downward and final score arrays.

---

## Final Summary

- Pattern: re-rooting tree dynamic programming with 2 traversal passes.
- Core Idea: a vertex's true best score combines its own downward only score with the extra contribution available through its parent's other directions.
- Time: O(number of vertices), from 2 linear passes.
- Space: O(number of vertices), for the downward and final score arrays.
- Most Important Observation: a parent's own total, minus a specific child's contribution, reveals exactly what lies beyond that child through the parent.
- Interview Difficulty: advanced, a rewarding exercise in reusing shared computation across every vertex's own perspective.
- One line memory trick: compute downward only scores first, then redistribute outward using the parent minus child trick.

---

# Practice in the code editor

## Problem

You are given a tree consisting of n vertices. A tree is a connected undirected graph with n - 1 edges. Each vertex v of this tree has a color assigned to it: a_v = 1 if the vertex v is white and a_v = 0 if the vertex v is black.

You have to solve the following problem for each vertex v: what is the maximum difference between the number of white and the number of black vertices you can obtain if you choose some subtree of the given tree that contains the vertex v?

Here a subtree of the tree is any connected subgraph of the given tree (any connected set of vertices together with the edges between them, not necessarily a rooted subtree). More formally, if you choose a subtree that contains cnt_w white vertices and cnt_b black vertices, you have to maximize cnt_w - cnt_b. The chosen subtree must contain v, so the answer for a black vertex can be negative.

Input format: the first line contains an integer n, the number of vertices. The second line contains n integers a_1, a_2, ..., a_n separated by spaces, where a_i is the color of vertex i (1 for white, 0 for black). Each of the next n - 1 lines contains two integers u and v, meaning there is an edge between vertices u and v. The edges form a tree.

Output format: print one line with n integers res_1, res_2, ..., res_n separated by spaces, where res_i is the maximum possible value of cnt_w - cnt_b over all subtrees that contain vertex i.

## Examples

**Example 1**

```
Input:  n = 9, colors = [0,1,1,1,0,0,0,0,1], edges = [[1,2],[1,3],[3,4],[3,5],[2,6],[4,7],[6,8],[5,9]]
Output: 2 2 2 2 2 1 1 0 2
```

For vertex 1 we can take the vertices {1, 2, 3, 4, 5, 9}: white vertices 2, 3, 4, 9 and black vertices 1, 5 give 4 - 2 = 2, and no connected set containing vertex 1 does better. Vertex 6 is black; the set {6, 2, 1, 3, 4} has 3 white and 2 black vertices, value 1. Vertex 8 is a black leaf; the set {8, 6, 2, 1, 3, 4} has 3 white and 3 black vertices, value 0.
**Example 2**

```
Input:  n = 4, colors = [0,0,1,0], edges = [[1,2],[1,3],[1,4]]
Output: 0 -1 1 -1
```

Vertex 3 is white and alone gives 1. Vertex 1 is black, but together with vertex 3 it gives 1 - 1 = 0. Vertices 2 and 4 are black leaves: alone they give -1, and adding vertices 1 and 3 still gives -1, so their answer is -1.

## Constraints

- `2 <= n <= 2 * 10^5`
- `a_i is 0 or 1`
- `1 <= u, v <= n, u != v`
- `The given edges form a tree`

## Hints

<details><summary>Hint 1</summary>

A vertex's best downward only score keeps a child's branch only if it scores positively.

</details>

<details><summary>Hint 2</summary>

The root's true score equals its downward only score, since it has no parent.

</details>

<details><summary>Hint 3</summary>

A child's true score adds the extra positive contribution found by removing its own share from its parent's total.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> colors(n + 1);
    for (int i = 1; i <= n; i++) cin >> colors[i];
    vector<pair<int,int>> edges(n - 1);
    for (auto &[u, v] : edges) cin >> u >> v;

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
        int[] colors = new int[n + 1];
        for (int i = 1; i <= n; i++) colors[i] = sc.nextInt();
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
    colors = [0] + list(map(int, input().split()))
    edges = [tuple(map(int, input().split())) for _ in range(n - 1)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const colors = [0, ...lines[1].split(' ').map(Number)];
const edges = [];
for (let i = 0; i < n - 1; i++) edges.push(lines[2 + i].split(' ').map(Number));

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
9
0 1 1 1 0 0 0 0 1
1 2
1 3
3 4
3 5
2 6
4 7
6 8
5 9
```

Expected output:

```
2 2 2 2 2 1 1 0 2
```

