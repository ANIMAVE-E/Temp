# Vertical Paths

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: trees, dfs-recursion, greedy · Category: Trees

> Partition a rooted tree's nodes into the minimum number of downward paths, using the fact that this minimum always equals the tree's leaf count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1511c-vertical-paths  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1511c-vertical-paths

## Problem Statement

Given a rooted tree of n nodes, described by each node's parent, partition every node into the minimum possible number of vertical paths, where a vertical path is a sequence of nodes in which each next node is a direct child of the one before it. Every node must belong to exactly 1 path, and report the minimum number of paths needed along with 1 valid partition achieving it.

![Splitting every node of a rooted tree into the fewest possible downward, parent-to-child paths is exactly the goal here.](../images/cf-1511c-vertical-paths/1786433309570-519391767.png)

*Splitting every node of a rooted tree into the fewest possible downward, parent-to-child paths is exactly the goal here.*

| Field | Detail |
|---|---|
| Problem Summary | Partition every node of a rooted tree into the minimum number of downward, parent-to-child paths. |
| Input | The number of nodes, followed by each node's parent. |
| Output | The minimum number of paths, followed by each path's length and its sequence of nodes from top to bottom. |
| Constraints | The tree can be large enough that trying every possible way to group nodes into paths directly is far too slow. |
| Requirements | Every node must belong to exactly 1 path, and each path must strictly follow parent to child links downward. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Leaf counting with a single greedy DFS construction, recognizing that every leaf must end its own separate path, which both lower bounds the answer and directly guides how to build it. |
| Difficulty | Beginner |
| Tags | Trees, DFS/Recursion, Greedy |
| Interview Focus | Recognizing that a structural feature of the tree, here its leaves, directly determines the answer to a covering question, then using that same feature to guide a simple constructive algorithm. |

---

## Understand the Problem

Since a vertical path only ever moves from a node down to 1 of its children, a node with no children at all can never have a path continue through it, meaning every leaf of the tree must always be the bottom endpoint of whichever path reaches it. Because no single path can ever pass through more than 1 leaf, the number of paths needed can never be smaller than the total number of leaves in the tree, and this lower bound turns out to always be achievable.

> **A Simple Way to Picture This**
> 
> Picture every leaf of the tree as needing its own personal ribbon running from somewhere above it down to itself, and realize no 1 ribbon could ever reach 2 different leaves at once.

---

## Understand with Examples

### Example: a small tree with 3 leaves

Consider a tree rooted at node 3, with node 3 having children 1 and 4, and node 1 having children 2 and 5. The leaves here are nodes 4, 2, and 5, giving exactly 3 leaves. Building 3 paths, such as 3 down to 1 down to 5, together with 4 alone, and 2 alone, covers every node exactly once using exactly 3 paths, matching the leaf count.

![Every leaf of the tree needs its own dedicated downward path ending there, and the number of leaves exactly determines the minimum number of paths needed.](../images/cf-1511c-vertical-paths/1786433312238-336465695.png)

*Every leaf of the tree needs its own dedicated downward path ending there, and the number of leaves exactly determines the minimum number of paths needed.*

### Example: why continuing through just 1 child matters

At the node with children 1 and 4, only 1 of these 2 children can continue the same path started at node 3, chosen here to be node 1, while the other child, node 4, must begin an entirely new path of its own, since a single path can never split into 2 directions at once.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a vertical path only ever moves downward from a parent to 1 of its children, so it can never branch in 2 directions.  
>   
> Observation 2: a node with no children must always be the final endpoint of whatever path reaches it, since no path can continue past it.  
>   
> Observation 3: since no single path can end at more than 1 leaf, the number of paths needed is always at least the total number of leaves.  
>   
> Observation 4: at every node with several children, exactly 1 of them can continue the current path, while every other child must begin a fresh path of its own.  
>   
> Observation 5: applying this rule throughout the entire tree produces exactly as many paths as there are leaves, matching the lower bound exactly.

![At every node with several children, letting exactly 1 continue the current path while every other child starts a fresh one produces exactly as many paths as there are leaves.](../images/cf-1511c-vertical-paths/1786433314080-306694511.png)

*At every node with several children, letting exactly 1 continue the current path while every other child starts a fresh one produces exactly as many paths as there are leaves.*

This turns the problem into 1 depth first walk through the tree, deciding at each branching point which child continues the current path.

---

## Brute Force Solution

