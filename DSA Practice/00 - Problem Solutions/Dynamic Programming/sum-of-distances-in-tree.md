# Sum of Distances in Tree

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: trees, dfs, dynamic programming, rerooting · Category: Dynamic Programming

> Brute force to optimized: a BFS from every node versus two passes that reroot the answer from each parent to its children.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sum-of-distances-in-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/sum-of-distances-in-tree

## 1. Problem Statement

**Problem Summary:** An undirected tree has n nodes labeled 0 to n - 1. For every node i, return the sum of its distances (numbers of edges) to all other nodes, as an array of length n.

| Aspect | Detail |
|---|---|
| Input | The number of nodes n and the n - 1 edges of a tree |
| Output | An array answer where answer[i] is the sum of distances from node i to every other node |
| Key Insight | Moving the root from a parent p to a child c brings count[c] nodes one step closer and pushes the other n - count[c] nodes one step farther |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "For every node" on a tree with n up to 3 * 10^4 | One answer per node in O(n) total means rerooting DP |
| Sum of distances to all nodes | Subtree sizes and subtree distance sums |
| Neighbouring nodes have almost the same answer | Derive answer[child] from answer[parent] in O(1) |

---

## 3. Understand the Problem

For one fixed node the sum of distances is easy: run a BFS from it and add up the distances it finds. Doing that for every node costs O(n) each, so O(n^2) overall, which is about 9 * 10^8 steps when n = 3 * 10^4. The trick is that neighbouring nodes have closely related answers. If we know answer[p] and step across an edge to a neighbour c, every node on c's side of that edge becomes one step closer and every node on p's side becomes one step farther. So all we need is the number of nodes on each side of every edge.

> **Analogy: Moving the Meeting Point**
> 
> Friends live in cabins along forest trails and meet at one cabin. The total walking of the group is the answer for that cabin. If the meeting moves one trail segment toward some of the friends, each of them walks one segment less and everyone else walks one segment more. Nobody recomputes their whole route; you only count who lives on each side of that trail segment.

---

## 4. Understand with Examples

### Example: n = 6, edges = [[0,1],[0,2],[2,3],[2,4],[2,5]]

From node 0 the distances are 1, 1, 2, 2, 2, giving 8. Moving to node 2, the four nodes {2, 3, 4, 5} get one step closer and the two nodes {0, 1} get one step farther, so answer[2] = 8 - 4 + 2 = 6. Moving on to node 3, one node gets closer and five get farther: 6 - 1 + 5 = 10.

### Example: n = 2, edges = [[1,0]]

Each node is one edge away from the other, so the answer is [1,1].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: If the tree is rooted at node 0, answer[0] is the sum of the depths of all nodes, which one traversal can compute.  
>   
> Observation 2: For an edge between parent p and child c, the subtree of c holds count[c] nodes and the rest of the tree holds n - count[c] nodes.  
>   
> Observation 3: Moving from p to c makes every node in the subtree of c one step closer and every other node one step farther, so answer[c] = answer[p] - count[c] + (n - count[c]).  
>   
> Observation 4: Subtree sizes need children before parents (bottom up); the rerooting formula needs parents before children (top down).

So two traversals are enough: one bottom up pass for subtree sizes and answer[0], and one top down pass that carries the answer from every parent to its children.

---

## 6. Brute Force Solution

Build an adjacency list. For every node, run a BFS that records the distance to every other node and add those distances up. That sum is answer[start].

**python**

```python
from collections import deque


def sum_of_distances_in_tree(n, edges):
    adj = [[] for _ in range(n)]
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)
    answer = [0] * n
    for start in range(n):
        dist = [-1] * n
        dist[start] = 0
        queue = deque([start])
        while queue:
            u = queue.popleft()
            for v in adj[u]:
                if dist[v] == -1:
                    dist[v] = dist[u] + 1
                    queue.append(v)
        answer[start] = sum(dist)
    return answer
```

**java**

