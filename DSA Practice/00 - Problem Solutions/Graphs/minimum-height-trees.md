# Minimum Height Trees

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: graphs, trees, topological sort, bfs · Category: Graphs

> Brute force to optimized: a BFS from every node to measure each height versus trimming the leaves layer by layer to reach the centre.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-height-trees  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-height-trees

## 1. Problem Statement

**Problem Summary:** Given an unrooted tree, find every node that, when chosen as the root, gives the smallest possible height. There are always one or two such nodes, printed here in ascending order.

| Aspect | Detail |
|---|---|
| Input | The number of nodes n and the n - 1 edges of a tree |
| Output | All roots that give minimum height, in ascending order |
| Key Insight | The answer is the centre of the tree, found by repeatedly removing all current leaves until at most two nodes remain |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Choose a root to minimise the height" | Find the centre of the tree |
| n up to 2 * 10^4 | A BFS from every node is O(n^2), too slow, so aim for O(n) |
| Degree 1 nodes are the farthest points | Peel leaves in layers, a topological sort on an undirected tree |

---

## 3. Understand the Problem

The height from a root is the distance to the farthest node. The farthest node from anything is always an end of some longest path (a diameter) of the tree. So the best root sits in the middle of a diameter: the middle node if the diameter has an even number of edges, or either of the two middle nodes if it has an odd number. Removing all leaves at once shortens every longest path by one edge at each end, so the middle stays put. Keep peeling until one or two nodes remain.

> **Analogy: Peeling an Onion**
> 
> The leaves are the outer skin. Peel off the whole skin at once, and a smaller onion is left with a new skin. Keep peeling, layer by layer, and the last one or two pieces left at the core are the centre of the tree.

---

## 4. Understand with Examples

### Example: n = 4, edges = [[1,0],[1,2],[1,3]]

Leaves 0, 2 and 3 are peeled together, leaving only node 1. Answer [1].

### Example: n = 6, edges = [[3,0],[3,1],[3,2],[3,4],[5,4]]

Leaves 0, 1, 2 and 5 are peeled together. Nodes 3 and 4 remain, joined by one edge. Answer [3,4].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: A tree has either one centre or two adjacent centres, never more.  
>   
> Observation 2: Removing every leaf at once removes the two ends of every longest path, so the middle of the diameter does not move.  
>   
> Observation 3: When at most two nodes remain, they are the centre.

Leaf trimming visits each node and edge once, so the whole answer costs O(n).

---

## 6. Brute Force Solution

Try every node as the root. Run a BFS from it to find the distance to the farthest node, which is the height of that rooted tree. Keep all roots whose height equals the smallest height seen.

**python**

```python
from collections import deque


def find_min_height_trees(n, edges):
    adj = [[] for _ in range(n)]
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)
    heights = []
    for root in range(n):
        dist = [-1] * n
        dist[root] = 0
        q = deque([root])
        while q:
            u = q.popleft()
            for v in adj[u]:
                if dist[v] == -1:
                    dist[v] = dist[u] + 1
                    q.append(v)
        heights.append(max(dist))
    best = min(heights)
    return [u for u in range(n) if heights[u] == best]
```

**java**

```java
import java.util.*;

class Solution {
    public List<Integer> findMinHeightTrees(int n, int[][] edges) {
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
        for (int[] e : edges) {
            adj.get(e[0]).add(e[1]);
            adj.get(e[1]).add(e[0]);
        }
        int[] height = new int[n];
        int best = Integer.MAX_VALUE;
        for (int root = 0; root < n; root++) {
            int[] dist = new int[n];
            Arrays.fill(dist, -1);
            dist[root] = 0;
            ArrayDeque<Integer> q = new ArrayDeque<>();
            q.add(root);
            int far = 0;
            while (!q.isEmpty()) {
                int u = q.poll();
                far = Math.max(far, dist[u]);
                for (int v : adj.get(u)) {
                    if (dist[v] == -1) {
                        dist[v] = dist[u] + 1;
                        q.add(v);
                    }
                }
            }
            height[root] = far;
            best = Math.min(best, far);
        }
        List<Integer> res = new ArrayList<>();
        for (int u = 0; u < n; u++) {
            if (height[u] == best) res.add(u);
        }
        return res;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<int> findMinHeightTrees(int n, vector<vector<int>>& edges) {
        vector<vector<int>> adj(n);
        for (auto& e : edges) {
            adj[e[0]].push_back(e[1]);
            adj[e[1]].push_back(e[0]);
        }
        vector<int> height(n);
        int best = INT_MAX;
        for (int root = 0; root < n; root++) {
            vector<int> dist(n, -1);
            dist[root] = 0;
            queue<int> q;
            q.push(root);
            int far = 0;
            while (!q.empty()) {
                int u = q.front();
                q.pop();
                far = max(far, dist[u]);
                for (int v : adj[u]) {
                    if (dist[v] == -1) {
                        dist[v] = dist[u] + 1;
                        q.push(v);
                    }
                }
            }
            height[root] = far;
            best = min(best, far);
        }
        vector<int> res;
        for (int u = 0; u < n; u++) {
            if (height[u] == best) res.push_back(u);
        }
        return res;
    }
};
```

