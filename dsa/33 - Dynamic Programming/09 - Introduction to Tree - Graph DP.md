# Introduction to Tree / Graph DP

*Dynamic Programming › Tree / Graph DP*

Source: https://algorithmxlr8.io/dsa-topic/dp-tree-graph

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/dp-tree-graph-b0a17f56999cf6b63205.mp4)

[![Video lesson](images/dp-tree-graph/video-poster.webp)](https://media.algorithmxlr8.io/dsa/dp-tree-graph-b0a17f56999cf6b63205.mp4)

## Introduction

**Tree and graph DP** is dynamic programming where the subproblems live on the nodes of a tree or a graph. You already know array DP. There you fill `dp[i]` from smaller indices. Here you fill `dp[node]` from the nodes it depends on.

Think of a company with a manager at the top. Each manager asks the team below for a short report and then sends one summary upward. Nobody reads the whole company again. The boss at the top gets the final answer from a handful of summaries.

Interviews love this topic. Tree diameter, house robber on a tree and the longest path in a DAG all use it. So do the sum of distances for every node and bitmask tours. Each looks hard at first, yet each becomes one clean pass once you see the subproblem on a node.

By the end of this doc you will be able to solve tree DP, rerooting, DAG DP and bitmask DP problems by hand and in code.

![A tree with root 1, children 2 and 3, and leaves 4 and 5 under node 2. Leaves are solved first and the root last](images/dp-tree-graph/01-overview-09f15c7e.png)

*In tree DP the leaves solve first and each answer moves up to the root.*

## 1. The Problem It Solves

Here is the first problem we will use. A tree has 5 nodes and the edges (1, 2), (1, 3), (2, 4) and (2, 5). Find its **diameter**. The diameter is the number of edges on the longest path between any two nodes.

A **tree** is a connected graph with no cycles. Between any two nodes there is exactly one path. A **leaf** is a node at the bottom with nothing below it. Here 3, 4 and 5 are leaves.

### The Naive Way

Start a BFS from every node. Each BFS finds the farthest node from its start. The biggest of those distances is the diameter.

| Start | Farthest node | Distance |
|---|---|---|
| 1 | 4 or 5 | 2 |
| 2 | 3 | 2 |
| 3 | 4 or 5 | **3** |
| 4 | 3 | **3** |
| 5 | 3 | **3** |

The answer is **3**, for example the path 4 → 2 → 1 → 3. It works, but each BFS visits all 5 nodes. That is 5 × 5 = 25 node visits for a tiny tree.

### Why the Naive Way Is Slow

With n nodes we run n searches and each one costs O(n). That is **O(n²)** in total. For n = 100,000 it means about 10 billion steps.

The searches repeat the same work. The longest path going down from node 2 is found again in almost every BFS. Tree DP finds it once, stores it and reuses it.

## 2. The Core Idea

Pick one node as the **root**, here node 1. Now every other node has a parent above it and children below it. A node together with everything below it is its **subtree**.

The best answer inside a subtree depends only on the answers of its children. So we solve the children first, then combine their results at the parent. Each node is solved exactly once.

For the diameter each node needs one number from each child. We call it `down`. `down[u]` is the number of edges on the longest path that starts at u and goes only downward. A leaf has `down = 0`.

![Node 2 gets 1 from child 4 and 1 from child 5. It returns down 1 to its parent and records a path of 1 + 1 = 2 through itself](images/dp-tree-graph/02-core-idea-8cbf69c4.png)

*Node 2 uses its children to make two values: one for the parent and one for the answer.*

Look at node 2. Going down to child 4 costs one edge plus `down[4]`, so 1 + 0 = 1. The same holds for child 5. Node 2 now builds two different things.

- **Return to the parent**: the single best branch, `down[2] = max(1, 1) = 1`. A path that goes up to the parent can use only one branch.
- **Record in the global answer**: the two best branches joined at node 2, 1 + 1 = 2. This path bends at node 2 and cannot be extended upward.

> 💡 **Solve every child first, then combine their answers at the parent.** Each node returns one value upward and may update one global answer.

Why is this correct? Every path in a tree has exactly one highest node. At that node the path either bends into two branches or simply ends. When we visit that node we see all the branches below it. So every path is checked at its highest node and the best one cannot be missed.

## 3. How Tree DP Works

Every tree DP problem follows the same plan. Learn it once and you can apply it to diameter, path sums, house robber and many more.

### Root the Tree

If the input is a list of edges, store it as an **adjacency list**. That is a list of neighbours for every node. Each edge goes into both lists. Then choose a root, usually node 1 or node 0.

In an undirected list the parent also appears as a neighbour. So the DFS carries a `parent` argument and skips that neighbour. Without it the recursion walks back up and never stops.

### Visit Children Before the Parent

A node can only be solved after all its children. A DFS that handles the node after its recursive calls return gives exactly this order. It is called **post order**.

![Post order on the tree. Node 4 is visited first and node 5 second. Then come node 2 third, node 3 fourth and the root 1 fifth](images/dp-tree-graph/03-postorder-d56cd88f.png)

*Post order: 4, 5, 2, 3 and finally the root 1.*

Leaves 4 and 5 finish first because they have no children. They are the **base cases**. Node 2 comes next, then leaf 3, and the root 1 is last.

### Where the DP Table Lives

In array DP the table is `dp[i]`. In tree DP it is one value per node. You can keep it in an array like `down[node]` or simply return it from the recursive call. Both store each subproblem once.

### The General Template

- Base case: a leaf returns its simplest value, often 0.
- Recursive step: call the DFS on every child except the parent and collect their results.
- Combine: build the node's own result from the child results.
- Update the global answer if the best path may bend at this node.
- Return to the parent the value the parent needs.

> **Note:** Ask two questions before you code. What does a node need from each child? What does it give back to its parent? Write both in one sentence each and the code follows.

## 4. Step by Step Example

Let us find the diameter of the tree with edges (1, 2), (1, 3), (2, 4) and (2, 5) and root 1. For each node we keep `best1` and `best2`, the two longest branches going down. Then `down = best1` and the path through the node is `best1 + best2`. A branch to child c is worth 1 + `down[c]`.

### Solve the Leaves 4 and 5

Node 4 has no children. So `best1 = best2 = 0` and `down[4] = 0`. The path through 4 is 0, so `diameter = 0`. Node 5 is the same.

### Combine at Node 2

The branch to 4 is 1 + 0 = 1 and the branch to 5 is 1 + 0 = 1. So `best1 = 1` and `best2 = 1`. The path through 2 is 1 + 1 = 2 and `diameter` becomes 2. Node 2 returns `down[2] = 1`.

![Leaves 4 and 5 are done with down 0. Node 2 has down 1 and the path through it is 2, so diameter is 2. Nodes 1 and 3 come later](images/dp-tree-graph/04-diameter-node2-0eb96c32.png)

*After node 2 the best path so far is 4 → 2 → 5 with 2 edges.*

### Solve the Leaf 3

Node 3 is a leaf, so `down[3] = 0`. The path through it is 0 and `diameter` stays 2.

### Combine at the Root

The branch to 2 is 1 + 1 = 2 and the branch to 3 is 1 + 0 = 1. So `best1 = 2` and `best2 = 1`. The path through 1 is 2 + 1 = 3, which beats 2. So `diameter` becomes 3.

![Final tree. Nodes 4, 2, 1 and 3 form the longest path with 3 edges. Node 5 is not on it](images/dp-tree-graph/05-diameter-answer-ae636d11.png)

*The diameter is 3: the path 4 → 2 → 1 → 3 bends at the root.*

| Visit | Node | Branches | best1, best2 | down | Through node | diameter |
|---|---|---|---|---|---|---|
| 1 | 4 | none | 0, 0 | 0 | 0 | 0 |
| 2 | 5 | none | 0, 0 | 0 | 0 | 0 |
| 3 | 2 | to 4: 1, to 5: 1 | 1, 1 | 1 | 2 | 2 |
| 4 | 3 | none | 0, 0 | 0 | 0 | 2 |
| 5 | 1 | to 2: 2, to 3: 1 | 2, 1 | 2 | 3 | **3** |

The answer is **3**, the same as the naive way. This time every node was visited once, so 5 visits instead of 25.

> **Note:** In a binary tree the two branches are simply left and right. So the path through a node is `left + right` and the node returns `1 + max(left, right)` when a missing child counts as 0. That is the same rule with exactly two children.

## 5. Rerooting Technique

Normal tree DP gives the answer for one root. Some problems want an answer for **every** node as if that node were the root. Running the full DP from every node costs O(n) each, so O(n²) in total. **Rerooting** gets all n answers in O(n).

The example problem: for every node, find the sum of its distances to all other nodes. The tree has 4 nodes and the edges (1, 2), (1, 3) and (2, 4).

| Node | Distances to the others | Sum |
|---|---|---|
| 1 | to 2: 1, to 3: 1, to 4: 2 | 4 |
| 2 | to 1: 1, to 3: 2, to 4: 1 | 4 |
| 3 | to 1: 1, to 2: 2, to 4: 3 | 6 |
| 4 | to 2: 1, to 1: 2, to 3: 3 | 6 |

### Pass One Goes Bottom Up

Root the tree at 1 and run a post order DFS. For each node u we compute two values. `size[u]` is the number of nodes in u's subtree. `sub[u]` is the sum of distances from u to every node in its subtree.

A child c gives `size[c]` nodes to u. Each of them is one edge farther from u than from c. So c adds `sub[c] + size[c]` to `sub[u]`.

![Tree rooted at 1. Node 4 and node 3 have size 1 and sub 0. Node 2 has size 2 and sub 1. Node 1 has size 4 and sub 4](images/dp-tree-graph/06-reroot-pass1-b42a8d17.png)

*Pass one: sizes and subtree distance sums. sub[1] is the full answer for the root.*

Leaves 4 and 3 get size 1 and sub 0. Node 2 gets size 1 + 1 = 2 and sub 0 + 1 = 1. Node 1 gets size 1 + 2 + 1 = 4 and sub (1 + 2) + (0 + 1) = 4. The root's subtree is the whole tree, so `ans[1] = sub[1] = 4`.

### Pass Two Goes Top Down

Now move the root from a parent p to its child c. Only the edge between p and c changes direction. Every distance changes by exactly one.

- The `size[c]` nodes in c's subtree each get **1 closer**, so subtract `size[c]`.
- The other `n − size[c]` nodes each get **1 farther**, so add `n − size[c]`.

![Tree redrawn with 2 as the new root. Nodes 2 and 4 get closer and nodes 1 and 3 get farther, so ans of 2 is 4 minus 2 plus 2 which is 4](images/dp-tree-graph/07-reroot-move-51137f82.png)

*Moving the root from 1 to 2: two nodes get closer and two get farther.*

> 💡 **ans[c] = ans[p] − size[c] + (n − size[c])**. One O(1) update per edge gives every node's answer.

A second DFS from the root applies this rule to every child. A parent always gets its answer before its children, so the value it needs is ready.

![Final answers on the tree. Node 1 has 4, node 2 has 4, node 3 has 6 and node 4 has 6](images/dp-tree-graph/08-reroot-answers-10cf02f1.png)

*Pass two fills in every node from its parent's answer.*

| Move | Formula | Answer |
|---|---|---|
| root is 1 | sub[1] | ans[1] = 4 |
| 1 → 2 | 4 − 2 + (4 − 2) | ans[2] = 4 |
| 1 → 3 | 4 − 1 + (4 − 1) | ans[3] = 6 |
| 2 → 4 | 4 − 1 + (4 − 1) | ans[4] = 6 |

All four answers match the table we made by hand. Two DFS passes did the job, so the cost is O(n).

## 6. DP on a DAG

A **DAG** is a directed acyclic graph: every edge has a direction and you can never come back to a node you left. Unlike a tree, a node may have many parents. Unlike a general graph, there is no cycle.

A **topological order** lists the nodes so that every edge u → v has u before v. In that order a node is reached only after everything that points to it. This is exactly what DP needs.

The example: find the longest path from node 1 to node 5. Edge weights are 1 → 2 (3), 1 → 3 (2), 2 → 4 (4), 3 → 4 (6), 3 → 5 (1) and 4 → 5 (2).

![A DAG with 5 nodes. Edges 1 to 2 weight 3, 1 to 3 weight 2, 2 to 4 weight 4, 3 to 4 weight 6, 3 to 5 weight 1 and 4 to 5 weight 2](images/dp-tree-graph/09-dag-7d1f832e.png)

*Every edge points downward, so the graph has no cycle.*

### The Recurrence

Let `dp[v]` be the longest path from the source to v. The source has `dp = 0`. For every edge u → v with weight w we try `dp[v] = max(dp[v], dp[u] + w)`. Nodes not reached yet start at minus infinity.

We get the order with **Kahn's algorithm**. Count incoming edges for each node. Put every node with zero incoming edges in a queue. Each time we take a node out, we update its outgoing edges and remove them. A node whose count drops to 0 joins the queue. Here the order is 1, 2, 3, 4, 5.

### Dry Run in Topological Order

| Take out | dp of it | Edges updated | dp after |
|---|---|---|---|
| 1 | 0 | → 2: 0 + 3 = 3   → 3: 0 + 2 = 2 | dp[2] = 3, dp[3] = 2 |
| 2 | 3 | → 4: 3 + 4 = 7 | dp[4] = 7 |
| 3 | 2 | → 4: 2 + 6 = 8 > 7   → 5: 2 + 1 = 3 | dp[4] = 8, dp[5] = 3 |
| 4 | 8 | → 5: 8 + 2 = 10 > 3 | dp[5] = 10 |
| 5 | 10 | none | done |

![The DAG with final dp values 0, 3, 2, 8 and 10. The path 1 to 3 to 4 to 5 is highlighted as the longest](images/dp-tree-graph/10-dag-answer-bea37094.png)

*The longest path 1 → 3 → 4 → 5 has length 2 + 6 + 2 = 10.*

The answer is **dp[5] = 10**. Notice that the heavier first edge to node 2 did not win. Greedy choice fails here and DP checks every way in.

> **Note:** Longest path is very hard on a general graph with cycles. It becomes easy on a DAG only because the topological order gives the DP a safe order. Shortest path on a DAG works the same way with min instead of max.

## 7. Graphs With Cycles

With a cycle, node A may need B's answer while B needs A's answer. No order can solve both first. So `dp[node]` alone is not enough.

The fix is to add more to the state. If the state also remembers which nodes are already used, a step can only add a node. The state can never return to itself, so the cycle disappears.

### The Visited Set as a Bitmask

A **bitmask** is an integer where bit i says whether node i is in the set. Bit 0 is the rightmost bit. With 4 nodes the mask 1011 in binary, which is 11, means nodes 0, 1 and 3 are visited.

![Mask 1011. Bits 3, 1 and 0 are 1 so cities 3, 1 and 0 are visited. Bit 2 is 0 so city 2 is not visited yet](images/dp-tree-graph/12-tsp-mask-ffdab1ee.png)

*Each bit is one city: 1 means visited and 0 means not yet.*

Two bit tricks are all we need. `mask & (1 << j)` is non zero when city j is in the set. `mask | (1 << j)` adds city j to the set.

### The Travelling Salesman Problem

A salesman starts in city 0. He must visit every city exactly once and come back to city 0. Find the shortest total distance. Our example has 4 cities and these distances.

![Four cities with every pair connected. Distances are 0 to 1 is 10, 0 to 2 is 15, 0 to 3 is 20, 1 to 2 is 35, 1 to 3 is 25 and 2 to 3 is 30](images/dp-tree-graph/11-tsp-cities-133666ca.png)

*Every pair of cities is joined by a road of the given length.*

The state is `dp[city][mask]`, the shortest distance that starts at city 0, visits exactly the cities in `mask` and stands at `city`. The start is `dp[0][0001] = 0`.

From a state we try every city j not in the mask. The new state is `dp[j][mask | (1 << j)]`. We keep the smaller of its old value and `dp[city][mask] + dist[city][j]`.

> 💡 **The mask only grows.** Every move goes to a bigger mask, so the states form a DAG and DP works again.

### Fill the Table by Mask Size

A state only uses states with one city less. So we fill masks with fewer cities first. Take mask 1011 ending at city 3. The city before 3 must be 1, and `dp[1][0011] = 10`. So the value is 10 + 25 = 35.

| Mask | Ends at | Best way in | dp |
|---|---|---|---|
| 0001 | 0 | start | 0 |
| 0011 | 1 | 0 → 1: 0 + 10 | 10 |
| 0101 | 2 | 0 → 2: 0 + 15 | 15 |
| 1001 | 3 | 0 → 3: 0 + 20 | 20 |
| 0111 | 1 | from 2: 15 + 35 | 50 |
| 0111 | 2 | from 1: 10 + 35 | 45 |
| 1011 | 1 | from 3: 20 + 25 | 45 |
| 1011 | 3 | from 1: 10 + 25 | 35 |
| 1101 | 2 | from 3: 20 + 30 | 50 |
| 1101 | 3 | from 2: 15 + 30 | 45 |
| 1111 | 1 | min(50 + 35, 45 + 25) | 70 |
| 1111 | 2 | min(45 + 35, 35 + 30) | 65 |
| 1111 | 3 | min(50 + 25, 45 + 30) | 75 |

### Close the Tour

All cities are visited when the mask is 1111. The salesman must still drive back to city 0. So we add the return distance: 70 + 10 = 80, 65 + 15 = 80 and 75 + 20 = 95.

The shortest tour is **80**, for example 0 → 1 → 3 → 2 → 0 with 10 + 25 + 30 + 15 = 80. Trying all orders of the other cities would cost O(n!). The bitmask DP has n × 2ⁿ states with n moves each.

## 8. Code Implementation

The program below has four functions, one for each idea in this doc. `treeDiameter` returns the diameter in edges. `sumOfDistances` returns the sum of distances for every node by rerooting. `longestPathDag` returns the longest path from `src` to `dst` in a DAG, or −1 if `dst` cannot be reached. `tsp` returns the shortest tour that starts and ends at city 0. The `main` function runs all four examples from this doc.

Tree and DAG nodes are numbered from 1 and cities from 0, as in the dry runs. C# uses PascalCase names and Python uses snake_case names. In Python the loop variable for the next city is `nxt`, because `next` is a built in function there.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <array>
#include <queue>
#include <algorithm>
#include <climits>
using namespace std;

vector<vector<int>> adj;
vector<int> sz, sub, ans;
int diameter;

int heightDown(int u, int parent) {
    int best1 = 0, best2 = 0;
    for (int c : adj[u]) {
        if (c == parent) continue;
        int h = 1 + heightDown(c, u);
        if (h > best1) {
            best2 = best1;
            best1 = h;
        } else if (h > best2) {
            best2 = h;
        }
    }
    diameter = max(diameter, best1 + best2);
    return best1;
}

int treeDiameter(int n, vector<pair<int, int>>& edges) {
    adj.assign(n + 1, {});
    for (auto& e : edges) {
        adj[e.first].push_back(e.second);
        adj[e.second].push_back(e.first);
    }
    diameter = 0;
    heightDown(1, 0);
    return diameter;
}

void collect(int u, int parent) {
    sz[u] = 1;
    sub[u] = 0;
    for (int c : adj[u]) {
        if (c == parent) continue;
        collect(c, u);
        sz[u] += sz[c];
        sub[u] += sub[c] + sz[c];
    }
}

void reroot(int u, int parent, int n) {
    for (int c : adj[u]) {
        if (c == parent) continue;
        ans[c] = ans[u] - sz[c] + (n - sz[c]);
        reroot(c, u, n);
    }
}

vector<int> sumOfDistances(int n, vector<pair<int, int>>& edges) {
    adj.assign(n + 1, {});
    for (auto& e : edges) {
        adj[e.first].push_back(e.second);
        adj[e.second].push_back(e.first);
    }
    sz.assign(n + 1, 0);
    sub.assign(n + 1, 0);
    ans.assign(n + 1, 0);
    collect(1, 0);
    ans[1] = sub[1];
    reroot(1, 0, n);
    return ans;
}

int longestPathDag(int n, vector<array<int, 3>>& edges, int src, int dst) {
    vector<vector<pair<int, int>>> out(n + 1);
    vector<int> indegree(n + 1, 0);
    for (auto& e : edges) {
        out[e[0]].push_back({e[1], e[2]});
        indegree[e[1]]++;
    }
    vector<int> dp(n + 1, INT_MIN);
    dp[src] = 0;
    queue<int> q;
    for (int v = 1; v <= n; v++)
        if (indegree[v] == 0) q.push(v);
    while (!q.empty()) {
        int u = q.front();
        q.pop();
        for (auto& [v, w] : out[u]) {
            if (dp[u] != INT_MIN) dp[v] = max(dp[v], dp[u] + w);
            indegree[v]--;
            if (indegree[v] == 0) q.push(v);
        }
    }
    return dp[dst] == INT_MIN ? -1 : dp[dst];
}

int tsp(vector<vector<int>>& dist) {
    int n = dist.size();
    int full = (1 << n) - 1;
    const int INF = 1e9;
    vector<vector<int>> dp(n, vector<int>(1 << n, INF));
    dp[0][1] = 0;
    for (int mask = 1; mask <= full; mask++) {
        for (int city = 0; city < n; city++) {
            if (dp[city][mask] == INF) continue;
            for (int next = 0; next < n; next++) {
                if (mask & (1 << next)) continue;
                int newMask = mask | (1 << next);
                dp[next][newMask] = min(dp[next][newMask], dp[city][mask] + dist[city][next]);
            }
        }
    }
    int best = INF;
    for (int city = 1; city < n; city++)
        best = min(best, dp[city][full] + dist[city][0]);
    return best;
}

int main() {
    vector<pair<int, int>> tree = {{1, 2}, {1, 3}, {2, 4}, {2, 5}};
    cout << treeDiameter(5, tree) << endl;
    vector<pair<int, int>> small = {{1, 2}, {1, 3}, {2, 4}};
    vector<int> res = sumOfDistances(4, small);
    for (int v = 1; v <= 4; v++) cout << res[v] << (v < 4 ? " " : "\n");
    vector<array<int, 3>> dag = {{1, 2, 3}, {1, 3, 2}, {2, 4, 4}, {3, 4, 6}, {3, 5, 1}, {4, 5, 2}};
    cout << longestPathDag(5, dag, 1, 5) << endl;
    vector<vector<int>> dist = {{0, 10, 15, 20}, {10, 0, 35, 25}, {15, 35, 0, 30}, {20, 25, 30, 0}};
    cout << tsp(dist) << endl;
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static List<List<Integer>> adj;
    static int[] sz, sub, ans;
    static int diameter;

    static void build(int n, int[][] edges) {
        adj = new ArrayList<>();
        for (int i = 0; i <= n; i++) adj.add(new ArrayList<>());
        for (int[] e : edges) {
            adj.get(e[0]).add(e[1]);
            adj.get(e[1]).add(e[0]);
        }
    }

    static int heightDown(int u, int parent) {
        int best1 = 0, best2 = 0;
        for (int c : adj.get(u)) {
            if (c == parent) continue;
            int h = 1 + heightDown(c, u);
            if (h > best1) {
                best2 = best1;
                best1 = h;
            } else if (h > best2) {
                best2 = h;
            }
        }
        diameter = Math.max(diameter, best1 + best2);
        return best1;
    }

    static int treeDiameter(int n, int[][] edges) {
        build(n, edges);
        diameter = 0;
        heightDown(1, 0);
        return diameter;
    }

    static void collect(int u, int parent) {
        sz[u] = 1;
        sub[u] = 0;
        for (int c : adj.get(u)) {
            if (c == parent) continue;
            collect(c, u);
            sz[u] += sz[c];
            sub[u] += sub[c] + sz[c];
        }
    }

    static void reroot(int u, int parent, int n) {
        for (int c : adj.get(u)) {
            if (c == parent) continue;
            ans[c] = ans[u] - sz[c] + (n - sz[c]);
            reroot(c, u, n);
        }
    }

    static int[] sumOfDistances(int n, int[][] edges) {
        build(n, edges);
        sz = new int[n + 1];
        sub = new int[n + 1];
        ans = new int[n + 1];
        collect(1, 0);
        ans[1] = sub[1];
        reroot(1, 0, n);
        return ans;
    }

    static int longestPathDag(int n, int[][] edges, int src, int dst) {
        List<List<int[]>> out = new ArrayList<>();
        for (int i = 0; i <= n; i++) out.add(new ArrayList<>());
        int[] indegree = new int[n + 1];
        for (int[] e : edges) {
            out.get(e[0]).add(new int[]{e[1], e[2]});
            indegree[e[1]]++;
        }
        int[] dp = new int[n + 1];
        Arrays.fill(dp, Integer.MIN_VALUE);
        dp[src] = 0;
        Queue<Integer> q = new ArrayDeque<>();
        for (int v = 1; v <= n; v++)
            if (indegree[v] == 0) q.add(v);
        while (!q.isEmpty()) {
            int u = q.poll();
            for (int[] e : out.get(u)) {
                int v = e[0], w = e[1];
                if (dp[u] != Integer.MIN_VALUE) dp[v] = Math.max(dp[v], dp[u] + w);
                indegree[v]--;
                if (indegree[v] == 0) q.add(v);
            }
        }
        return dp[dst] == Integer.MIN_VALUE ? -1 : dp[dst];
    }

    static int tsp(int[][] dist) {
        int n = dist.length;
        int full = (1 << n) - 1;
        final int INF = 1000000000;
        int[][] dp = new int[n][1 << n];
        for (int[] row : dp) Arrays.fill(row, INF);
        dp[0][1] = 0;
        for (int mask = 1; mask <= full; mask++) {
            for (int city = 0; city < n; city++) {
                if (dp[city][mask] == INF) continue;
                for (int next = 0; next < n; next++) {
                    if ((mask & (1 << next)) != 0) continue;
                    int newMask = mask | (1 << next);
                    dp[next][newMask] = Math.min(dp[next][newMask], dp[city][mask] + dist[city][next]);
                }
            }
        }
        int best = INF;
        for (int city = 1; city < n; city++)
            best = Math.min(best, dp[city][full] + dist[city][0]);
        return best;
    }

    public static void main(String[] args) {
        int[][] tree = {{1, 2}, {1, 3}, {2, 4}, {2, 5}};
        System.out.println(treeDiameter(5, tree));
        int[][] small = {{1, 2}, {1, 3}, {2, 4}};
        int[] res = sumOfDistances(4, small);
        StringBuilder sb = new StringBuilder();
        for (int v = 1; v <= 4; v++) sb.append(res[v]).append(v < 4 ? " " : "");
        System.out.println(sb);
        int[][] dag = {{1, 2, 3}, {1, 3, 2}, {2, 4, 4}, {3, 4, 6}, {3, 5, 1}, {4, 5, 2}};
        System.out.println(longestPathDag(5, dag, 1, 5));
        int[][] dist = {{0, 10, 15, 20}, {10, 0, 35, 25}, {15, 35, 0, 30}, {20, 25, 30, 0}};
        System.out.println(tsp(dist));
    }
}

```

**python**

```python
from collections import deque


def build(n, edges):
    adj = [[] for _ in range(n + 1)]
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)
    return adj