```java
import java.util.*;

class Solution {
    public int[] sumOfDistancesInTree(int n, int[][] edges) {
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
        for (int[] e : edges) {
            adj.get(e[0]).add(e[1]);
            adj.get(e[1]).add(e[0]);
        }
        int[] answer = new int[n];
        for (int start = 0; start < n; start++) {
            int[] dist = new int[n];
            Arrays.fill(dist, -1);
            dist[start] = 0;
            ArrayDeque<Integer> queue = new ArrayDeque<>();
            queue.add(start);
            int total = 0;
            while (!queue.isEmpty()) {
                int u = queue.poll();
                total += dist[u];
                for (int v : adj.get(u)) {
                    if (dist[v] == -1) {
                        dist[v] = dist[u] + 1;
                        queue.add(v);
                    }
                }
            }
            answer[start] = total;
        }
        return answer;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<int> sumOfDistancesInTree(int n, vector<vector<int>>& edges) {
        vector<vector<int>> adj(n);
        for (auto& e : edges) {
            adj[e[0]].push_back(e[1]);
            adj[e[1]].push_back(e[0]);
        }
        vector<int> answer(n, 0);
        for (int start = 0; start < n; start++) {
            vector<int> dist(n, -1);
            dist[start] = 0;
            queue<int> q;
            q.push(start);
            int total = 0;
            while (!q.empty()) {
                int u = q.front();
                q.pop();
                total += dist[u];
                for (int v : adj[u]) {
                    if (dist[v] == -1) {
                        dist[v] = dist[u] + 1;
                        q.push(v);
                    }
                }
            }
            answer[start] = total;
        }
        return answer;
    }
};
```

### Why the code is written this way

- In a tree the path between two nodes is unique, so the BFS distance is exactly the distance the problem asks for.
- Adding up the distances of one BFS gives answer[start] directly.
- Repeating the BFS for all n starting nodes fills the whole array, but it redoes almost the same work n times.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2), one O(n) BFS for each of the n nodes.  
> **Space:** O(n) for the adjacency list, the distance array and the queue.

**Limitation:** for n = 3 * 10^4 this is about 9 * 10^8 steps, far too slow. Every BFS throws away what it learned, even though the answers of two neighbouring nodes differ by a simple amount.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Root the tree at node 0 and record a BFS order with the parent of every node. Walking that order backwards visits children before parents, so we can compute count[u], the number of nodes in the subtree of u, and sub[u], the sum of distances from u to the nodes of its own subtree: sub[u] is the sum over children c of sub[c] + count[c], because every node under c is one step farther from u than from c. Then answer[0] = sub[0]. Walking the BFS order forwards visits parents before children. For a child c of p, the count[c] nodes of its subtree are one step closer to c than to p, and the other n - count[c] nodes are one step farther, so answer[c] = answer[p] - count[c] + (n - count[c]). Using the BFS order instead of recursion also avoids a stack overflow on a long path of 3 * 10^4 nodes.

Two linear passes replace n separate BFS runs: one bottom up for subtree sizes and answer[0], one top down that reroots the answer across every edge.

---

## 9. Optimized Solution

### Dry run for n = 6, edges = [[0,1],[0,2],[2,3],[2,4],[2,5]]

| Node | Parent | count (subtree size) | sub (distances inside subtree) | answer |
|---|---|---|---|---|
| 0 | none | 6 | (0 + 1) + (3 + 4) = 8 | sub[0] = 8 |
| 1 | 0 | 1 | 0 | 8 - 1 + 5 = 12 |
| 2 | 0 | 4 | 3 x (0 + 1) = 3 | 8 - 4 + 2 = 6 |
| 3 | 2 | 1 | 0 | 6 - 1 + 5 = 10 |
| 4 | 2 | 1 | 0 | 6 - 1 + 5 = 10 |
| 5 | 2 | 1 | 0 | 6 - 1 + 5 = 10 |

**python**

```python
def sum_of_distances_in_tree(n, edges):
    adj = [[] for _ in range(n)]
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)
    parent = [-1] * n
    seen = [False] * n
    seen[0] = True
    order = [0]
    head = 0
    while head < len(order):
        u = order[head]
        head += 1
        for v in adj[u]:
            if not seen[v]:
                seen[v] = True
                parent[v] = u
                order.append(v)
    count = [1] * n
    sub = [0] * n
    for i in range(n - 1, 0, -1):
        u = order[i]
        count[parent[u]] += count[u]
        sub[parent[u]] += sub[u] + count[u]
    answer = [0] * n
    answer[0] = sub[0]
    for i in range(1, n):
        u = order[i]
        answer[u] = answer[parent[u]] - count[u] + (n - count[u])
    return answer
```

