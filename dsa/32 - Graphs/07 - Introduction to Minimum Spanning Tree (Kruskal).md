# Introduction to Minimum Spanning Tree (Kruskal)

*Graphs › Minimum Spanning Tree (Kruskal)*

> Build the cheapest tree connecting all nodes by greedily adding the smallest safe edges

Source: https://algorithmxlr8.io/dsa-topic/graphs-minimum-spanning-tree-kruskal

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/graphs-minimum-spanning-tree-kruskal-fdbfcab0917e644acdd6.mp4)

[![Video lesson](images/graphs-minimum-spanning-tree-kruskal/video-poster.webp)](https://media.algorithmxlr8.io/dsa/graphs-minimum-spanning-tree-kruskal-fdbfcab0917e644acdd6.mp4)

## Introduction

A **minimum spanning tree** (MST) is the cheapest set of edges that connects every node of a weighted graph without forming a loop. **Kruskal's algorithm** builds it by taking the cheapest edges first.

Imagine a district that wants to lay power cables between 5 villages. Every possible cable has a price. You would start with the cheapest cable and keep going up in price. If two villages already get power through other cables, you would not pay for a direct cable between them.

This exact problem shows up in network design and clustering. It is also a common interview topic, and Kruskal is the classic reason to learn union find.

By the end you will be able to build an MST by hand and in code, and explain why the greedy choice is always right.

![Graph with nodes 0 to 4 where the edges of weight 1, 2, 4 and 6 are solid and form the MST with total 13](images/graphs-minimum-spanning-tree-kruskal/01-overview-a80470ad.png)

*The solid edges form the minimum spanning tree with total weight 13.*

## 1. The Problem It Solves

We use one graph through the whole doc. It has 5 nodes numbered 0 to 4 and 7 edges. Each edge has a **weight**, which is the cost of using it.

The graph is **undirected**, so an edge works both ways. It is also **connected**, which means every node can reach every other node.

![Graph with 5 nodes and 7 weighted edges: 0 to 1 is 1, 1 to 2 is 2, 0 to 2 is 3, 2 to 3 is 4, 1 to 3 is 5, 3 to 4 is 6, 2 to 4 is 7](images/graphs-minimum-spanning-tree-kruskal/02-example-graph-117d316b.png)

*The example graph with 5 nodes and 7 weighted edges.*

| Edge | Weight |
|---|---|
| 0 and 1 | 1 |
| 1 and 2 | 2 |
| 0 and 2 | 3 |
| 2 and 3 | 4 |
| 1 and 3 | 5 |
| 3 and 4 | 6 |
| 2 and 4 | 7 |

### Spanning Tree and MST

A **cycle** is a path that starts and ends at the same node, like 0 → 1 → 2 → 0. A **spanning tree** is a set of edges that connects all the nodes and has no cycle.

A spanning tree on n nodes always has exactly n − 1 edges. With fewer edges some node is cut off. With more edges a cycle must appear. Our graph has 5 nodes, so every spanning tree has 4 edges.

The **minimum spanning tree** is the spanning tree whose edge weights add up to the smallest total.

![Spanning tree using the edges of weight 3, 5, 7 and 6 shown solid, total 21](images/graphs-minimum-spanning-tree-kruskal/03-other-spanning-tree-34a525f9.png)

*A valid spanning tree, but a costly one: 3 + 5 + 7 + 6 = 21.*

The picture above shows one valid spanning tree. It reaches all 5 nodes with 4 edges and no cycle. But it costs 3 + 5 + 7 + 6 = 21.

### The Naive Way

The first idea is to try every group of 4 edges out of 7. Keep the groups that have no cycle and pick the cheapest one.

There are 35 such groups, and 21 of them are spanning trees. Their totals range from 13 to 21. So the tree in the picture is the worst one, and the best costs **13**.

This does not scale. If every pair of n nodes is joined by an edge, the number of spanning trees is n raised to the power n − 2. For n = 10 that is 100 million trees to check.

We need a way to build the cheapest tree directly, without listing them all.

## 2. The Core Idea

Sort the edges from cheapest to costliest and walk through them in that order. Take an edge if its two ends are not connected yet. Skip it if they are already connected.

![Decision: take the next cheapest edge u, v. If u and v are already connected, skip it because it closes a cycle. If not, add it and merge the groups](images/graphs-minimum-spanning-tree-kruskal/04-core-idea-d667fecd.png)

*Each edge gets one question: are its two ends already connected?*

> 💡 **Take the cheapest edge that does not make a cycle. Repeat until you have n − 1 edges.**

Why skip an edge whose ends are already connected? There is already a path between u and v. A direct edge would give a second path, and two paths between the same pair always form a cycle. The tree does not need it.

Why is taking the cheapest safe edge never a mistake? At that moment the edge joins two separate groups of nodes. Any spanning tree must link these groups somehow. Kruskal links them with the cheapest edge that can do it, so no other choice is cheaper. Section 7 proves this properly.

A rule that makes the best local choice at every step is called **greedy**. Many greedy rules give wrong answers. This one is proven to always give an MST.

## 3. Detecting Cycles With Union Find

The only hard part is the question "are u and v already connected?". A BFS or DFS for every edge would answer it, but each search costs O(V + E). Here V is the number of nodes and E is the number of edges.

Look at the moment Kruskal reaches the edge between 0 and 2 with weight 3. It has already taken the edges 0 to 1 and 1 to 2. So 0 and 2 are joined through 1, and this edge would close a cycle.

![Nodes 0, 1 and 2 joined by edges of weight 1 and 2, with a dotted edge of weight 3 between 0 and 2 that would make a cycle](images/graphs-minimum-spanning-tree-kruskal/05-cycle-ff3e7f82.png)

*0 and 2 are already joined through 1, so the edge of weight 3 must be skipped.*

### Groups of Connected Nodes

The taken edges split the nodes into **components**. A component is a group where every node can reach every other node. At the start each node is a group of its own. Taking an edge merges two groups into one.

**Union find**, also called disjoint set union or DSU, is a data structure made for exactly this. It has two operations.

- `find(x)` returns the **root** of x. The root is one node that stands for the whole group. Two nodes are in the same group exactly when they have the same root.
- `unite(a, b)` merges the groups of a and b. It returns false when a and b are already in the same group.

### Parent Pointers

Each node stores a `parent`. A root is its own parent. To find the root of x you follow parents upward until you reach a node that is its own parent.

![Union find after two unions: 1 and 2 hang under root 0, while 3 and 4 are roots on their own. find(2) is 0 and find(3) is 3](images/graphs-minimum-spanning-tree-kruskal/06-parent-forest-22e03e21.png)

*After taking the edges of weight 1 and 2, nodes 1 and 2 point to root 0.*

After taking the edges of weight 1 and 2, nodes 1 and 2 point to 0. So `find(2) = 0` and `find(3) = 3`. The roots differ, so an edge between 2 and 3 is safe to take.

### Two Speed Tricks

- **Path compression**: while finding the root of x, point every node on the way straight at the root. The next find on any of them takes one step.
- **Union by rank**: `rnk` is an upper bound on the height of a group's tree. When merging, hang the root with the smaller rank under the other root. This keeps the trees flat.

> **Note:** With both tricks each operation costs O(α(V)) amortised. Here α is the inverse Ackermann function. It is at most 4 for any input you will ever see, so you can treat it as constant.

## 4. How It Works

Now we can put the pieces together. These are the full steps for a graph with n nodes.

![Pipeline of four steps. Sort edges by weight. Make each node its own group. Add an edge if the groups differ and stop at n − 1 edges](images/graphs-minimum-spanning-tree-kruskal/07-algorithm-7b88c6fe.png)

*Kruskal in four steps.*

- Store every edge as a triple: its weight first and then its two ends u and v.
- Sort the edges by weight, smallest first.
- Make a union find where every node is its own group.
- Go through the edges in sorted order. If `unite(u, v)` returns true, add the weight to `total` and count the edge in `used`.
- Stop as soon as `used` reaches n − 1.
- If the edges run out first, the graph is not connected and no spanning tree exists.

When two edges have the same weight, either order is fine. You may get a different tree, but its total is the same minimum.

## 5. Step by Step Example

Let us run Kruskal on our graph with n = 5. We track two numbers. `total` is the sum of the taken weights and `used` is the number of taken edges. We stop when `used` reaches n − 1 = 4.

The edge table in section 1 is already sorted by weight. So we simply go down it from weight 1 to weight 7.

In the pictures below solid edges are taken. Dotted edges are skipped or not checked yet. Blue nodes belong to the growing tree.

### Take 1 and 2 Then Skip 3

Edge 0 and 1 with weight 1: `find(0) = 0` and `find(1) = 1`. The roots differ, so we take it. Now `total = 1` and `used = 1`.

Edge 1 and 2 with weight 2: `find(1) = 0` and `find(2) = 2`. We take it. Now `total = 3` and `used = 2`. Nodes 0, 1 and 2 form one group.

Edge 0 and 2 with weight 3: `find(0) = 0` and `find(2) = 0`. Same root, so we skip it. It would close the cycle 0 → 1 → 2 → 0.

![After three edges: weights 1 and 2 taken, weight 3 skipped. Nodes 0, 1 and 2 are one group, total 3, 2 edges used](images/graphs-minimum-spanning-tree-kruskal/08-after-step-3-cbcf0a0b.png)

*After three edges: total 3 with 2 edges, and the edge of weight 3 skipped.*

### Take 4 Then Skip 5

Edge 2 and 3 with weight 4: `find(2) = 0` and `find(3) = 3`. We take it. Now `total = 7` and `used = 3`.

Edge 1 and 3 with weight 5: both roots are 0 now. We skip it. It would close the cycle 1 → 2 → 3 → 1.

![After five edges: weights 1, 2 and 4 taken, 3 and 5 skipped. Nodes 0 to 3 are one group, total 7, 3 edges used](images/graphs-minimum-spanning-tree-kruskal/09-after-step-5-86994870.png)

*After five edges: total 7 with 3 edges, and the edges of weight 3 and 5 skipped.*

### Take 6 and Stop

Edge 3 and 4 with weight 6: `find(3) = 0` and `find(4) = 4`. We take it. Now `total = 13` and `used = 4`.

`used` is 4, which equals n − 1. The tree is complete, so we stop. The edge of weight 7 is never checked.

![Final MST: edges of weight 1, 2, 4 and 6 taken, total 13 with 4 edges, edge 7 never checked](images/graphs-minimum-spanning-tree-kruskal/10-final-mst-04f408d9.png)

*The finished MST uses 4 edges and costs 13.*

| Step | Edge | Weight | Roots | Action | total | used |
|---|---|---|---|---|---|---|
| 1 | 0 and 1 | 1 | 0 and 1 | take | 1 | 1 |
| 2 | 1 and 2 | 2 | 0 and 2 | take | 3 | 2 |
| 3 | 0 and 2 | 3 | 0 and 0 | skip (cycle) | 3 | 2 |
| 4 | 2 and 3 | 4 | 0 and 3 | take | 7 | 3 |
| 5 | 1 and 3 | 5 | 0 and 0 | skip (cycle) | 7 | 3 |
| 6 | 3 and 4 | 6 | 0 and 4 | take | 13 | 4 |
| 7 | 2 and 4 | 7 | not checked | stopped | 13 | 4 |

The MST uses the edges with weights 1, 2, 4 and 6. Its total is **13**, which matches the cheapest of the 21 spanning trees from section 1.

## 6. Code Implementation

`kruskal(n, edges)` takes the number of nodes and a list of edges. Each edge is stored as its weight first and then its two ends u and v. It returns the total weight of the MST, or `-1` when the graph is not connected.

The `DSU` class keeps the `parent` and `rnk` arrays. C# uses PascalCase names: `Find`, `Unite` and `Kruskal`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <array>
#include <algorithm>
#include <numeric>
using namespace std;

struct DSU {
    vector<int> parent, rnk;
    DSU(int n) : parent(n), rnk(n, 0) {
        iota(parent.begin(), parent.end(), 0);
    }
    int find(int x) {
        if (parent[x] != x) parent[x] = find(parent[x]);
        return parent[x];
    }
    bool unite(int a, int b) {
        a = find(a);
        b = find(b);
        if (a == b) return false;
        if (rnk[a] < rnk[b]) swap(a, b);
        parent[b] = a;
        if (rnk[a] == rnk[b]) rnk[a]++;
        return true;
    }
};

long long kruskal(int n, vector<array<int, 3>>& edges) {
    sort(edges.begin(), edges.end());
    DSU dsu(n);
    long long total = 0;
    int used = 0;
    for (auto& e : edges) {
        if (dsu.unite(e[1], e[2])) {
            total += e[0];
            used++;
            if (used == n - 1) break;
        }
    }
    return used == n - 1 ? total : -1;
}

int main() {
    vector<array<int, 3>> edges = {{1, 0, 1}, {2, 1, 2}, {3, 0, 2}, {4, 2, 3}, {5, 1, 3}, {6, 3, 4}, {7, 2, 4}};
    cout << "MST total = " << kruskal(5, edges) << endl;
    vector<array<int, 3>> broken = {{1, 0, 1}, {2, 2, 3}};
    cout << "Disconnected = " << kruskal(4, broken) << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static long kruskal(int n, int[][] edges) {
        Arrays.sort(edges, (a, b) -> Integer.compare(a[0], b[0]));
        DSU dsu = new DSU(n);
        long total = 0;
        int used = 0;
        for (int[] e : edges) {
            if (dsu.unite(e[1], e[2])) {
                total += e[0];
                used++;
                if (used == n - 1) break;
            }
        }
        return used == n - 1 ? total : -1;
    }

    public static void main(String[] args) {
        int[][] edges = {{1, 0, 1}, {2, 1, 2}, {3, 0, 2}, {4, 2, 3}, {5, 1, 3}, {6, 3, 4}, {7, 2, 4}};
        System.out.println("MST total = " + kruskal(5, edges));
        int[][] broken = {{1, 0, 1}, {2, 2, 3}};
        System.out.println("Disconnected = " + kruskal(4, broken));
    }
}

class DSU {
    int[] parent, rnk;

    DSU(int n) {
        parent = new int[n];
        rnk = new int[n];
        for (int i = 0; i < n; i++) parent[i] = i;
    }

    int find(int x) {
        if (parent[x] != x) parent[x] = find(parent[x]);
        return parent[x];
    }

    boolean unite(int a, int b) {
        a = find(a);
        b = find(b);
        if (a == b) return false;
        if (rnk[a] < rnk[b]) {
            int t = a;
            a = b;
            b = t;
        }
        parent[b] = a;
        if (rnk[a] == rnk[b]) rnk[a]++;
        return true;
    }
}

```

**python**

```python
class DSU:
    def __init__(self, n):
        self.parent = list(range(n))
        self.rnk = [0] * n

    def find(self, x):
        if self.parent[x] != x:
            self.parent[x] = self.find(self.parent[x])
        return self.parent[x]

    def unite(self, a, b):
        a = self.find(a)
        b = self.find(b)
        if a == b:
            return False
        if self.rnk[a] < self.rnk[b]:
            a, b = b, a
        self.parent[b] = a
        if self.rnk[a] == self.rnk[b]:
            self.rnk[a] += 1
        return True


def kruskal(n, edges):
    edges.sort()
    dsu = DSU(n)
    total = 0
    used = 0
    for w, u, v in edges:
        if dsu.unite(u, v):
            total += w
            used += 1
            if used == n - 1:
                break
    return total if used == n - 1 else -1



if __name__ == "__main__":
    edges = [(1, 0, 1), (2, 1, 2), (3, 0, 2), (4, 2, 3), (5, 1, 3), (6, 3, 4), (7, 2, 4)]
    print("MST total =", kruskal(5, edges))
    broken = [(1, 0, 1), (2, 2, 3)]
    print("Disconnected =", kruskal(4, broken))
```

**csharp**

```csharp
using System;

class DSU
{
    private int[] parent;
    private int[] rnk;

    public DSU(int n)
    {
        parent = new int[n];
        rnk = new int[n];
        for (int i = 0; i < n; i++)
        {
            parent[i] = i;
        }
    }

    public int Find(int x)
    {
        if (parent[x] != x)
        {
            parent[x] = Find(parent[x]);
        }
        return parent[x];
    }

    public bool Unite(int a, int b)
    {
        a = Find(a);
        b = Find(b);
        if (a == b)
        {
            return false;
        }
        if (rnk[a] < rnk[b])
        {
            (a, b) = (b, a);
        }
        parent[b] = a;
        if (rnk[a] == rnk[b])
        {
            rnk[a]++;
        }
        return true;
    }
}

class Program
{
    static long Kruskal(int n, int[][] edges)
    {
        Array.Sort(edges, (a, b) => a[0].CompareTo(b[0]));
        DSU dsu = new DSU(n);
        long total = 0;
        int used = 0;
        foreach (int[] e in edges)
        {
            if (dsu.Unite(e[1], e[2]))
            {
                total += e[0];
                used++;
                if (used == n - 1)
                {
                    break;
                }
            }
        }
        return used == n - 1 ? total : -1;
    }

    static void Main()
    {
        int[][] edges =
        {
            new[] { 1, 0, 1 }, new[] { 2, 1, 2 }, new[] { 3, 0, 2 }, new[] { 4, 2, 3 },
            new[] { 5, 1, 3 }, new[] { 6, 3, 4 }, new[] { 7, 2, 4 }
        };
        Console.WriteLine("MST total = " + Kruskal(5, edges));
        int[][] broken = { new[] { 1, 0, 1 }, new[] { 2, 2, 3 } };
        Console.WriteLine("Disconnected = " + Kruskal(4, broken));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
)

type DSU struct {
	parent []int
	rnk    []int
}

func newDSU(n int) *DSU {
	d := &DSU{parent: make([]int, n), rnk: make([]int, n)}
	for i := range d.parent {
		d.parent[i] = i
	}
	return d
}

func (d *DSU) find(x int) int {
	if d.parent[x] != x {
		d.parent[x] = d.find(d.parent[x])
	}
	return d.parent[x]
}

func (d *DSU) unite(a, b int) bool {
	a = d.find(a)
	b = d.find(b)
	if a == b {
		return false
	}
	if d.rnk[a] < d.rnk[b] {
		a, b = b, a
	}
	d.parent[b] = a
	if d.rnk[a] == d.rnk[b] {
		d.rnk[a]++
	}
	return true
}

func kruskal(n int, edges [][3]int) int64 {
	sort.Slice(edges, func(i, j int) bool { return edges[i][0] < edges[j][0] })
	dsu := newDSU(n)
	var total int64
	used := 0
	for _, e := range edges {
		if dsu.unite(e[1], e[2]) {
			total += int64(e[0])
			used++
			if used == n-1 {
				break
			}
		}
	}
	if used != n-1 {
		return -1
	}
	return total
}

func main() {
	edges := [][3]int{{1, 0, 1}, {2, 1, 2}, {3, 0, 2}, {4, 2, 3}, {5, 1, 3}, {6, 3, 4}, {7, 2, 4}}
	fmt.Println("MST total =", kruskal(5, edges))
	broken := [][3]int{{1, 0, 1}, {2, 2, 3}}
	fmt.Println("Disconnected =", kruskal(4, broken))
}
```

- `find` follows parents up to the root. The line `parent[x] = find(parent[x])` is path compression. Every node on the path now points straight at the root.
- `unite` first replaces a and b by their roots. If the two roots are equal, the nodes are already connected and it returns false. This is the cycle test.
- Otherwise the root with the smaller `rnk` goes under the other root. The rank grows only when both ranks were equal.
- The weight is the first value of every edge. C++ and Python sort tuples by the first value, so a plain sort orders the edges by weight. Java, C# and Go sort with a compare on `e[0]`.
- `total` is a 64 bit integer. A sum of many large weights can overflow a 32 bit int.
- The loop breaks as soon as `used == n - 1`. If the loop ends with fewer edges, the graph is disconnected and the function returns `-1`.

The `main` part runs the example graph with n = 5 and prints `MST total = 13`. Then it runs 4 nodes with only the edges 0 to 1 and 2 to 3. That graph is not connected, so it prints `Disconnected = -1`.

## 7. Why the Greedy Choice Is Correct

A **cut** splits the nodes of a graph into two sides. An edge **crosses** the cut when its two ends lie on different sides.

The **cut property** says this: for any cut, a cheapest edge that crosses it belongs to some MST. When all weights are different, it belongs to the only MST.

![Cut between the group 0, 1, 2 and the group 3, 4. Dotted crossing edges have weights 4, 5 and 7, and the cheapest is 4](images/graphs-minimum-spanning-tree-kruskal/11-cut-b0f315bd.png)

*Dotted edges cross the cut. The cheapest of them is 4, so it is safe.*

The picture shows the cut at step 4 of the dry run. One side is the group 0, 1, 2 and the other side is 3 and 4. The crossing edges have weights 4, 5 and 7. Kruskal takes 4, the cheapest one.

### The Swap Argument

Why is the cut property true? Suppose an MST called T does not use the cheapest crossing edge e. Add e to T. Now T has a cycle, and that cycle must cross the cut a second time through some other edge f.

Remove f. The result is again a spanning tree. Since e is the cheapest crossing edge, the weight of e is ≤ the weight of f. So the new tree costs no more than T, and it is also an MST that contains e.

### How Kruskal Uses It

Say Kruskal takes the edge between u and v. Let A be the group of u, so v lies outside A. Use the cut between A and all other nodes. Every cheaper edge was checked earlier.

If a cheaper edge crossed this cut, its two ends were in different groups when it was checked. Kruskal would have taken it, and its ends would now share a group. That is impossible. So no cheaper edge crosses the cut. The edge Kruskal takes is a cheapest crossing edge, and the cut property says it is safe.

> **Note:** When weights tie, Kruskal may return a different tree from another correct method. Both trees still have the same minimum total.

## 8. Kruskal vs Prim

**Prim's algorithm** is the other classic way to build an MST. It grows one tree from a start node. At each step it adds the cheapest edge that leaves the tree, using a min heap.

| Point | Kruskal | Prim |
|---|---|---|
| How it grows | Many groups that merge | One tree from a start node |
| Edge it picks | Cheapest edge joining two groups | Cheapest edge leaving the tree |
| Helper | Sort and union find | Min heap |
| Time | O(E log E) | O(E log V) with a heap, O(V²) with an array |
| Best for | Sparse graphs and edge lists | Dense graphs and adjacency matrices |

A **sparse** graph has E close to V. A **dense** graph has E close to V². On a dense graph the simple O(V²) version of Prim beats sorting about V² edges.

Both are greedy and both give an MST with the same total. Pick the one that fits how the graph is given.

## 9. Time and Space Complexity

Let V be the number of nodes and E the number of edges. The sort is the most costly step.

| Operation | Time | Space | Why |
|---|---|---|---|
| Build union find | O(V) | O(V) | `parent` and `rnk` have V cells each |
| Sort the edges | O(E log E) | O(E) | A comparison sort of the E edges |
| Sweep the edges | O(E α(V)) | O(1) | Two finds and at most one union per edge |
| Whole algorithm | O(E log E) | O(V + E) | The sort is the largest term |
| Naive, every spanning tree | Exponential | O(V) | Up to n^(n − 2) trees to check |

O(E log E) and O(E log V) are the same bound. E is at most V², so log E is at most 2 log V.

The O(E) space is the edge list that we sort. The union find adds only O(V) on top of it. With union by rank a tree has height at most log V, so the recursion in `find` stays shallow.

## 10. Common Mistakes

These are the bugs beginners hit most often with Kruskal.

- **Skipping the cycle check.** Taking the n − 1 cheapest edges blindly fails. In our graph that takes 1, 2, 3 and 4, which closes the cycle 0 → 1 → 2 → 0 and leaves node 4 out. Fix: take an edge only when `unite` returns true.
- **Sorting by the wrong field.** If an edge is stored as u, v and then weight, a plain sort orders the edges by u. Fix: store the weight first or sort with a compare on the weight.
- **Union find without the tricks.** A plain parent chain can grow to length V, so each find costs O(V). Fix: use path compression and union by rank.
- **Ignoring a disconnected graph.** If fewer than n − 1 edges get taken, no spanning tree exists. Kruskal has built a minimum spanning forest instead. Fix: check `used == n - 1` at the end.
- **Overflow in the total.** An MST of 100,000 nodes with weights up to 10⁹ can total about 10¹⁴. Fix: keep `total` in a 64 bit integer.
- **Using it on a directed graph.** Kruskal only works on undirected graphs. Fix: for the directed version use Edmonds' algorithm for a minimum arborescence.

## 11. When To Use It

Look for these signals in the problem statement.

- It asks for the **minimum total cost to connect** all cities, computers, points or houses.
- The answer must link everything with **no extra links**, which means a tree.
- The input is a list of edges with a cost, or every pair of points has a cost such as their distance.
- It asks to split the nodes into k groups that are as far apart as possible. Build the MST and remove its k − 1 most costly edges.

![Decision: if the problem wants to connect every node at the least total cost, use Kruskal with union find for edge lists or sparse graphs and Prim for dense graphs](images/graphs-minimum-spanning-tree-kruskal/12-when-to-use-fb84fb11.png)

*First check for connect everything at least cost, then check how dense the graph is.*

### Classic Problems

- Min Cost to Connect All Points, LeetCode 1584
- Connecting Cities With Minimum Cost, LeetCode 1135
- Optimize Water Distribution in a Village, LeetCode 1168
- Find Critical and Pseudo Critical Edges in Minimum Spanning Tree, LeetCode 1489
- Kruskal (MST): Really Special Subtree, HackerRank

## 12. Key Takeaways

- A spanning tree connects all n nodes with n − 1 edges and no cycle. The MST is the one with the smallest total weight.
- Kruskal sorts the edges by weight and takes each edge whose ends are not connected yet.
- Union find answers "already connected?" with `find` and merges groups with `unite`. Path compression and union by rank make both almost constant time.
- Stop at n − 1 edges. Fewer edges at the end means the graph is not connected.
- The cut property proves the greedy choice: the cheapest edge across any cut is always safe.
- It runs in O(E log E) time because of the sort. It suits sparse graphs and edge lists, while Prim suits dense graphs.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Min Cost to Connect All Points](https://leetcode.com/problems/min-cost-to-connect-all-points/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/min-cost-to-connect-all-points.md) |
| 2 | [Connecting Cities With Minimum Cost](https://leetcode.com/problems/connecting-cities-with-minimum-cost/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/connecting-cities-with-minimum-cost.md) |
| 3 | [Optimize Water Distribution in a Village](https://leetcode.com/problems/optimize-water-distribution-in-a-village/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/optimize-water-distribution-in-a-village.md) |