def tree_diameter(n, edges):
    adj = build(n, edges)
    diameter = 0

    def height_down(u, parent):
        nonlocal diameter
        best1 = 0
        best2 = 0
        for c in adj[u]:
            if c == parent:
                continue
            h = 1 + height_down(c, u)
            if h > best1:
                best2 = best1
                best1 = h
            elif h > best2:
                best2 = h
        diameter = max(diameter, best1 + best2)
        return best1

    height_down(1, 0)
    return diameter


def sum_of_distances(n, edges):
    adj = build(n, edges)
    sz = [0] * (n + 1)
    sub = [0] * (n + 1)
    ans = [0] * (n + 1)

    def collect(u, parent):
        sz[u] = 1
        sub[u] = 0
        for c in adj[u]:
            if c == parent:
                continue
            collect(c, u)
            sz[u] += sz[c]
            sub[u] += sub[c] + sz[c]

    def reroot(u, parent):
        for c in adj[u]:
            if c == parent:
                continue
            ans[c] = ans[u] - sz[c] + (n - sz[c])
            reroot(c, u)

    collect(1, 0)
    ans[1] = sub[1]
    reroot(1, 0)
    return ans


def longest_path_dag(n, edges, src, dst):
    out = [[] for _ in range(n + 1)]
    indegree = [0] * (n + 1)
    for u, v, w in edges:
        out[u].append((v, w))
        indegree[v] += 1
    NEG = float("-inf")
    dp = [NEG] * (n + 1)
    dp[src] = 0
    q = deque(v for v in range(1, n + 1) if indegree[v] == 0)
    while q:
        u = q.popleft()
        for v, w in out[u]:
            if dp[u] != NEG:
                dp[v] = max(dp[v], dp[u] + w)
            indegree[v] -= 1
            if indegree[v] == 0:
                q.append(v)
    return -1 if dp[dst] == NEG else dp[dst]