### Why the code is written this way

- In a tree the BFS distance is the length of the unique path, so the largest distance is exactly the height of the tree rooted there.
- Checking every possible root and keeping the minimum is the definition of the problem.
- Collecting roots in index order gives an ascending answer.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2), one O(n) BFS per root.  
> **Space:** O(n) for the adjacency list, distances and queue.

**Limitation:** with n = 2 * 10^4 that is 4 * 10^8 steps. Most of the work is wasted, since the answer is always the one or two nodes in the middle of the longest path.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Compute the degree of every node and collect all leaves (degree 1). While more than two nodes remain, remove the whole current layer of leaves: subtract their count from the remaining nodes, and for each leaf decrease the degree of its neighbour. A neighbour whose degree drops to 1 becomes a leaf of the next layer. When at most two nodes remain, the current layer is exactly the set of centres. Handle n = 1 and n = 2 up front, where every node is a centre.

Peel leaves layer by layer (a topological sort on the tree) until one or two centres remain, in O(n).

---

## 9. Optimized Solution

### Dry run for n = 6, edges = [[3,0],[3,1],[3,2],[3,4],[5,4]]

| Round | Remaining before | Leaves removed | Degree updates | Next leaves |
|---|---|---|---|---|
| start | 6 | - | deg = [1,1,1,4,2,1] | [0, 1, 2, 5] |
| 1 | 6 | 0, 1, 2, 5 | deg[3]: 4 -> 1, deg[4]: 2 -> 1 | [3, 4] |
| stop | 2 | - | 2 nodes remain, stop peeling | answer [3,4] |

**python**

```python
def find_min_height_trees(n, edges):
    if n <= 2:
        return list(range(n))
    adj = [[] for _ in range(n)]
    deg = [0] * n
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)
        deg[a] += 1
        deg[b] += 1
    leaves = [u for u in range(n) if deg[u] == 1]
    remaining = n
    while remaining > 2:
        remaining -= len(leaves)
        nxt = []
        for u in leaves:
            for v in adj[u]:
                deg[v] -= 1
                if deg[v] == 1:
                    nxt.append(v)
        leaves = nxt
    return sorted(leaves)
```

**java**

```java
import java.util.*;

class Solution {
    public List<Integer> findMinHeightTrees(int n, int[][] edges) {
        List<Integer> res = new ArrayList<>();
        if (n <= 2) {
            for (int i = 0; i < n; i++) res.add(i);
            return res;
        }
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
        int[] deg = new int[n];
        for (int[] e : edges) {
            adj.get(e[0]).add(e[1]);
            adj.get(e[1]).add(e[0]);
            deg[e[0]]++;
            deg[e[1]]++;
        }
        List<Integer> leaves = new ArrayList<>();
        for (int i = 0; i < n; i++) {
            if (deg[i] == 1) leaves.add(i);
        }
        int remaining = n;
        while (remaining > 2) {
            remaining -= leaves.size();
            List<Integer> next = new ArrayList<>();
            for (int u : leaves) {
                for (int v : adj.get(u)) {
                    if (--deg[v] == 1) next.add(v);
                }
            }
            leaves = next;
        }
        Collections.sort(leaves);
        return leaves;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<int> findMinHeightTrees(int n, vector<vector<int>>& edges) {
        if (n <= 2) {
            vector<int> res(n);
            iota(res.begin(), res.end(), 0);
            return res;
        }
        vector<vector<int>> adj(n);
        vector<int> deg(n, 0);
        for (auto& e : edges) {
            adj[e[0]].push_back(e[1]);
            adj[e[1]].push_back(e[0]);
            deg[e[0]]++;
            deg[e[1]]++;
        }
        vector<int> leaves;
        for (int i = 0; i < n; i++) {
            if (deg[i] == 1) leaves.push_back(i);
        }
        int remaining = n;
        while (remaining > 2) {
            remaining -= leaves.size();
            vector<int> next;
            for (int u : leaves) {
                for (int v : adj[u]) {
                    if (--deg[v] == 1) next.push_back(v);
                }
            }
            leaves = next;
        }
        sort(leaves.begin(), leaves.end());
        return leaves;
    }
};
```

### Why This Works

The height from a root r is the distance from r to the farthest node, and the farthest node from any vertex is an end of a diameter. So the best roots are the middle node or the two middle nodes of a diameter. Removing every leaf at once removes both ends of every longest path and nothing in the middle, so the diameter shrinks by exactly two edges while its centre stays the same. When at most two nodes remain they form a path of length 0 or 1, which is its own centre. Each leaf is removed once and each edge lowers a degree at most twice, so the total work is linear.

