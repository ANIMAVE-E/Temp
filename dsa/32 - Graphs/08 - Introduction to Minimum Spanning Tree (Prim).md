# Introduction to Minimum Spanning Tree (Prim)

*Graphs › Minimum Spanning Tree (Prim)*

> Grow a minimum spanning tree from one node, always adding the cheapest frontier edge

Source: https://algorithmxlr8.io/dsa-topic/graphs-minimum-spanning-tree-prim

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/graphs-minimum-spanning-tree-prim-bc14514e533992d05dd9.mp4)

[![Video lesson](images/graphs-minimum-spanning-tree-prim/video-poster.webp)](https://media.algorithmxlr8.io/dsa/graphs-minimum-spanning-tree-prim-bc14514e533992d05dd9.mp4)

## Introduction

**Prim algorithm** builds a **minimum spanning tree** of a weighted graph. That is the cheapest set of edges that still connects every node.

Think of a town laying water pipes to every house. The work starts at the water tank. Each day the crew lays the shortest pipe that reaches one more house from the network already built.

Prim works the same way. It grows one tree from a start node and always adds the cheapest edge that reaches a new node.

Minimum spanning trees show up in network design and clustering. They are also a common interview topic, for example connecting points at the least cost.

Prim is one of the two classic ways to build one. The other is Kruskal. By the end you will be able to run Prim by hand on a small graph and code it with a min heap.

![Graph of A, B, C and D. Thick tree edges A-B 2, B-C 1 and B-D 4 give a total of 7. Other edges are dotted](images/graphs-minimum-spanning-tree-prim/01-overview-8cc89da5.png)

*Starting at A, Prim keeps A-B, B-C and B-D for a total of 7.*

## 1. The Problem It Solves

We will use one graph through the whole doc. It has 4 nodes A, B, C and D joined by 6 edges. The **weight** of an edge is its cost, like the length of a pipe.

![Graph of nodes A to D with edge weights A-B 2, A-C 3 and A-D 6. Then B-C 1, B-D 4 and C-D 5](images/graphs-minimum-spanning-tree-prim/02-graph-b4554231.png)

*Our example graph: 4 nodes and 6 weighted edges.*

| Edge | Weight |
|---|---|
| A-B | 2 |
| A-C | 3 |
| A-D | 6 |
| B-C | 1 |
| B-D | 4 |
| C-D | 5 |

A **spanning tree** is a set of edges that connects all the nodes with no cycle. A **cycle** is a path that comes back to where it started.

With n nodes a spanning tree always has exactly n − 1 edges. Here that is 3 edges.

The **minimum spanning tree**, or MST, is the spanning tree whose edge weights add up to the smallest total. So the question is: which 3 edges should we keep?

### The Naive Way

The first idea is to list every spanning tree, add up its weights and keep the cheapest. Here are three of them.

| Tree edges | Total |
|---|---|
| A-B, A-C, A-D | 2 + 3 + 6 = 11 |
| A-B, B-C, C-D | 2 + 1 + 5 = 8 |
| A-B, B-C, B-D | 2 + 1 + 4 = **7** |

### Why the Naive Way Is Slow

Even this small graph has 16 spanning trees. A graph where every pair of n nodes is joined has n to the power (n − 2) of them. For 10 nodes that is 100 million trees.

Checking them all is hopeless. We need a way to pick the right edges directly.

## 2. The Core Idea

Split the nodes into two groups. **Inside** nodes are already in our tree and **outside** nodes are not in it yet. At the start only the start node is inside.

An edge with one end inside and the other end outside is a **crossing edge**. The split itself is called a **cut**.

Prim looks only at the crossing edges and takes the cheapest one. That edge and the outside node it reaches join the tree. Then it repeats until every node is inside.

![A and B are inside, C and D outside; crossing edges A-C 3, A-D 6, B-C 1, B-D 4; C-D 5 is dotted; cheapest is B-C 1](images/graphs-minimum-spanning-tree-prim/03-core-idea-3b87f698.png)

*With A and B inside, the cheapest crossing edge is B-C with weight 1.*

Say A and B are inside. The crossing edges are A-C 3, A-D 6, B-C 1 and B-D 4.

C-D does not cross because both its ends are outside. The cheapest crossing edge is B-C, so C joins next.

> 💡 **Always add the cheapest edge that joins the tree to a node outside it.** One node joins per step, so n − 1 steps build the whole tree.

### Why the Greedy Pick Is Safe

Why can we trust a greedy pick? Keep the same cut with A and B inside.

Take the spanning tree A-B, A-C, B-D. It costs 9 and does not use B-C.

Add B-C to it. Now there is a cycle A-B-C. It goes from B to C across the cut, so it must cross back somewhere.

Here it crosses back at A-C. That edge also crosses the cut, and it costs 3.

![The tree A-B A-C B-D costs 9. Adding B-C makes the cycle A-B-C. Dropping A-C leaves a tree of cost 9 − 3 + 1 = 7](images/graphs-minimum-spanning-tree-prim/04-exchange-bf295c39.png)

*Swapping A-C for the cheaper crossing edge B-C never raises the cost.*

Remove A-C. We still have a spanning tree and its cost is 9 − 3 + 1 = 7. B-C was the cheapest crossing edge, so this swap can never raise the cost.

This is the **cut property**: the cheapest edge crossing any cut belongs to some minimum spanning tree. Prim only ever takes such edges. That is why its finished tree is always a minimum one.

## 3. How It Works

Scanning every edge at each step to find the cheapest crossing edge would be slow. Prim keeps the candidates in a **min heap**, also called a priority queue. A min heap gives back its smallest item in O(log n) time.

### What Goes in the Heap

Each heap entry is a pair `(w, v)`. It means node `v` can join the tree through an edge of weight `w`. When a node joins, we push one pair for each of its neighbours that is still outside.

An array `inMST` marks which nodes are inside. `total` adds up the accepted weights and `count` counts the nodes inside.

### Stale Entries

An outside node can sit in the heap more than once. In our graph C is pushed as (3, C) from A and later as (1, C) from B. The cheaper one comes out first and C joins.

When (3, C) comes out later, C is already inside. Such an old entry is called a **stale entry** and we simply skip it.

> **Note:** Skipping stale entries when they come out is called **lazy deletion**. It is much simpler than finding and removing old entries inside the heap.

### The Loop

- Push `(0, start)`. The weight 0 only seeds the tree and adds nothing to the total.
- Pop the cheapest pair `(w, u)`. If `u` is already inside, skip it.
- Otherwise mark `u` inside. Add `w` to `total` and 1 to `count`.
- Push `(weight, v)` for every neighbour `v` of `u` that is still outside.
- Stop when all n nodes are inside or the heap is empty.

![Loop: pop the cheapest pair; if the node is already in the tree skip it, else mark it and add the weight, then push its outside neighbours; stop when all nodes are in or the heap is empty](images/graphs-minimum-spanning-tree-prim/05-loop-05bf0686.png)

*One round of Prim: pop the cheapest pair and skip it or accept it. Then push and check if we are done.*

If the heap runs out before all n nodes are inside, some node cannot be reached. The graph is then not connected and has no spanning tree. Our code returns −1 in that case.

## 4. Step by Step Example

Let us run Prim on our graph from A. Heap entries are written as (weight, node) and listed from the cheapest.

### Start at A

The heap holds only (0, A). Pop it and mark A inside. `total` stays 0 and `count` becomes 1.

Push the neighbours of A: (2, B), (3, C) and (6, D).

![A is blue and inside; heap holds (2,B) (3,C) (6,D); total 0](images/graphs-minimum-spanning-tree-prim/06-add-a-1d7473fe.png)

*A joins first. Its three edges go into the heap.*

### Add B Through A-B

Pop (2, B). B is outside, so it joins through edge A-B. `total` = 0 + 2 = 2.

Push the outside neighbours of B: (1, C) and (4, D). A is already inside, so the edge back to A is not pushed.

![A grey and B blue joined by thick edge A-B 2; heap holds (1,C) (3,C) (4,D) (6,D); total 2](images/graphs-minimum-spanning-tree-prim/07-add-b-fec45563.png)

*B joins through A-B and the total becomes 2.*

### Add C Through B-C

Pop (1, C). C joins through edge B-C and `total` = 2 + 1 = 3. The only outside neighbour of C is D, so push (5, D).

![A and B grey, C blue; thick edges A-B 2 and B-C 1; heap holds (3,C) (4,D) (5,D) (6,D); total 3](images/graphs-minimum-spanning-tree-prim/08-add-c-59dfc284.png)

*C joins through the cheaper edge B-C, not A-C.*

The heap still holds (3, C). It was the route through A-C, which we no longer need. It is now a stale entry.

### Skip C and Add D

Pop (3, C). C is already inside, so skip it.

Pop (4, D). D joins through edge B-D. `total` = 3 + 4 = 7 and `count` = 4.

![All nodes inside with thick edges A-B 2, B-C 1, B-D 4 and dotted unused edges A-C 3, A-D 6, C-D 5; total 7](images/graphs-minimum-spanning-tree-prim/09-add-d-7f5606a0.png)

*The stale (3, C) is skipped and D joins through B-D. The total is 7.*

All 4 nodes are inside, so the loop stops. The entries (5, D) and (6, D) are never popped.

| Step | Pop | Action | Heap after | total |
|---|---|---|---|---|
| 1 | (0, A) | add A, push 3 pairs | (2,B) (3,C) (6,D) | 0 |
| 2 | (2, B) | add B, push (1,C) (4,D) | (1,C) (3,C) (4,D) (6,D) | 2 |
| 3 | (1, C) | add C, push (5,D) | (3,C) (4,D) (5,D) (6,D) | 3 |
| 4 | (3, C) | C is inside, skip | (4,D) (5,D) (6,D) | 3 |
| 5 | (4, D) | add D, nothing to push | (5,D) (6,D) | **7** |

The tree is A-B, B-C and B-D with total weight **7**. It matches the cheapest tree from the naive table, and we never listed a single tree.

## 5. Code Implementation

`prim(n, adj)` returns the total weight of a minimum spanning tree of an undirected graph with nodes 0 to n − 1. It returns −1 if the graph is not connected.

`adj[u]` holds pairs `(v, w)`: a neighbour and the edge weight.

In the test A, B, C and D are nodes 0, 1, 2 and 3. Every program prints 7. C# uses PascalCase names and Python uses snake_case such as `in_mst`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <queue>
using namespace std;

long long prim(int n, const vector<vector<pair<int, int>>>& adj) {
    vector<bool> inMST(n, false);
    priority_queue<pair<int, int>, vector<pair<int, int>>, greater<pair<int, int>>> pq;
    pq.push({0, 0});
    long long total = 0;
    int count = 0;
    while (!pq.empty() && count < n) {
        auto [w, u] = pq.top();
        pq.pop();
        if (inMST[u]) {
            continue;
        }
        inMST[u] = true;
        total += w;
        count++;
        for (auto [v, wt] : adj[u]) {
            if (!inMST[v]) {
                pq.push({wt, v});
            }
        }
    }
    return count == n ? total : -1;
}

void addEdge(vector<vector<pair<int, int>>>& adj, int u, int v, int w) {
    adj[u].push_back({v, w});
    adj[v].push_back({u, w});
}

int main() {
    int n = 4;
    vector<vector<pair<int, int>>> adj(n);
    addEdge(adj, 0, 1, 2);
    addEdge(adj, 0, 2, 3);
    addEdge(adj, 0, 3, 6);
    addEdge(adj, 1, 2, 1);
    addEdge(adj, 1, 3, 4);
    addEdge(adj, 2, 3, 5);
    cout << prim(n, adj) << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static long prim(int n, List<List<int[]>> adj) {
        boolean[] inMST = new boolean[n];
        PriorityQueue<int[]> pq = new PriorityQueue<>((a, b) -> Integer.compare(a[0], b[0]));
        pq.add(new int[]{0, 0});
        long total = 0;
        int count = 0;
        while (!pq.isEmpty() && count < n) {
            int[] top = pq.poll();
            int w = top[0];
            int u = top[1];
            if (inMST[u]) {
                continue;
            }
            inMST[u] = true;
            total += w;
            count++;
            for (int[] e : adj.get(u)) {
                int v = e[0];
                int wt = e[1];
                if (!inMST[v]) {
                    pq.add(new int[]{wt, v});
                }
            }
        }
        return count == n ? total : -1;
    }

    static void addEdge(List<List<int[]>> adj, int u, int v, int w) {
        adj.get(u).add(new int[]{v, w});
        adj.get(v).add(new int[]{u, w});
    }

    public static void main(String[] args) {
        int n = 4;
        List<List<int[]>> adj = new ArrayList<>();
        for (int i = 0; i < n; i++) {
            adj.add(new ArrayList<>());
        }
        addEdge(adj, 0, 1, 2);
        addEdge(adj, 0, 2, 3);
        addEdge(adj, 0, 3, 6);
        addEdge(adj, 1, 2, 1);
        addEdge(adj, 1, 3, 4);
        addEdge(adj, 2, 3, 5);
        System.out.println(prim(n, adj));
    }
}
```

**python**

```python
import heapq


def prim(n, adj):
    in_mst = [False] * n
    pq = [(0, 0)]
    total = 0
    count = 0
    while pq and count < n:
        w, u = heapq.heappop(pq)
        if in_mst[u]:
            continue
        in_mst[u] = True
        total += w
        count += 1
        for v, wt in adj[u]:
            if not in_mst[v]:
                heapq.heappush(pq, (wt, v))
    return total if count == n else -1


def add_edge(adj, u, v, w):
    adj[u].append((v, w))
    adj[v].append((u, w))


def main():
    n = 4
    adj = [[] for _ in range(n)]
    add_edge(adj, 0, 1, 2)
    add_edge(adj, 0, 2, 3)
    add_edge(adj, 0, 3, 6)
    add_edge(adj, 1, 2, 1)
    add_edge(adj, 1, 3, 4)
    add_edge(adj, 2, 3, 5)
    print(prim(n, adj))


if __name__ == "__main__":
    main()
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static long Prim(int n, List<(int v, int w)>[] adj)
    {
        bool[] inMST = new bool[n];
        var pq = new PriorityQueue<int, int>();
        pq.Enqueue(0, 0);
        long total = 0;
        int count = 0;
        while (pq.Count > 0 && count < n)
        {
            pq.TryDequeue(out int u, out int w);
            if (inMST[u])
            {
                continue;
            }
            inMST[u] = true;
            total += w;
            count++;
            foreach (var (v, wt) in adj[u])
            {
                if (!inMST[v])
                {
                    pq.Enqueue(v, wt);
                }
            }
        }
        return count == n ? total : -1;
    }

    static void AddEdge(List<(int v, int w)>[] adj, int u, int v, int w)
    {
        adj[u].Add((v, w));
        adj[v].Add((u, w));
    }

    static void Main()
    {
        int n = 4;
        var adj = new List<(int v, int w)>[n];
        for (int i = 0; i < n; i++)
        {
            adj[i] = new List<(int v, int w)>();
        }
        AddEdge(adj, 0, 1, 2);
        AddEdge(adj, 0, 2, 3);
        AddEdge(adj, 0, 3, 6);
        AddEdge(adj, 1, 2, 1);
        AddEdge(adj, 1, 3, 4);
        AddEdge(adj, 2, 3, 5);
        Console.WriteLine(Prim(n, adj));
    }
}
```

**go**

```go
package main