def tsp(dist):
    n = len(dist)
    full = (1 << n) - 1
    INF = float("inf")
    dp = [[INF] * (1 << n) for _ in range(n)]
    dp[0][1] = 0
    for mask in range(1, full + 1):
        for city in range(n):
            if dp[city][mask] == INF:
                continue
            for nxt in range(n):
                if mask & (1 << nxt):
                    continue
                new_mask = mask | (1 << nxt)
                dp[nxt][new_mask] = min(dp[nxt][new_mask], dp[city][mask] + dist[city][nxt])
    return min(dp[city][full] + dist[city][0] for city in range(1, n))


if __name__ == "__main__":
    tree = [(1, 2), (1, 3), (2, 4), (2, 5)]
    print(tree_diameter(5, tree))
    small = [(1, 2), (1, 3), (2, 4)]
    print(*sum_of_distances(4, small)[1:])
    dag = [(1, 2, 3), (1, 3, 2), (2, 4, 4), (3, 4, 6), (3, 5, 1), (4, 5, 2)]
    print(longest_path_dag(5, dag, 1, 5))
    dist = [[0, 10, 15, 20], [10, 0, 35, 25], [15, 35, 0, 30], [20, 25, 30, 0]]
    print(tsp(dist))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static List<int>[] adj;
    static int[] sz, sub, ans;
    static int diameter;

    static void Build(int n, int[][] edges)
    {
        adj = new List<int>[n + 1];
        for (int i = 0; i <= n; i++) adj[i] = new List<int>();
        foreach (var e in edges)
        {
            adj[e[0]].Add(e[1]);
            adj[e[1]].Add(e[0]);
        }
    }

    static int HeightDown(int u, int parent)
    {
        int best1 = 0, best2 = 0;
        foreach (int c in adj[u])
        {
            if (c == parent) continue;
            int h = 1 + HeightDown(c, u);
            if (h > best1)
            {
                best2 = best1;
                best1 = h;
            }
            else if (h > best2)
            {
                best2 = h;
            }
        }
        diameter = Math.Max(diameter, best1 + best2);
        return best1;
    }

    static int TreeDiameter(int n, int[][] edges)
    {
        Build(n, edges);
        diameter = 0;
        HeightDown(1, 0);
        return diameter;
    }

    static void Collect(int u, int parent)
    {
        sz[u] = 1;
        sub[u] = 0;
        foreach (int c in adj[u])
        {
            if (c == parent) continue;
            Collect(c, u);
            sz[u] += sz[c];
            sub[u] += sub[c] + sz[c];
        }
    }

    static void Reroot(int u, int parent, int n)
    {
        foreach (int c in adj[u])
        {
            if (c == parent) continue;
            ans[c] = ans[u] - sz[c] + (n - sz[c]);
            Reroot(c, u, n);
        }
    }

    static int[] SumOfDistances(int n, int[][] edges)
    {
        Build(n, edges);
        sz = new int[n + 1];
        sub = new int[n + 1];
        ans = new int[n + 1];
        Collect(1, 0);
        ans[1] = sub[1];
        Reroot(1, 0, n);
        return ans;
    }

    static int LongestPathDag(int n, int[][] edges, int src, int dst)
    {
        var outEdges = new List<int[]>[n + 1];
        for (int i = 0; i <= n; i++) outEdges[i] = new List<int[]>();
        int[] indegree = new int[n + 1];
        foreach (var e in edges)
        {
            outEdges[e[0]].Add(new int[] { e[1], e[2] });
            indegree[e[1]]++;
        }
        int[] dp = new int[n + 1];
        Array.Fill(dp, int.MinValue);
        dp[src] = 0;
        var q = new Queue<int>();
        for (int v = 1; v <= n; v++)
            if (indegree[v] == 0) q.Enqueue(v);
        while (q.Count > 0)
        {
            int u = q.Dequeue();
            foreach (var e in outEdges[u])
            {
                int v = e[0], w = e[1];
                if (dp[u] != int.MinValue) dp[v] = Math.Max(dp[v], dp[u] + w);
                indegree[v]--;
                if (indegree[v] == 0) q.Enqueue(v);
            }
        }
        return dp[dst] == int.MinValue ? -1 : dp[dst];
    }

    static int Tsp(int[][] dist)
    {
        int n = dist.Length;
        int full = (1 << n) - 1;
        const int INF = 1000000000;
        int[][] dp = new int[n][];
        for (int i = 0; i < n; i++)
        {
            dp[i] = new int[1 << n];
            Array.Fill(dp[i], INF);
        }
        dp[0][1] = 0;
        for (int mask = 1; mask <= full; mask++)
        {
            for (int city = 0; city < n; city++)
            {
                if (dp[city][mask] == INF) continue;
                for (int next = 0; next < n; next++)
                {
                    if ((mask & (1 << next)) != 0) continue;
                    int newMask = mask | (1 << next);
                    dp[next][newMask] = Math.Min(dp[next][newMask], dp[city][mask] + dist[city][next]);
                }
            }
        }
        int best = INF;
        for (int city = 1; city < n; city++)
            best = Math.Min(best, dp[city][full] + dist[city][0]);
        return best;
    }

    static void Main()
    {
        int[][] tree = { new[] { 1, 2 }, new[] { 1, 3 }, new[] { 2, 4 }, new[] { 2, 5 } };
        Console.WriteLine(TreeDiameter(5, tree));
        int[][] small = { new[] { 1, 2 }, new[] { 1, 3 }, new[] { 2, 4 } };
        int[] res = SumOfDistances(4, small);
        Console.WriteLine($"{res[1]} {res[2]} {res[3]} {res[4]}");
        int[][] dag = { new[] { 1, 2, 3 }, new[] { 1, 3, 2 }, new[] { 2, 4, 4 }, new[] { 3, 4, 6 }, new[] { 3, 5, 1 }, new[] { 4, 5, 2 } };
        Console.WriteLine(LongestPathDag(5, dag, 1, 5));
        int[][] dist = { new[] { 0, 10, 15, 20 }, new[] { 10, 0, 35, 25 }, new[] { 15, 35, 0, 30 }, new[] { 20, 25, 30, 0 } };
        Console.WriteLine(Tsp(dist));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
)