**java**

```java
import java.util.*;

class Solution {
    public int[] sumOfDistancesInTree(int n, int[][] edges) {
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
        for (int[] e : edges) {
            adj.get(e[0]).add(e[1]);
            adj.get(e[1]).add(e[0]);
        }
        int[] parent = new int[n];
        int[] order = new int[n];
        boolean[] seen = new boolean[n];
        Arrays.fill(parent, -1);
        seen[0] = true;
        int head = 0, tail = 0;
        order[tail++] = 0;
        while (head < tail) {
            int u = order[head++];
            for (int v : adj.get(u)) {
                if (!seen[v]) {
                    seen[v] = true;
                    parent[v] = u;
                    order[tail++] = v;
                }
            }
        }
        int[] count = new int[n];
        int[] sub = new int[n];
        Arrays.fill(count, 1);
        for (int i = n - 1; i > 0; i--) {
            int u = order[i];
            count[parent[u]] += count[u];
            sub[parent[u]] += sub[u] + count[u];
        }
        int[] answer = new int[n];
        answer[0] = sub[0];
        for (int i = 1; i < n; i++) {
            int u = order[i];
            answer[u] = answer[parent[u]] - count[u] + (n - count[u]);
        }
        return answer;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    vector<int> sumOfDistancesInTree(int n, vector<vector<int>>& edges) {
        vector<vector<int>> adj(n);
        for (auto& e : edges) {
            adj[e[0]].push_back(e[1]);
            adj[e[1]].push_back(e[0]);
        }
        vector<int> parent(n, -1), order;
        vector<bool> seen(n, false);
        order.reserve(n);
        order.push_back(0);
        seen[0] = true;
        for (int head = 0; head < (int)order.size(); head++) {
            int u = order[head];
            for (int v : adj[u]) {
                if (!seen[v]) {
                    seen[v] = true;
                    parent[v] = u;
                    order.push_back(v);
                }
            }
        }
        vector<int> count(n, 1), sub(n, 0), answer(n, 0);
        for (int i = n - 1; i > 0; i--) {
            int u = order[i];
            count[parent[u]] += count[u];
            sub[parent[u]] += sub[u] + count[u];
        }
        answer[0] = sub[0];
        for (int i = 1; i < n; i++) {
            int u = order[i];
            answer[u] = answer[parent[u]] - count[u] + (n - count[u]);
        }
        return answer;
    }
};
```

### Why This Works

With the tree rooted at node 0, sub[0] adds up the depth of every node, which is exactly answer[0]. For an edge from p to its child c, the path from c to any node x inside the subtree of c is one edge shorter than the path from p to x, and the path from c to any other node passes through p and is one edge longer. Summing over all nodes gives answer[c] = answer[p] - count[c] + (n - count[c]). The reverse BFS order guarantees that all children are finished before a parent adds them up, and the forward BFS order guarantees answer[p] is ready before any child uses it.

> **Time and Space Complexity**
> 
> **Time:** O(n). The BFS and both passes touch every node and every edge a constant number of times.  
> **Space:** O(n) for the adjacency list and the order, parent, count, sub and answer arrays.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| BFS from every node | O(n^2) | O(n) | Say it first to show you understand the definition, then improve it. |
| Rerooting with subtree sizes | O(n) | O(n) | Recommended: the standard answer for this problem. |

---

## 11. Key Takeaways

Rerooting is the go to idea when a tree problem asks for an answer at every node. Compute the answer for one root with a bottom up pass, work out how the answer changes when the root moves across one edge, and push it down to every child in O(1).

### Common Mistakes

- Treating the edges as directed from ai to bi; they can come in either order, so build an undirected adjacency list and track parents.
- Using recursion in Python on a path of 3 * 10^4 nodes and hitting the recursion limit.
- Writing the move as answer[p] - count[c] + count[c]; the nodes that get farther number n - count[c].
- Computing a child's answer before its parent's answer is final.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | [0] |
| n = 2 | [1,1] |
| A path of n nodes | Each end has the largest sum, n(n - 1) / 2, which still fits in a 32 bit int for n = 3 * 10^4. |
| A star with n nodes | The centre has n - 1 and every leaf has 1 + 2(n - 2). |

