# Introduction to Bridges and Articulation Points

*Graphs › Bridges and Articulation Points*

> Find the single edges and nodes whose removal disconnects a graph

Source: https://algorithmxlr8.io/dsa-topic/graphs-bridges-and-articulation-points

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/graphs-bridges-and-articulation-points-cbfd601cabcf6dc68a16.mp4)

[![Video lesson](images/graphs-bridges-and-articulation-points/video-poster.webp)](https://media.algorithmxlr8.io/dsa/graphs-bridges-and-articulation-points-cbfd601cabcf6dc68a16.mp4)

## Introduction

A **bridge** is an edge whose removal splits a graph into more pieces. An **articulation point** (also called a **cut vertex**) is a node whose removal does the same.

Think of a town split by a river with only one road across it. Close that road and the two sides cannot reach each other. That road is a bridge. If every route between two areas passes through one junction, that junction is an articulation point.

These are the single points of failure of a network. Interviews ask for them directly, for example in Critical Connections in a Network. A naive check is slow, but one clever depth first search (DFS) finds all of them in linear time.

By the end you will be able to find every bridge and articulation point of a graph by hand and in code.

![Two triangles 0 1 2 and 3 4 5 joined by edge 2-3. Edge 2-3 is the bridge and nodes 2 and 3 are red](images/graphs-bridges-and-articulation-points/01-overview-68a3cda5.png)

*Edge 2-3 is the only bridge. Nodes 2 and 3 are the articulation points.*

> **Note:** Bridges and articulation points are defined for **undirected** graphs. Every graph in this doc is undirected and simple. Simple means no edge from a node to itself and at most one edge between two nodes.

## 1. The Problem It Solves

Here is the graph we use through the whole doc. It has 6 nodes numbered 0 to 5 and 7 edges: `0-1`, `1-2`, `2-0`, `2-3`, `3-4`, `4-5` and `5-3`.

Nodes 0, 1 and 2 form a triangle. Nodes 3, 4 and 5 form another triangle. The single edge `2-3` joins the two.

A graph is **connected** when you can walk from any node to any other node along edges. Each separate piece of a graph is called a **connected component**. Our task is to find every edge and every node whose removal increases the number of components.

### Removing an Edge

Remove edge `2-3`. Nodes 0, 1 and 2 can still reach each other, and so can 3, 4 and 5. But no path joins the two groups any more. One component became two, so `2-3` is a bridge.

![The graph with edge 2-3 removed. Nodes 0 1 2 in grey form one piece and nodes 3 4 5 in blue form another](images/graphs-bridges-and-articulation-points/02-remove-edge-9ffc044e.png)

*Without edge 2-3 the graph falls into two pieces.*

### Removing a Node

Removing a node also removes every edge that touches it. Remove node 3 and its three edges go with it. Now 4 and 5 are cut off from 0, 1 and 2. So 3 is an articulation point.

![Node 3 removed with its edges. Nodes 0 1 2 form one piece and nodes 4 5 form another](images/graphs-bridges-and-articulation-points/03-remove-node-45dfbf61.png)

*Without node 3 the pieces 0 1 2 and 4 5 cannot reach each other.*

Now remove node 1 instead. Nodes 0 and 2 are still joined by edge `2-0`, so nothing breaks. Node 1 is not an articulation point.

### The Naive Way

The simple method is to test every edge one by one. Remove it, run a BFS or DFS to see if the graph is still connected, then put it back.

| Edge removed | Still connected? | Bridge? |
|---|---|---|
| 0-1 | yes | no |
| 1-2 | yes | no |
| 2-0 | yes | no |
| 2-3 | no | **yes** |
| 3-4 | yes | no |
| 4-5 | yes | no |
| 5-3 | yes | no |

Only `2-3` splits the graph. Doing the same test for each of the 6 nodes finds the articulation points 2 and 3.

### Why the Naive Way Is Slow

Let V be the number of nodes and E the number of edges. One connectivity check costs O(V + E). We repeat it for every edge, so finding bridges costs **O(E × (V + E))**. Finding articulation points the same way costs O(V × (V + E)).

With 100,000 nodes and 100,000 edges that is about 2 × 10¹⁰ steps for the bridges alone. Every check walks almost the same graph again.

## 2. The Core Idea

Look at the edges that were safe to remove. Every one of them sits on a **cycle**. A cycle is a path that starts and ends at the same node without using any edge twice. If an edge is on a cycle, the rest of the cycle is a second route around it.

Edge `2-3` is on no cycle. Nothing else links the left triangle to the right one. So an edge is a bridge exactly when it lies on no cycle.

A single DFS can find these second routes for every edge at once. When DFS walks the graph, the edges it uses to reach new nodes form a tree called the **DFS tree**. These are **tree edges**.

Every other edge joins a node to one of its **ancestors**, a node higher up on the path from the root. These are **back edges**. Below, DFS from 0 goes 0 → 1 → 2 → 3 → 4 → 5. The edges `2-0` and `5-3` become back edges.

![DFS tree from 0 as a chain 0 1 2 3 4 5 with dotted back edges from 2 to 0 and from 5 to 3](images/graphs-bridges-and-articulation-points/04-dfs-tree-b4a76335.png)

*Tree edges go down. Back edges climb up to an ancestor.*

A back edge is an escape route. If the subtree below a tree edge has a back edge that climbs above that edge, the edge is not needed. If it has none, cutting the edge cuts the whole subtree off.

> 💡 **An edge or a node is critical exactly when the subtree below it has no back edge that climbs above it.**

Why are back edges the only escape? In an undirected DFS every edge that is not a tree edge joins a node to its ancestor. No edge jumps sideways between two different subtrees, because DFS would have used it to visit the other side first. So the only way out of a subtree is upward through a back edge.

## 3. Discovery Time and Low Link

To measure how high a subtree can climb, the DFS gives every node two numbers.

The **discovery time** `disc[u]` is the order in which DFS first visits `u`. The first node gets 1 and the next new node gets 2. An ancestor always has a smaller `disc` than the nodes below it.

The **low link** `low[u]` is the smallest discovery time that `u` or any node in its subtree can reach. The path may use tree edges going down and at most one back edge going up. In short, it tells you how high the subtree of `u` can climb.

![Three inputs feed low of u: its own disc, disc of every back edge target and low of every child](images/graphs-bridges-and-articulation-points/05-low-rule-b0dd760c.png)

*low[u] is the smallest of these values.*

- When DFS first visits `u`, set `low[u] = disc[u]`.
- For a back edge from `u` to a visited node `w`, set `low[u] = min(low[u], disc[w])`.
- When a child `v` returns, set `low[u] = min(low[u], low[v])`. Whatever the child can reach, its parent can reach too.

The edge back to the parent is skipped. It is the tree edge we just came down, not a second route. Without the skip every node could reach its parent and nothing would ever be critical.

A tiny example from our graph: node 5 has `disc[5] = 6` and a back edge to node 3 with `disc[3] = 4`. So `low[5] = min(6, 4) = 4`. When 5 returns to its parent 4, node 4 gets `low[4] = min(5, 4) = 4`.

> **Note:** On a back edge use `disc[w]`, not `low[w]`. With `low[w]` the bridge test still works, but the articulation point test can miss a node.

## 4. The Bridge Rule

Take a tree edge from a parent `u` to its child `v`. The edge is a bridge exactly when `low[v] > disc[u]`.

Why? `low[v] > disc[u]` means nothing in the subtree of `v` can reach `u` or any node above it. The only link between that subtree and the rest of the graph is the edge `u-v`. Remove it and the subtree is alone.

If `low[v] ≤ disc[u]`, some back edge from the subtree lands on `u` or higher. That back edge and the tree path form a cycle through `u-v`. So the edge is safe.

![Parent 2 with disc 3 joined by the bridge to child 3. Nodes 3 4 5 all have low 4 and the back edge from 5 only reaches 3](images/graphs-bridges-and-articulation-points/06-bridge-rule-bffdd892.png)

*The subtree of 3 can climb back only to 3 itself, so edge 2-3 is a bridge.*

In our graph `disc[2] = 3` and `low[3] = 4`. Since 4 > 3, edge `2-3` is a bridge.

For edge `3-4` we have `disc[3] = 4` and `low[4] = 4`. 4 is not greater than 4, so `3-4` is not a bridge. The back edge from 5 to 3 is a second route around it.

> 💡 **Tree edge u-v is a bridge when low[v] > disc[u].** The test is strictly greater.

## 5. The Articulation Point Rule

Now remove a node instead of an edge. Take a node `u` that is not the root of the DFS. It is an articulation point when at least one child `v` has `low[v] ≥ disc[u]`.

Why ≥ and not >? When `u` is removed, all its edges go with it. A back edge that lands exactly on `u` is gone too. So the subtree of `v` survives only if it can reach a node strictly above `u`, which means `low[v]` must be smaller than `disc[u]`.

A node that is not the root always has a parent above it. If some child subtree cannot climb above `u`, removing `u` separates that subtree from the parent's side.

![Node 3 with disc 4 in red. Children 4 and 5 have low 4 and the back edge from 5 lands on 3](images/graphs-bridges-and-articulation-points/07-cut-rule-6ec3f528.png)

*The back edge from 5 lands on 3 itself. Removing 3 removes that escape too.*

Node 3 has `disc[3] = 4` and its child 4 has `low[4] = 4`. Since 4 ≥ 4, node 3 is an articulation point. Remove it and 4 and 5 lose all contact with 0, 1 and 2.

Node 2 has `disc[2] = 3` and its child 3 has `low[3] = 4`. Since 4 ≥ 3, node 2 is an articulation point too.

Node 1 has `disc[1] = 2` and its child 2 has `low[2] = 1`. Since 1 is smaller than 2, the subtree of 2 can climb to 0 through the back edge `2-0`. So node 1 is safe.

| Question | Bridge u-v | Articulation point u |
|---|---|---|
| What is removed | the edge u-v | node u and all its edges |
| Test for child v | low[v] > disc[u] | low[v] ≥ disc[u] |
| Back edge landing on u | saves the edge | does not save u |

> **Note:** If a bridge ends at a node that has other edges too, that node is an articulation point. Nodes 2 and 3 show this. The reverse is not true. Node 3 is an articulation point but edge `3-4` is not a bridge.

## 6. The Root Special Case

The rule above needs a parent above `u`, and the root of the DFS has none. Every other node has a larger `disc` than the root. So `low[v] ≥ disc[root]` is true for every child, and the test would wrongly mark every root.

The correct rule is different. The root is an articulation point when it has **two or more children** in the DFS tree.

Why? DFS starts a second child from the root only if the first child's subtree never reached it. Remember that no edge joins two different subtrees. So the subtrees meet only at the root, and removing the root splits them.

With just one child, removing the root leaves that one subtree in one piece. In our run the root is 0 and it has one child, node 1. When DFS comes back to 0, node 2 is already visited. So 0 is not an articulation point.

### A Root With Two Children

Start the DFS at node 2 instead. Its neighbour list is 1, 0, 3. DFS goes 2 → 1 → 0 and finds the back edge from 0 to 2. Back at 2, node 0 is already visited but 3 is new. So 3 becomes a second child of the root.

![DFS tree rooted at 2 with two children 1 and 3. Node 1 leads to 0 and node 3 leads to 4 and 5](images/graphs-bridges-and-articulation-points/08-root-case-e96a86b3.png)

*Rooted at 2 the DFS tree has two children, so 2 is an articulation point.*

Root 2 has two children, so it is an articulation point. That matches what we found from root 0. The final answer never depends on where the DFS starts.

> **Note:** Count a child only when DFS really enters it through a tree edge. Do not count neighbours. Node 0 has two neighbours but only one child.

## 7. Step by Step Example

Let us run the full algorithm on our graph from node 0. The adjacency lists are built by adding each edge in the order given, so each list is in this order.

| Node | Neighbours in order |
|---|---|
| 0 | 1, 2 |
| 1 | 0, 2 |
| 2 | 1, 0, 3 |
| 3 | 2, 4, 5 |
| 4 | 3, 5 |
| 5 | 4, 3 |

### Going Down

DFS walks 0 → 1 → 2 → 3 → 4 → 5 and gives each node the next time stamp. Each node starts with `low` equal to its `disc`. On the way down node 2 sees 0 and node 5 sees 3, and both are already visited. Those are the two back edges.

![DFS tree chain 0 to 5 with disc 1 to 6 and back edges from 2 to 0 and from 5 to 3](images/graphs-bridges-and-articulation-points/09-dry-disc-c3b0650a.png)

*Discovery times 1 to 6 follow the order of the visit.*

### Every Event in Order

The table lists each event in the order the code meets it. A check is done each time a child returns to its parent.

| Step | Node | Event | Update | Check |
|---|---|---|---|---|
| 1 | 0 | visit, root | disc 1, low 1 | none |
| 2 | 1 | visit from 0 | disc 2, low 2 | none |
| 3 | 2 | visit from 1 | disc 3, low 3 | none |
| 4 | 2 | sees 0, back edge | low[2] = min(3, 1) = 1 | none |
| 5 | 3 | visit from 2 | disc 4, low 4 | none |
| 6 | 4 | visit from 3 | disc 5, low 5 | none |
| 7 | 5 | visit from 4 | disc 6, low 6 | none |
| 8 | 5 | sees 3, back edge | low[5] = min(6, 4) = 4 | none |
| 9 | 4 | child 5 returns | low[4] = min(5, 4) = 4 | 4 > 5 no, 4 ≥ 5 no |
| 10 | 3 | child 4 returns | low[3] = min(4, 4) = 4 | 4 > 4 no, **4 ≥ 4 yes: 3 is a cut vertex** |
| 11 | 3 | sees 5, already visited | low[3] = min(4, 6) = 4 | none |
| 12 | 2 | child 3 returns | low[2] = min(1, 4) = 1 | **4 > 3 yes: bridge 2-3**, **4 ≥ 3 yes: 2 is a cut vertex** |
| 13 | 1 | child 2 returns | low[1] = min(2, 1) = 1 | 1 > 2 no, 1 ≥ 2 no |
| 14 | 0 | child 1 returns | low[0] = min(1, 1) = 1 | root, children = 1 |
| 15 | 0 | sees 2, already visited | low[0] = min(1, 3) = 1 | root has 1 child: not a cut vertex |

In the check column the first test is the bridge test `low[v] > disc[u]`. The second is the articulation point test `low[v] ≥ disc[u]`. At step 9 node 4 compares `low[5] = 4` with `disc[4] = 5`, and both tests fail.

Steps 11 and 15 look at the same two back edges from their top end. The visited node there is a descendant with a larger `disc`, so `low` does not change.

### Final Values

![DFS tree 0 to 5 with low values 1 1 1 4 4 4. Edge 2-3 is labelled bridge and nodes 2 and 3 are red](images/graphs-bridges-and-articulation-points/10-dry-final-8a49d793.png)

*Final low values. Edge 2-3 is the only bridge and nodes 2 and 3 are the articulation points.*

| Node | disc | low | Articulation point? |
|---|---|---|---|
| 0 | 1 | 1 | no, root with 1 child |
| 1 | 2 | 1 | no |
| 2 | 3 | 1 | **yes** |
| 3 | 4 | 4 | **yes** |
| 4 | 5 | 4 | no |
| 5 | 6 | 4 | no, no children |

The answer is one bridge `2-3` and two articulation points, **2 and 3**. It matches the naive check from section 1, and it took only one DFS.

## 8. Code Implementation

`findBridgesAndCuts` builds the adjacency list and runs `dfs` from every unvisited node. It fills the list `bridges` and the array `isCut`, which marks the articulation points. `main` runs it on our graph and prints the result.

C# uses PascalCase method names such as `Dfs` and `FindBridgesAndCuts`. Python uses snake_case names such as `find_bridges_and_cuts` and `is_cut`.

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <utility>
#include <vector>
using namespace std;

vector<vector<int>> adj;
vector<int> disc, low;
vector<bool> isCut;
vector<pair<int, int>> bridges;
int timer = 0;

void dfs(int u, int parent) {
    disc[u] = low[u] = ++timer;
    int children = 0;
    for (int v : adj[u]) {
        if (v == parent) continue;
        if (disc[v] == 0) {
            children++;
            dfs(v, u);
            low[u] = min(low[u], low[v]);
            if (low[v] > disc[u]) bridges.push_back({u, v});
            if (parent != -1 && low[v] >= disc[u]) isCut[u] = true;
        } else {
            low[u] = min(low[u], disc[v]);
        }
    }
    if (parent == -1 && children > 1) isCut[u] = true;
}

void findBridgesAndCuts(int n, vector<pair<int, int>>& edges) {
    adj.assign(n, {});
    disc.assign(n, 0);
    low.assign(n, 0);
    isCut.assign(n, false);
    bridges.clear();
    timer = 0;
    for (auto& e : edges) {
        adj[e.first].push_back(e.second);
        adj[e.second].push_back(e.first);
    }
    for (int i = 0; i < n; i++) {
        if (disc[i] == 0) dfs(i, -1);
    }
}

int main() {
    int n = 6;
    vector<pair<int, int>> edges = {{0, 1}, {1, 2}, {2, 0}, {2, 3}, {3, 4}, {4, 5}, {5, 3}};
    findBridgesAndCuts(n, edges);
    cout << "disc:";
    for (int x : disc) cout << " " << x;
    cout << "\nlow:";
    for (int x : low) cout << " " << x;
    cout << "\nBridges:";
    for (auto& b : bridges) cout << " " << b.first << "-" << b.second;
    cout << "\nArticulation points:";
    for (int i = 0; i < n; i++) {
        if (isCut[i]) cout << " " << i;
    }
    cout << "\n";
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static List<List<Integer>> adj;
    static int[] disc, low;
    static boolean[] isCut;
    static List<int[]> bridges;
    static int timer = 0;

    static void dfs(int u, int parent) {
        disc[u] = low[u] = ++timer;
        int children = 0;
        for (int v : adj.get(u)) {
            if (v == parent) continue;
            if (disc[v] == 0) {
                children++;
                dfs(v, u);
                low[u] = Math.min(low[u], low[v]);
                if (low[v] > disc[u]) bridges.add(new int[]{u, v});
                if (parent != -1 && low[v] >= disc[u]) isCut[u] = true;
            } else {
                low[u] = Math.min(low[u], disc[v]);
            }
        }
        if (parent == -1 && children > 1) isCut[u] = true;
    }

    static void findBridgesAndCuts(int n, int[][] edges) {
        adj = new ArrayList<>();
        for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
        disc = new int[n];
        low = new int[n];
        isCut = new boolean[n];
        bridges = new ArrayList<>();
        timer = 0;
        for (int[] e : edges) {
            adj.get(e[0]).add(e[1]);
            adj.get(e[1]).add(e[0]);
        }
        for (int i = 0; i < n; i++) {
            if (disc[i] == 0) dfs(i, -1);
        }
    }

    public static void main(String[] args) {
        int n = 6;
        int[][] edges = {{0, 1}, {1, 2}, {2, 0}, {2, 3}, {3, 4}, {4, 5}, {5, 3}};
        findBridgesAndCuts(n, edges);
        StringBuilder sb = new StringBuilder("disc:");
        for (int x : disc) sb.append(" ").append(x);
        sb.append("\nlow:");
        for (int x : low) sb.append(" ").append(x);
        sb.append("\nBridges:");
        for (int[] b : bridges) sb.append(" ").append(b[0]).append("-").append(b[1]);
        sb.append("\nArticulation points:");
        for (int i = 0; i < n; i++) {
            if (isCut[i]) sb.append(" ").append(i);
        }
        System.out.println(sb);
    }
}

```

**python**

```python
import sys


def find_bridges_and_cuts(n, edges):
    adj = [[] for _ in range(n)]
    for a, b in edges:
        adj[a].append(b)
        adj[b].append(a)
    disc = [0] * n
    low = [0] * n
    is_cut = [False] * n
    bridges = []
    timer = 0

    def dfs(u, parent):
        nonlocal timer
        timer += 1
        disc[u] = low[u] = timer
        children = 0
        for v in adj[u]:
            if v == parent:
                continue
            if disc[v] == 0:
                children += 1
                dfs(v, u)
                low[u] = min(low[u], low[v])
                if low[v] > disc[u]:
                    bridges.append((u, v))
                if parent != -1 and low[v] >= disc[u]:
                    is_cut[u] = True
            else:
                low[u] = min(low[u], disc[v])
        if parent == -1 and children > 1:
            is_cut[u] = True

    for i in range(n):
        if disc[i] == 0:
            dfs(i, -1)
    return disc, low, bridges, is_cut


if __name__ == "__main__":
    sys.setrecursionlimit(10000)
    n = 6
    edges = [(0, 1), (1, 2), (2, 0), (2, 3), (3, 4), (4, 5), (5, 3)]
    disc, low, bridges, is_cut = find_bridges_and_cuts(n, edges)
    print("disc:", *disc)
    print("low:", *low)
    print("Bridges:", *[f"{u}-{v}" for u, v in bridges])
    print("Articulation points:", *[i for i in range(n) if is_cut[i]])

```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Text;

public class Program
{
    static List<List<int>> adj;
    static int[] disc, low;
    static bool[] isCut;
    static List<int[]> bridges;
    static int timer = 0;

    static void Dfs(int u, int parent)
    {
        disc[u] = low[u] = ++timer;
        int children = 0;
        foreach (int v in adj[u])
        {
            if (v == parent) continue;
            if (disc[v] == 0)
            {
                children++;
                Dfs(v, u);
                low[u] = Math.Min(low[u], low[v]);
                if (low[v] > disc[u]) bridges.Add(new int[] { u, v });
                if (parent != -1 && low[v] >= disc[u]) isCut[u] = true;
            }
            else
            {
                low[u] = Math.Min(low[u], disc[v]);
            }
        }
        if (parent == -1 && children > 1) isCut[u] = true;
    }

    static void FindBridgesAndCuts(int n, int[][] edges)
    {
        adj = new List<List<int>>();
        for (int i = 0; i < n; i++) adj.Add(new List<int>());
        disc = new int[n];
        low = new int[n];
        isCut = new bool[n];
        bridges = new List<int[]>();
        timer = 0;
        foreach (int[] e in edges)
        {
            adj[e[0]].Add(e[1]);
            adj[e[1]].Add(e[0]);
        }
        for (int i = 0; i < n; i++)
        {
            if (disc[i] == 0) Dfs(i, -1);
        }
    }

    static void Main()
    {
        int n = 6;
        int[][] edges = new int[][]
        {
            new int[] { 0, 1 }, new int[] { 1, 2 }, new int[] { 2, 0 }, new int[] { 2, 3 },
            new int[] { 3, 4 }, new int[] { 4, 5 }, new int[] { 5, 3 }
        };
        FindBridgesAndCuts(n, edges);
        StringBuilder sb = new StringBuilder("disc:");
        foreach (int x in disc) sb.Append(" ").Append(x);
        sb.Append("\nlow:");
        foreach (int x in low) sb.Append(" ").Append(x);
        sb.Append("\nBridges:");
        foreach (int[] b in bridges) sb.Append(" ").Append(b[0]).Append("-").Append(b[1]);
        sb.Append("\nArticulation points:");
        for (int i = 0; i < n; i++)
        {
            if (isCut[i]) sb.Append(" ").Append(i);
        }
        Console.WriteLine(sb.ToString());
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

var adj [][]int
var disc, low []int
var isCut []bool
var bridges [][2]int
var timer int

func dfs(u, parent int) {
	timer++
	disc[u] = timer
	low[u] = timer
	children := 0
	for _, v := range adj[u] {
		if v == parent {
			continue
		}
		if disc[v] == 0 {
			children++
			dfs(v, u)
			low[u] = min(low[u], low[v])
			if low[v] > disc[u] {
				bridges = append(bridges, [2]int{u, v})
			}
			if parent != -1 && low[v] >= disc[u] {
				isCut[u] = true
			}
		} else {
			low[u] = min(low[u], disc[v])
		}
	}
	if parent == -1 && children > 1 {
		isCut[u] = true
	}
}

func findBridgesAndCuts(n int, edges [][2]int) {
	adj = make([][]int, n)
	disc = make([]int, n)
	low = make([]int, n)
	isCut = make([]bool, n)
	bridges = nil
	timer = 0
	for _, e := range edges {
		adj[e[0]] = append(adj[e[0]], e[1])
		adj[e[1]] = append(adj[e[1]], e[0])
	}
	for i := 0; i < n; i++ {
		if disc[i] == 0 {
			dfs(i, -1)
		}
	}
}

func main() {
	n := 6
	edges := [][2]int{{0, 1}, {1, 2}, {2, 0}, {2, 3}, {3, 4}, {4, 5}, {5, 3}}
	findBridgesAndCuts(n, edges)
	var sb strings.Builder
	sb.WriteString("disc:")
	for _, x := range disc {
		sb.WriteString(fmt.Sprintf(" %d", x))
	}
	sb.WriteString("\nlow:")
	for _, x := range low {
		sb.WriteString(fmt.Sprintf(" %d", x))
	}
	sb.WriteString("\nBridges:")
	for _, b := range bridges {
		sb.WriteString(fmt.Sprintf(" %d-%d", b[0], b[1]))
	}
	sb.WriteString("\nArticulation points:")
	for i := 0; i < n; i++ {
		if isCut[i] {
			sb.WriteString(fmt.Sprintf(" %d", i))
		}
	}
	fmt.Println(sb.String())
}

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}

```

All five programs print the same four lines.  
`disc: 1 2 3 4 5 6`  
`low: 1 1 1 4 4 4`  
`Bridges: 2-3`  
`Articulation points: 2 3`

- `disc[u] = low[u] = ++timer` gives `u` its time stamp. A `disc` of 0 means not visited yet, so times start at 1.
- `if (v == parent) continue` skips the tree edge we came down.
- When `disc[v] == 0` the edge is a tree edge. We count the child, call `dfs(v, u)` and then pull `low[v]` up into `low[u]`.
- `low[v] > disc[u]` records a bridge. `parent != -1 && low[v] >= disc[u]` marks an articulation point that is not the root.
- In the `else` branch `v` is already visited. That edge is a back edge, so we use `disc[v]`.
- After the loop the root rule runs. A root with more than one child is an articulation point.
- The loop in `findBridgesAndCuts` starts a new DFS from every node that is still unvisited. So a graph with several components is fully covered.

The Python version calls `sys.setrecursionlimit` because a long path graph makes the DFS recurse once per node.

## 9. Time and Space Complexity

The whole method is one DFS. Each node is visited once. Each edge is looked at twice, once from each end, and each look costs O(1).

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive, remove each edge | O(E × (V + E)) | O(V + E) | one full BFS or DFS per edge |
| Naive, remove each node | O(V × (V + E)) | O(V + E) | one full BFS or DFS per node |
| Low link DFS | O(V + E) | O(V + E) | one DFS, plus O(V) arrays and stack |

The arrays `disc`, `low` and `isCut` take O(V). The recursion stack can be V calls deep on a long path. The adjacency list takes O(V + E), as in any graph program.

Both answers come out of the same pass. So you get the bridges and the articulation points for the price of one DFS.

## 10. Common Mistakes

These are the bugs beginners hit most often with this algorithm.

- **Treating the root like other nodes.** The ≥ test is always true at the root. Fix: count the root's DFS children and mark it only when there are two or more.
- **Mixing up > and ≥.** Bridges need `low[v] > disc[u]`. Articulation points need `low[v] ≥ disc[u]`. Fix: remember that a back edge landing on `u` saves the edge but not the node.
- **Not skipping the parent edge.** Every child then reaches its parent and no bridge is ever found. Fix: skip the edge to `parent` before the other checks.
- **Ignoring parallel edges.** Two edges between the same pair of nodes form a cycle, so neither is a bridge. Skipping by parent node skips both of them. Fix: give each edge an id and skip only the id you came down.
- **Using `low[w]` on a back edge.** It can hide an articulation point. Fix: use `disc[w]` as the code does.
- **Starting DFS only from node 0.** A graph with several components then has nodes that are never visited. Fix: loop over all nodes and start a DFS wherever `disc` is still 0.

## 11. When To Use It

Look for these signals in the problem statement.

- The graph is undirected, such as roads, cables or servers.
- It uses words like **critical connection**, **single point of failure**, **cut edge** or **cut vertex**.
- It asks which one edge or one node would disconnect the graph if removed.
- The graph is large, so removing and re-checking each edge or node would be too slow.

![Decision chart. If the graph is undirected and one failure matters, use the bridge rule for an edge and the cut vertex rule for a node](images/graphs-bridges-and-articulation-points/11-when-to-use-72f219bb.png)

*First check for an undirected graph with one failure. Then pick the rule for an edge or a node.*

### Classic Problems

- Critical Connections in a Network, LeetCode 1192 (bridges)
- Minimum Number of Days to Disconnect Island, LeetCode 1568 (articulation point idea)
- Necessary Roads on CSES (bridges)
- Necessary Cities on CSES (articulation points)
- Biconnected components and 2-edge-connected components, which build on the same low link DFS

## 12. Key Takeaways

- A bridge is an edge and an articulation point is a node whose removal splits the graph into more pieces.
- An edge is a bridge exactly when it lies on no cycle.
- One DFS gives each node `disc` (its visit order) and `low` (how high its subtree can climb with one back edge).
- Tree edge `u-v` is a bridge when `low[v] > disc[u]`.
- A node `u` that is not the root is an articulation point when some child has `low[v] ≥ disc[u]`. The root needs two or more DFS children.
- Everything runs in O(V + E) time instead of O(E × (V + E)) for remove and check.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Critical Connections in a Network](https://leetcode.com/problems/critical-connections-in-a-network/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/critical-connections-in-a-network.md) |