var adj [][]int
var sz, sub, ans []int
var diameter int

func build(n int, edges [][2]int) {
	adj = make([][]int, n+1)
	for _, e := range edges {
		adj[e[0]] = append(adj[e[0]], e[1])
		adj[e[1]] = append(adj[e[1]], e[0])
	}
}

func heightDown(u, parent int) int {
	best1, best2 := 0, 0
	for _, c := range adj[u] {
		if c == parent {
			continue
		}
		h := 1 + heightDown(c, u)
		if h > best1 {
			best2 = best1
			best1 = h
		} else if h > best2 {
			best2 = h
		}
	}
	diameter = max(diameter, best1+best2)
	return best1
}

func treeDiameter(n int, edges [][2]int) int {
	build(n, edges)
	diameter = 0
	heightDown(1, 0)
	return diameter
}

func collect(u, parent int) {
	sz[u] = 1
	sub[u] = 0
	for _, c := range adj[u] {
		if c == parent {
			continue
		}
		collect(c, u)
		sz[u] += sz[c]
		sub[u] += sub[c] + sz[c]
	}
}

func reroot(u, parent, n int) {
	for _, c := range adj[u] {
		if c == parent {
			continue
		}
		ans[c] = ans[u] - sz[c] + (n - sz[c])
		reroot(c, u, n)
	}
}