import (
	"container/heap"
	"fmt"
)

type item struct {
	w, v int
}

type minHeap []item

func (h minHeap) Len() int            { return len(h) }
func (h minHeap) Less(i, j int) bool  { return h[i].w < h[j].w }
func (h minHeap) Swap(i, j int)       { h[i], h[j] = h[j], h[i] }
func (h *minHeap) Push(x interface{}) { *h = append(*h, x.(item)) }
func (h *minHeap) Pop() interface{} {
	old := *h
	x := old[len(old)-1]
	*h = old[:len(old)-1]
	return x
}

type edge struct {
	v, w int
}

func prim(n int, adj [][]edge) int {
	inMST := make([]bool, n)
	pq := &minHeap{{0, 0}}
	total := 0
	count := 0
	for pq.Len() > 0 && count < n {
		top := heap.Pop(pq).(item)
		w, u := top.w, top.v
		if inMST[u] {
			continue
		}
		inMST[u] = true
		total += w
		count++
		for _, e := range adj[u] {
			if !inMST[e.v] {
				heap.Push(pq, item{e.w, e.v})
			}
		}
	}
	if count != n {
		return -1
	}
	return total
}

func addEdge(adj [][]edge, u, v, w int) {
	adj[u] = append(adj[u], edge{v, w})
	adj[v] = append(adj[v], edge{u, w})
}