### Interview Tips

Draw one edge, shade the child's subtree and say out loud which nodes get closer and which get farther when the root crosses the edge. The formula answer[c] = answer[p] + n - 2 * count[c] then falls out naturally, which convinces an interviewer far more than a memorised line.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"compute it for every node as the root"**, think: rerooting DP, one bottom up pass for a fixed root and one top down pass that adjusts the answer across each edge.

### Interview Follow-up Questions

- How would the formula change if every edge had a positive weight w? (answer[c] = answer[p] + w * (n - 2 * count[c]).)
- How would you find the node with the smallest sum of distances without computing every answer?
- How would you sum the distances from each node only to the nodes of one colour?

### Pattern Connections

- Minimum Height Trees (finding the centre of a tree).
- Count Nodes With the Highest Score (subtree sizes on both sides of an edge).
- Minimum Edge Reversals So Every Node Is Reachable (rerooting an answer across each edge).

> **Complexity Summary**
> 
> A BFS from every node costs O(n^2) time; rerooting with subtree sizes needs only two passes, O(n) time and O(n) space.

---

## 12. Final Summary

- **Pattern:** rerooting DP on a tree.
- **Pass 1:** bottom up count[u] and sub[u]; answer[0] = sub[0].
- **Pass 2:** answer[c] = answer[p] - count[c] + (n - count[c]).
- **Time:** O(n); **Space:** O(n).

---

# Practice in the code editor

## Problem

There is an undirected connected tree with n nodes labeled from 0 to n - 1 and n - 1 edges.

You are given the integer n and the array edges where edges[i] = [ai, bi] indicates that there is an edge between nodes ai and bi in the tree.

Return an array answer of length n where answer[i] is the sum of the distances between the ith node in the tree and all other nodes.

The distance between two nodes is the number of edges on the unique path that connects them. The edges are undirected, so an edge [ai, bi] can be walked in both directions, and the pair may be given in either order.

Input format: the first line is n. Each of the next n - 1 lines has two integers ai and bi, one edge of the tree. When n is 1 there are no edge lines.

Output format: print the n values answer[0], answer[1], ..., answer[n - 1] on one line separated by spaces.

## Examples

**Example 1**

```
Input:  n = 6, edges = [[0,1],[0,2],[2,3],[2,4],[2,5]]
Output: [8,12,6,10,10,10]
```

Node 0 is joined to nodes 1 and 2, and node 2 is joined to nodes 3, 4 and 5. We can see that dist(0,1) + dist(0,2) + dist(0,3) + dist(0,4) + dist(0,5) equals 1 + 1 + 2 + 2 + 2 = 8. Hence, answer[0] = 8, and so on.
**Example 2**

```
Input:  n = 1, edges = []
Output: [0]
```

There is only one node, so there are no other nodes and the sum is 0.
**Example 3**

```
Input:  n = 2, edges = [[1,0]]
Output: [1,1]
```

Each node is exactly one edge away from the other node.

## Constraints

- `1 <= n <= 3 * 10^4`
- `edges.length == n - 1`
- `edges[i].length == 2`
- `0 <= ai, bi < n`
- `ai != bi`
- `The given input represents a valid tree.`

## Hints

<details><summary>Hint 1</summary>

A BFS from every node works but costs O(n^2). Think about how the answer changes when you move from a node to one of its neighbours.

</details>

<details><summary>Hint 2</summary>

Root the tree at node 0. With one traversal compute count[u], the size of the subtree of u, and the sum of distances from node 0 to every node.

</details>

<details><summary>Hint 3</summary>

When you move from a parent p to its child c, the count[c] nodes in the subtree of c get one step closer and the other n - count[c] nodes get one step farther, so answer[c] = answer[p] - count[c] + (n - count[c]).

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
6
0 1
0 2
2 3
2 4
2 5
```

Expected output:

```
8 12 6 10 10 10
```
**Test 2**

Input:

```
1
```

Expected output:

```
0
```
**Test 3**

Input:

```
2
1 0
```

Expected output:

```
1 1
```