func sumOfDistances(n int, edges [][2]int) []int {
	build(n, edges)
	sz = make([]int, n+1)
	sub = make([]int, n+1)
	ans = make([]int, n+1)
	collect(1, 0)
	ans[1] = sub[1]
	reroot(1, 0, n)
	return ans
}

func longestPathDag(n int, edges [][3]int, src, dst int) int {
	out := make([][][2]int, n+1)
	indegree := make([]int, n+1)
	for _, e := range edges {
		out[e[0]] = append(out[e[0]], [2]int{e[1], e[2]})
		indegree[e[1]]++
	}
	dp := make([]int, n+1)
	for i := range dp {
		dp[i] = math.MinInt64
	}
	dp[src] = 0
	q := []int{}
	for v := 1; v <= n; v++ {
		if indegree[v] == 0 {
			q = append(q, v)
		}
	}
	for len(q) > 0 {
		u := q[0]
		q = q[1:]
		for _, e := range out[u] {
			v, w := e[0], e[1]
			if dp[u] != math.MinInt64 {
				dp[v] = max(dp[v], dp[u]+w)
			}
			indegree[v]--
			if indegree[v] == 0 {
				q = append(q, v)
			}
		}
	}
	if dp[dst] == math.MinInt64 {
		return -1
	}
	return dp[dst]
}