> **Time and Space Complexity**
> 
> **Time:** O(n), each node is removed once and each edge is processed a constant number of times.  
> **Space:** O(n) for the adjacency list, the degrees and the leaf layers.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| BFS from every node | O(n^2) | O(n) | Correct but too slow at n = 2 * 10^4. |
| Two BFS to find a diameter, then take its middle | O(n) | O(n) | Also optimal, needs path reconstruction. |
| Rerooting DP for each node's height | O(n) | O(n) | Optimal but more code. |
| Leaf trimming (topological peeling) | O(n) | O(n) | Recommended. |

---

## 11. Key Takeaways

The roots of minimum height trees are the centre of the tree, the middle of a longest path. Peeling all leaves layer by layer finds that centre in linear time without measuring any height.

### Common Mistakes

- Forgetting the n = 1 case, where there are no edges and no leaves of degree 1.
- Removing leaves one at a time instead of one full layer at a time, which can stop at a wrong node.
- Stopping when exactly one node remains but not when two remain.
- Expecting more than two answers; a tree has at most two centres.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | The only node, answer [0]. |
| n = 2 | Both nodes, answer [0,1]. |
| A star | The centre node alone. |
| A path with an even number of nodes | The two middle nodes. |
| A path with an odd number of nodes | The single middle node. |

### Interview Tips

Before coding, state that a tree has one or two centres and that they lie in the middle of the diameter. It shows you understand why peeling works rather than just remembering the trick.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"also tell me the minimum height"**, think: count the peeling rounds. With r full rounds the height is r when one centre remains and r + 1 when two remain, which is the same as ceil(diameter / 2).

### Interview Follow-up Questions

- How would you compute the diameter of the tree with two BFS passes?
- How would you return the height of every possible root in O(n) with rerooting?
- What if the graph were a general connected graph instead of a tree?

### Pattern Connections

- Course Schedule II (Kahn style peeling of zero degree nodes).
- Tree Diameter (the longest path whose middle is the answer).
- Sum of Distances in Tree (rerooting a value over every node).

> **Complexity Summary**
> 
> Trying every root costs O(n^2); peeling leaves in layers finds the one or two centres in O(n) time and O(n) space.

---

## 12. Final Summary

- **Pattern:** topological peeling of leaves to the centre.
- **Step 1:** collect all degree 1 nodes.
- **Step 2:** remove each full layer, neighbours that drop to degree 1 form the next layer, stop at two or fewer nodes.
- **Time:** O(n); **Space:** O(n).

---

# Practice in the code editor

## Problem

A tree is an undirected graph in which any two vertices are connected by exactly one path. In other words, any connected graph without simple cycles is a tree.

Given a tree of n nodes labelled from 0 to n - 1, and an array of n - 1 edges where edges[i] = [ai, bi] indicates that there is an undirected edge between the two nodes ai and bi in the tree, you can choose any node of the tree as the root. When you select a node x as the root, the result tree has height h. Among all possible rooted trees, those with minimum height (i.e. min(h)) are called minimum height trees (MHTs).

Return a list of all MHTs' root labels. You can return the answer in any order.

The height of a rooted tree is the number of edges on the longest downward path between the root and a leaf.

On this website the answer must be printed in one fixed order: print the root labels sorted in ascending order. There are always one or two such roots.

Input format: the first line is n. Each of the next n - 1 lines has two integers ai and bi, one edge of the tree. When n is 1 there are no edge lines.

Output format: print the labels of all minimum height tree roots in ascending order on one line, separated by spaces.

## Examples

**Example 1**

```
Input:  n = 4, edges = [[1,0],[1,2],[1,3]]
Output: [1]
```

As shown, the height of the tree is 1 when the root is the node with label 1 which is the only MHT.
**Example 2**

```
Input:  n = 6, edges = [[3,0],[3,1],[3,2],[3,4],[5,4]]
Output: [3,4]
```

Rooting the tree at node 3 or at node 4 gives height 2. Every other root gives height 3 or more, so the minimum height trees are rooted at 3 and 4.

## Constraints

- `1 <= n <= 2 * 10^4`
- `edges.length == n - 1`
- `0 <= ai, bi < n`
- `ai != bi`
- `All the pairs (ai, bi) are distinct.`
- `The given input is guaranteed to be a tree and there will be no repeated edges.`

## Hints

<details><summary>Hint 1</summary>

How many minimum height tree roots can a tree have at most?

</details>

<details><summary>Hint 2</summary>

The best roots are the middle node or the two middle nodes of a longest path in the tree.

</details>

<details><summary>Hint 3</summary>

Peel the tree like an onion: remove all current leaves at once, update the degrees of their neighbours, and repeat until at most two nodes remain. Those nodes are the answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
1 0
1 2
1 3
```

Expected output:

```
1
```
**Test 2**

Input:

```
6
3 0
3 1
3 2
3 4
5 4
```

Expected output:

```
3 4
```