A brute force approach might try every possible way of grouping the tree's nodes into valid downward paths, counting how many paths each grouping uses, and keeping track of the grouping that uses the fewest.

### Step by step algorithm

- Consider every possible way of partitioning the tree's nodes into valid parent to child chains.
- For each such partition, verify that every node belongs to exactly 1 chain and that every chain strictly follows parent to child links.
- Count how many chains this partition uses.
- Compare this count against the smallest count found so far.
- Report the partition achieving the smallest possible count.

![Trying every possible way to group the tree's nodes into paths repeats work that a single guided depth first walk would avoid entirely.](../images/cf-1511c-vertical-paths/1786433316449-753886418.png)

*Trying every possible way to group the tree's nodes into paths repeats work that a single guided depth first walk would avoid entirely.*

**python**

```python
def brute_force(n, children, root):
    best = None
    best_partition = None

    def all_partitions(remaining_nodes):
        # Conceptually enumerate every way to split remaining_nodes
        # into valid parent-to-child chains. Omitted here for brevity,
        # since this grows far too explosively to implement directly.
        pass

    # Try every partition, track the one using the fewest chains.
    return best_partition
```

**java**

```java
static List<List<Integer>> bruteForce(int n, Map<Integer, List<Integer>> children, int root) {
    // Conceptually enumerate every way to split the tree's nodes
    // into valid parent-to-child chains, far too slow to implement
    // directly once the tree grows large.
    return null;
}
```

**cpp**

```cpp
vector<vector<int>> bruteForce(int n, unordered_map<int, vector<int>>& children, int root) {
    // Conceptually enumerate every way to split the tree's nodes
    // into valid parent-to-child chains, far too slow to implement
    // directly once the tree grows large.
    return {};
}
```

### Why the code is written this way

- Every possible partition is considered conceptually, guaranteeing correctness by exhaustive search.
- Verifying each partition's validity matches the problem's own chain definition exactly.
- This approach works correctly only in principle, since the number of possible partitions grows explosively even for modestly sized trees, making it impractical to implement directly.

---

## Analyze the Brute Force

Considering every possible way to partition the tree's nodes into chains means the total number of partitions grows explosively with the tree's size, which becomes utterly impractical well before the given limits are reached, especially since the number of leaves already determines the answer directly, without needing to compare different groupings against each other at all.

> **Time and Space Complexity**
> 
> Time: exponential in the number of nodes, from considering every possible partition.  
> Space: exponential, for tracking candidate partitions.

This motivates directly counting leaves and constructing paths with a single guided depth first walk instead.

---

## Optimize the Solution

Perform a single depth first walk from the root. At every node, continue the current path downward through exactly 1 of its children, and start a brand new path at every other child. A node with no children always ends whatever path currently reaches it.

![A single guided depth first walk, continuing through 1 child and starting fresh paths at every other, replaces comparing different groupings directly.](../images/cf-1511c-vertical-paths/1786433318949-347138574.png)

*A single guided depth first walk, continuing through 1 child and starting fresh paths at every other, replaces comparing different groupings directly.*

- Build the tree's child lists from the given parent information, and identify the root.
- Starting at the root, begin the first path with just the root itself.
- At each node along the current path, if it has children, continue the path through 1 of them, and separately begin an entirely new path at every other child.
- Whenever a node with no children is reached, close off the current path there.
- Repeat this process until every node in the tree has been assigned to exactly 1 path.

---

## Optimized Solution

### Dry run for the earlier 3 leaf tree

Starting at root node 3, its children are 1 and 4. The current path continues through node 1, while node 4 begins a new path by itself. Continuing from node 1, its children are 2 and 5, so the path continues through node 5, while node 2 begins yet another new path by itself. This produces the 3 paths 3 down to 1 down to 5, together with 4 alone, and 2 alone, matching the earlier walkthrough exactly.

### Why This Works

Since every leaf must always be the endpoint of whatever path reaches it, and no single path can ever reach more than 1 leaf, the number of paths can never be smaller than the number of leaves, and always continuing the current path through exactly 1 child while starting fresh paths at every other child guarantees that every leaf becomes the endpoint of exactly 1 path, using precisely as many paths as there are leaves, matching this lower bound exactly and proving the construction optimal.

### Code walkthrough

**python**

```python
def solve(n, parent):
    children = {i: [] for i in range(1, n + 1)}
    root = None
    for i in range(1, n + 1):
        if parent[i] == i:
            root = i
        else:
            children[parent[i]].append(i)

    paths = []

    def dfs(node, current_path):
        current_path.append(node)
        kids = children[node]
        if not kids:
            paths.append(current_path)
            return
        dfs(kids[0], current_path)
        for other_child in kids[1:]:
            dfs(other_child, [])

    dfs(root, [])
    return paths
```

**java**

```java
static Map<Integer, List<Integer>> children;
static List<List<Integer>> paths;

static void dfs(int node, List<Integer> currentPath) {
    currentPath.add(node);
    List<Integer> kids = children.get(node);
    if (kids.isEmpty()) {
        paths.add(currentPath);
        return;
    }
    dfs(kids.get(0), currentPath);
    for (int i = 1; i < kids.size(); i++) {
        dfs(kids.get(i), new ArrayList<>());
    }
}

static List<List<Integer>> solve(int n, int[] parent) {
    children = new HashMap<>();
    int root = -1;
    for (int i = 1; i <= n; i++) children.put(i, new ArrayList<>());
    for (int i = 1; i <= n; i++) {
        if (parent[i] == i) root = i;
        else children.get(parent[i]).add(i);
    }
    paths = new ArrayList<>();
    dfs(root, new ArrayList<>());
    return paths;
}
```

**cpp**

```cpp
vector<vector<int>> children_;
vector<vector<int>> paths_;

void dfs(int node, vector<int> currentPath) {
    currentPath.push_back(node);
    if (children_[node].empty()) {
        paths_.push_back(currentPath);
        return;
    }
    dfs(children_[node][0], currentPath);
    for (int i = 1; i < (int)children_[node].size(); i++) {
        dfs(children_[node][i], {});
    }
}

vector<vector<int>> solve(int n, vector<int>& parent) {
    children_.assign(n + 1, {});
    int root = -1;
    for (int i = 1; i <= n; i++) {
        if (parent[i] == i) root = i;
        else children_[parent[i]].push_back(i);
    }
    paths_.clear();
    dfs(root, {});
    return paths_;
}
```

---

## Further Optimization (If Possible)

Since every node is visited exactly once during the depth first walk, and each node is appended to exactly 1 path, this approach already runs in time proportional to the number of nodes, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every node must be visited at least once to determine which path it belongs to, so no approach can do better than 1 full pass over the tree.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (every possible partition) | Exponential in the number of nodes | Exponential, for tracking candidate partitions | Correct only in principle, utterly infeasible to implement directly. |
| Guided depth first walk | O(number of nodes) | O(number of nodes), for storing the resulting paths | The expected and correct approach, matching the leaf count lower bound exactly. |

---

## Key Takeaways

The core idea is that a structural feature of the tree, here the count of its leaves, both lower bounds the answer to a covering question and directly guides a simple constructive algorithm achieving that bound exactly.

### Common Mistakes

- Trying to continue the current path through more than 1 child at once, which is never possible for a single downward path.
- Forgetting to start a brand new path at every child other than the 1 chosen to continue the current path.
- Using plain recursion on an extremely deep, unbalanced tree without considering the risk of exceeding a call stack limit.
- Miscounting leaves by forgetting that a node with no children is always a leaf, regardless of how many other properties it has.

### Edge Cases

| Case | Detail |
|---|---|
| A single node with no children at all | Correctly results in exactly 1 path containing just that node. |
| A tree that is just a single long chain | Correctly results in exactly 1 path covering every node, since there is only 1 leaf. |
| A star shaped tree with 1 root and many direct children | Correctly results in as many paths as there are children, since every child is its own leaf. |
| A very deep, unbalanced tree | Correctly handled by the algorithm's logic, though an iterative implementation may be needed to avoid deep recursion in practice. |

### Interview Tips

This problem rewards recognizing that a covering question over a tree often reduces to counting a simple structural feature, here its leaves, and using that same feature to guide construction. Clearly explaining why no single downward path can ever reach more than 1 leaf demonstrates a solid grasp of the lower bound argument underlying the entire solution.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if paths were allowed to move upward as well as downward, think about how the leaf counting argument would need to be rebuilt entirely around a different structural feature.  
>   
> If they say what if you needed the maximum number of paths instead of the minimum, think about how splitting every single edge into its own path would trivially achieve that instead.  
>   
> If they say can you solve this iteratively to avoid deep recursion, think about how an explicit stack could replace the recursive depth first walk safely.

### Interview Follow up Questions

- How would you convert this recursive depth first walk into an iterative 1 using an explicit stack?
- How would this approach change if paths were allowed to move both upward and downward through the tree?
- What would change if you instead needed to maximize the number of paths rather than minimize it?
- How would you adapt this approach if some nodes were pre-marked as required path endpoints?

### Pattern Connections

- Leaf counting as a structural lower bound, a recurring technique whenever a tree covering question depends on how many terminal nodes exist.
- Greedy depth first construction, a widely applicable strategy whenever a simple local rule at each node provably achieves a known optimal bound.
- Path cover problems, a broader family of questions across trees and graphs asking for the minimum number of paths needed to cover every node or edge.

> **Complexity Summary**
> 
> The guided depth first walk approach runs in O(number of nodes) time, using O(number of nodes) space for storing the resulting paths.

---

## Final Summary

- Pattern: leaf counting combined with a single guided depth first construction.
- Core Idea: the minimum number of downward paths needed always equals the number of leaves in the tree.
- Time: O(number of nodes), from 1 depth first walk.
- Space: O(number of nodes), for storing the resulting paths.
- Most Important Observation: no single downward path can ever reach more than 1 leaf, since a leaf always ends whatever path reaches it.
- Interview Difficulty: beginner, a clean introduction to structural lower bounds paired with greedy tree construction.
- One line memory trick: continue through 1 child at every branch, start fresh paths at every other child.

---

# Practice in the code editor

## Problem

You are given a rooted tree consisting of n vertices numbered from 1 to n. Any vertex can be the root of the tree.

A tree is a connected undirected graph without cycles. A rooted tree is a tree with one selected vertex, called the root.

The tree is given by an array of parents p of n numbers: p_i is the parent of vertex i. The parent of a vertex u is the next vertex on the shortest path from u to the root. For example, on the simple path from 5 to 3 (the root), the next vertex is 1, so the parent of 5 is 1. The root has no parent, so for it p_i = i (the root is the only vertex with p_i = i).

Find a set of paths such that:
- each vertex belongs to exactly one path, and each path contains one or more vertices;
- in each path every next vertex is a child of the current vertex (paths always lead down, from parent to child);
- the number of paths is minimal.

For example, if n = 5 and p = [3, 1, 3, 3, 1], the tree can be divided into three paths: 3 -> 1 -> 5 (3 vertices), 4 (1 vertex) and 2 (1 vertex).

The minimum number of paths always equals the number of leaves (vertices with no children). Codeforces accepts any optimal set of paths in any order, but this judge expects one specific answer, built like this: go through the leaves from the largest vertex number to the smallest. From each leaf walk up towards the root, collecting vertices, and stop after the root or before a vertex already used by an earlier path. The collected vertices, read from top to bottom, form one path. Print the paths in the order they were created.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains n, and the second contains n integers p_1, p_2, ..., p_n.

Output format: For each test case first print m, the minimum number of paths. Then for each path print two lines: the number of vertices in the path, and then the vertices of the path from top to bottom separated by spaces.

## Examples

**Example 1**

```
Input:  t = 1, n = 5, p = [3,1,3,3,1]
Output: 3
3
3 1 5
1
4
1
2
```

Vertex 3 is the root. Its children are 1 and 4, and the children of 1 are 2 and 5, so the leaves are 2, 4 and 5 and m = 3. Leaf 5 walks up 5, 1, 3, giving the path 3 1 5. Leaf 4 walks up to 3, which is used, giving the path 4. Leaf 2 walks up to 1, which is used, giving the path 2.
**Example 2**

```
Input:  t = 1, n = 1, p = [1]
Output: 1
1
1
```

The single vertex is the root and also the only leaf, so there is one path containing just vertex 1.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `1 <= p_i <= n`
- `p describes a rooted tree: exactly one i has p_i = i`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

A node with no children must always be the endpoint of whatever path reaches it.

</details>

<details><summary>Hint 2</summary>

No single downward path can ever reach more than 1 leaf, so the answer is at least the leaf count.

</details>

<details><summary>Hint 3</summary>

At every branching node, continue through 1 child and start fresh paths at every other child.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> p(n + 1);
    for (int i = 1; i <= n; i++) cin >> p[i];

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
        int[] p = new int[n + 1];
        for (int i = 1; i <= n; i++) p[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    p = [0] + list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const p = [0, ...lines[1].split(' ').map(Number)];

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
1
5
3 1 3 3 1
```

Expected output:

```
3
3
3 1 5
1
4
1
2
```