func tsp(dist [][]int) int {
	n := len(dist)
	full := (1 << n) - 1
	const INF = 1000000000
	dp := make([][]int, n)
	for i := range dp {
		dp[i] = make([]int, 1<<n)
		for j := range dp[i] {
			dp[i][j] = INF
		}
	}
	dp[0][1] = 0
	for mask := 1; mask <= full; mask++ {
		for city := 0; city < n; city++ {
			if dp[city][mask] == INF {
				continue
			}
			for next := 0; next < n; next++ {
				if mask&(1<<next) != 0 {
					continue
				}
				newMask := mask | (1 << next)
				dp[next][newMask] = min(dp[next][newMask], dp[city][mask]+dist[city][next])
			}
		}
	}
	best := INF
	for city := 1; city < n; city++ {
		best = min(best, dp[city][full]+dist[city][0])
	}
	return best
}

func main() {
	tree := [][2]int{{1, 2}, {1, 3}, {2, 4}, {2, 5}}
	fmt.Println(treeDiameter(5, tree))
	small := [][2]int{{1, 2}, {1, 3}, {2, 4}}
	res := sumOfDistances(4, small)
	fmt.Println(res[1], res[2], res[3], res[4])
	dag := [][3]int{{1, 2, 3}, {1, 3, 2}, {2, 4, 4}, {3, 4, 6}, {3, 5, 1}, {4, 5, 2}}
	fmt.Println(longestPathDag(5, dag, 1, 5))
	dist := [][]int{{0, 10, 15, 20}, {10, 0, 35, 25}, {15, 35, 0, 30}, {20, 25, 30, 0}}
	fmt.Println(tsp(dist))
}