func main() {
	n := 4
	adj := make([][]edge, n)
	addEdge(adj, 0, 1, 2)
	addEdge(adj, 0, 2, 3)
	addEdge(adj, 0, 3, 6)
	addEdge(adj, 1, 2, 1)
	addEdge(adj, 1, 3, 4)
	addEdge(adj, 2, 3, 5)
	fmt.Println(prim(n, adj))
}
```

- `addEdge` stores every edge twice because the graph is undirected. Each end gets its own copy.
- The heap stores `(weight, node)` so that it orders by weight. This is the reverse of `adj`, which stores `(node, weight)`.
- The first push `(0, 0)` seeds the tree with node 0 at cost 0.
- `if (inMST[u]) continue` is the lazy deletion check. Without it a stale entry would add a node a second time.
- A node is marked inside only when it is popped. Until then a cheaper edge can still reach it.
- `total` is a 64 bit number so that many large weights cannot overflow it.
- The last line returns −1 when `count` is less than n. That means some node was never reached.
- C# uses the built in PriorityQueue with the node as the item and the weight as its priority. Go has no ready made min heap type, so `minHeap` implements the methods that container/heap needs.

## 6. Prim on Dense Graphs

Let V be the number of nodes and E the number of edges. A graph is **dense** when almost every pair of nodes has an edge, so E is close to V². On such graphs a version of Prim with no heap is faster.

Keep an array `key`. `key[v]` is the weight of the cheapest known edge from the tree to the outside node `v`. It starts at 0 for the start node and ∞ for every other node.

- Scan the array and pick the outside node with the smallest key.
- Mark it inside and add its key to the total.
- For each outside neighbour `v`, set `key[v]` to the smaller of `key[v]` and the edge weight.
- Repeat until all V nodes are inside.

Here is the same graph from A. The table shows the keys after each round.

| Round | Picks | key A | key B | key C | key D | total |
|---|---|---|---|---|---|---|
| 1 | A | 0 | 2 | 3 | 6 | 0 |
| 2 | B | 0 | 2 | 1 | 4 | 2 |
| 3 | C | 0 | 2 | 1 | 4 | 3 |
| 4 | D | 0 | 2 | 1 | 4 | 7 |

![Key array after B joins: A key 0 and B key 2 inside, C key 1 picked next, D key 4 outside; key C = min(3, 1) = 1 and key D = min(6, 4) = 4](images/graphs-minimum-spanning-tree-prim/10-key-array-5c0e04c2.png)

*After B joins, the keys of C and D drop. C has the smallest key, so it is picked next.*

Lowering `key[v]` does the job that stale entries do in the heap version. Here we overwrite the old value instead of keeping two copies.

Each round scans V keys and updates at most V neighbours. V rounds cost O(V²) in total.

On a dense graph the heap version costs about V² log V, so the array version wins by a log factor.

## 7. Prim vs Kruskal

**Kruskal algorithm** also builds a minimum spanning tree. It sorts all edges by weight and adds each one unless it would make a cycle. It uses **union find**, a structure that tells quickly whether two nodes are already connected.

| Point | Prim | Kruskal |
|---|---|---|
| How it grows | One tree from a start node | Many small trees that merge |
| Main tool | Min heap or key array | Sorting and union find |
| Natural input | Adjacency list or matrix | Edge list |
| Best for | Dense graphs | Sparse graphs |
| Time | O(E log V) or O(V²) | O(E log E) |

On our graph Kruskal takes B-C 1 and then A-B 2. It skips A-C 3 because A, B and C are already connected. Then it takes B-D 4 and the total is again 7.

Both always reach the same minimum total. When some weights are equal they may pick different edges, but the total is the same.

## 8. Time and Space Complexity

V is the number of nodes and E is the number of edges.

| Approach | Time | Space | Why |
|---|---|---|---|
| Try every spanning tree | Exponential | O(V) | Up to V to the power (V − 2) trees |
| Prim with a binary heap | O(E log V) | O(V + E) | Each edge pushed and popped at most once |
| Prim with a key array | O(V²) | O(V) | V rounds, each scans V keys |
| Prim with a Fibonacci heap | O(E + V log V) | O(V + E) | Cheap key decrease, rarely used in practice |

In the heap version an edge u-v is pushed only from the end that joins first. When the other end joins, the first end is already inside. So at most E pairs enter the heap and each push or pop costs O(log E).

Since E ≤ V², log E ≤ 2 log V. That is why O(E log E) and O(E log V) mean the same thing.

The heap version needs O(V) for `inMST` and O(E) for the heap and the adjacency list. The array version only needs the `key` and `inMST` arrays besides the graph itself.

## 9. Common Mistakes

These are the bugs beginners hit most often with Prim.

- **Not skipping stale entries.** In the dry run (3, C) would add C a second time. The count reaches 4 with D still outside and the code returns 6. Fix: check `inMST[u]` right after popping.
- **Marking a node inside when it is pushed.** Then B, C and D are all locked in by the edges of A and the total becomes 2 + 3 + 6 = 11. Fix: mark a node only when it is popped.
- **Storing each edge in one direction only.** The graph is undirected, so node B must also see the edge to A. Fix: add every edge to both `adj[u]` and `adj[v]`.
- **Ignoring a disconnected graph.** Prim from one node only reaches its own part of the graph. Fix: check `count == n` at the end and return −1 when it fails.
- **Overflow.** Many large weights can overflow a 32 bit total. A Java comparator written as `a[0] - b[0]` can overflow too. Fix: use a 64 bit total and `Integer.compare`.

## 10. When To Use It

Look for these signals in the problem statement.

- It asks to connect every node, city or point at the least total cost.
- The graph is undirected and the edges have weights or costs.
- Every pair of points can be joined. The graph is dense and array Prim fits best.
- The answer must use no extra edges. In other words it is a tree.

![Decision: if every node must be connected at the least total cost, use Prim for a dense graph or adjacency list and Kruskal with union find otherwise](images/graphs-minimum-spanning-tree-prim/11-when-to-use-91e124f4.png)

*First check for the least cost to connect everything, then look at the graph shape.*

### Classic Problems

- Min Cost to Connect All Points, LeetCode 1584 (dense graph, array Prim in O(V²))
- Connecting Cities With Minimum Cost, LeetCode 1135
- Optimize Water Distribution in a Village, LeetCode 1168 (add one extra node for the wells)
- Minimum Spanning Tree, GeeksforGeeks (return the total weight, like our code)
- Find Critical and Pseudo-Critical Edges in Minimum Spanning Tree, LeetCode 1489

## 11. Key Takeaways

- Prim builds a minimum spanning tree by growing one tree from a start node.
- At every step it adds the cheapest edge that joins the tree to a node outside it.
- The cut property makes this greedy pick safe. The cheapest crossing edge always belongs to some minimum spanning tree.
- A min heap of `(weight, node)` pairs finds that edge fast. Stale entries are skipped when they are popped.
- Mark a node inside when it is popped, not when it is pushed.
- The heap version runs in O(E log V) time. The array version runs in O(V²) and suits dense graphs.
- On our example the tree is A-B, B-C and B-D with total weight 7.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Min Cost to Connect All Points](https://leetcode.com/problems/min-cost-to-connect-all-points/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/min-cost-to-connect-all-points.md) |
| 2 | [Connecting Cities With Minimum Cost](https://leetcode.com/problems/connecting-cities-with-minimum-cost/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/connecting-cities-with-minimum-cost.md) |