func max(a, b int) int {
	if a > b {
		return a
	}
	return b
}

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}

```

- `heightDown` skips the `parent` neighbour, keeps the two longest branches in `best1` and `best2`, and updates `diameter` with their sum before returning `best1`.
- `collect` is pass one of rerooting. It adds `sz[c]` to the size and `sub[c] + sz[c]` to the distance sum after the child call returns.
- `reroot` is pass two. It sets `ans[c] = ans[u] − sz[c] + (n − sz[c])` before it goes down into c, so the parent value is always ready.
- `longestPathDag` is Kahn's algorithm. It only extends from nodes already reached, so the minus infinity start value is never added to.
- `tsp` loops over masks in increasing number. A new mask always has one more bit, so it is bigger than the old one and gets processed later.
- In `main` the four calls print 3, then 4 4 6 6, then 10 and then 80. These match the dry runs.

## 9. Time and Space Complexity

In tree DP each node is visited once and each edge is looked at twice. That makes it linear. The graph versions pay for their larger state.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive diameter (BFS from every node) | O(n²) | O(n) | n searches of O(n) each |
| Tree DP diameter | O(n) | O(n) | One DFS. Adjacency list and recursion stack |
| Naive sum of distances | O(n²) | O(n) | A full DFS from every node |
| Rerooting | O(n) | O(n) | Two DFS passes with an O(1) update per edge |
| DAG DP | O(V + E) | O(V + E) | Each node leaves the queue once and each edge is updated once |
| Bitmask TSP | O(n² × 2ⁿ) | O(n × 2ⁿ) | n × 2ⁿ states with n moves each |

The recursion stack holds one frame per level of the tree. For a balanced tree that is O(log n), but a chain of n nodes needs n frames. So the safe bound is O(n).

Bitmask DP grows very fast. With n = 20 there are 20 × 2²⁰, about 21 million states. So it is used only when n is about 20 or less.

## 10. Common Mistakes

These are the bugs beginners hit most often with tree and graph DP.

- **Walking back to the parent.** An undirected adjacency list contains the parent too, so the DFS goes up and down forever. Fix: pass `parent` and skip it.
- **Returning the bent path to the parent.** Returning `best1 + best2` lets the parent join a forked shape, which is not a path at all. Fix: return only `best1` and put `best1 + best2` in the global answer.
- **Mixing edges and nodes.** Some problems count the diameter in edges and others in nodes. They differ by 1. Fix: decide what a leaf returns and test on a tree of two nodes.
- **Processing a DAG node too early.** A plain BFS from the source can reach a node before all its parents are done. Fix: use a topological order such as Kahn's algorithm.
- **Forgetting the trip back in TSP.** The minimum of `dp[city][full]` is only a path that visits every city. Fix: add `dist[city][0]` before taking the minimum.
- **Stack overflow on deep trees.** A chain of 100,000 nodes means 100,000 nested calls. Fix: use an iterative DFS with your own stack, or raise the recursion limit in Python.

## 11. When To Use It

Look for these signals in the problem statement.

- The input is a **tree**, given as nodes with children or as n − 1 edges between n nodes.
- The answer for a node can be built from the answers of its children. Typical values are a height, a size, a best path or a take or skip choice.
- The question asks for an answer **for every node** as the root. That points to rerooting.
- The graph is directed with no cycles, or the moves always go forward. Examples are tasks with prerequisites and paths in a grid that only go up in value.
- The graph has cycles but n is small, about 20 or less, and you must visit each node once. That points to a bitmask state.

![Decision chart. A tree uses tree DP, or rerooting if every root is needed. A DAG uses DP in topological order. Other graphs add state such as a bitmask](images/dp-tree-graph/13-when-to-use-6198ac6b.png)

*First check for a tree, then for a DAG, and only then add state.*

### Classic Problems

- Diameter of Binary Tree, LeetCode 543 (tree DP, the example above)
- House Robber III, LeetCode 337 (tree DP with a take or skip pair per node)
- Sum of Distances in Tree, LeetCode 834 (rerooting, the example above)
- Longest Increasing Path in a Matrix, LeetCode 329 (DP on a DAG with memo)
- Shortest Path Visiting All Nodes, LeetCode 847 (graph with cycles and a bitmask state)

## 12. Key Takeaways

- Tree and graph DP stores one answer per node, or per node and extra state, and builds it from the nodes it depends on.
- Tree DP solves children before parents with a post order DFS. Each node returns one value upward and may update a global answer.
- For the diameter a node returns `best1` and records `best1 + best2`. Every path is checked at its highest node.
- Rerooting gives an answer for every root in O(n). Pass one collects sizes and sums. Pass two uses `ans[c] = ans[p] − size[c] + (n − size[c])`.
- On a DAG process nodes in topological order, then `dp[v]` is the best of `dp[u] + w` over its incoming edges.
- With cycles add state such as a visited bitmask. The mask only grows, which turns the states into a DAG. TSP runs in O(n² × 2ⁿ).

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [House Robber III](https://leetcode.com/problems/house-robber-iii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/house-robber-iii.md) |
| 2 | [Binary Tree Cameras](https://leetcode.com/problems/binary-tree-cameras/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/binary-tree-cameras.md) |
| 3 | [Sum of Distances in Tree](https://leetcode.com/problems/sum-of-distances-in-tree/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/sum-of-distances-in-tree.md) |
