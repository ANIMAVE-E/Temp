# Introduction to Graph BFS

*Graphs › Breadth First Search (BFS)*

Source: https://algorithmxlr8.io/dsa-topic/graphs-bfs

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/graphs-bfs-bd4dd3d56b8ec9d9f5d6.mp4)

[![Video lesson](images/graphs-bfs/video-poster.webp)](https://media.algorithmxlr8.io/dsa/graphs-bfs-bd4dd3d56b8ec9d9f5d6.mp4)

## Introduction

**Breadth First Search (BFS)** is a way to visit every node of a graph level by level. It visits the start node first. Then it visits every node one edge away. After that it visits every node two edges away, and it keeps going outward.

A **graph** is a set of **nodes** (also called vertices) joined by **edges**. Think of dropping a stone into still water. The ripple reaches the closest points first and spreads outward one ring at a time. BFS spreads through a graph the same way.

BFS is the standard tool for the **shortest path in an unweighted graph**, for level order traversal of trees, and for grid and maze questions that ask for the fewest moves. If you have read the DFS doc, BFS is its opposite: DFS goes deep first, BFS goes wide first.

In this doc you will learn the problem BFS solves and why a queue gives the shortest path. Then you will see a full dry run and the code in five languages. Last come its cost, the common variations and how to spot it in a question.

![Graph with edges 1-2, 1-3, 2-4, 4-5, 3-6, 6-7, source node 1 in blue, BFS order 1, 2, 3, 4, 6, 5, 7](images/graphs-bfs/01-overview-edb7d395.png)

*Our example graph: BFS from node 1 visits 1, 2, 3, 4, 6, 5, 7.*

## 1. The Problem It Solves

Here is the graph we use through the whole doc. It has 7 nodes and the edges `1-2, 1-3, 2-4, 4-5, 3-6, 6-7`. Start at node 1, called the **source**.

The task: find the **fewest edges** from node 1 to every other node, and visit the nodes nearest first. In an **unweighted graph** every edge counts as one step, so the fewest edges is the **shortest path**.

### The naive way

List every path from the source to the target, count the edges on each and keep the smallest. This is correct but very slow.

In a graph with many cycles the number of different paths grows exponentially with the number of nodes. Even 30 nodes can have millions of paths to check.

### Why DFS is not enough

**Depth First Search (DFS)** goes as deep as it can along one path before it backs up. It finds a path, but not always the shortest one.

Take a small graph with the edges `A-B, B-C, C-D, A-D`. A DFS from A that tries B first walks the path A → B → C → D. It reaches D after 3 edges, but the direct edge A-D needs only 1.

![Square graph where DFS walks A → B → C → D with 3 edges while the direct edge from A to D has 1 edge](images/graphs-bfs/02-dfs-long-path-69bceff4.png)

*DFS can reach D by a long path even when a 1 edge path exists.*

To be sure of the shortest path DFS would have to try every path. That is the naive way again. We need a search that reaches every node by a shortest route the first time it sees it. That search is BFS.

## 2. The Core Idea

Visit the nodes in order of their distance from the source. Group them into **levels**: level d holds the nodes whose shortest distance from the source is exactly d edges.

In our graph level 0 is node 1, level 1 is 2 and 3, level 2 is 4 and 6, and level 3 is 5 and 7. Each level is one edge further than the one before.

![Levels of the example graph: level 0 is 1, level 1 is 2 and 3, level 2 is 4 and 6, level 3 is 5 and 7](images/graphs-bfs/03-levels-6433bc30.png)

*Each level is one more edge away from node 1.*

To visit nodes in this order BFS uses a **queue**, a line where you join at the back and leave from the front. This rule is called **FIFO**, first in, first out.

> 💡 **Take a node from the front of the queue and add its new neighbours to the back.** The queue then hands out nodes in order of distance, so every node is first reached by a shortest path.

Why is this always correct? The queue only ever holds nodes from two levels next to each other: some of level d at the front and level d + 1 behind them. Level d + 1 nodes were added later, so all of level d leaves the queue first.

A node is therefore first discovered from a node one level closer to the source, which means by a path with the fewest edges. Any later route to it is the same length or longer, so BFS ignores it.

## 3. How It Works

BFS needs three things: an adjacency list to find neighbours, a queue to decide the order, and a visited array so no node is handled twice.

### The adjacency list

An **adjacency list** stores, for every node, the list of its **neighbours**: the nodes joined to it by an edge. Our graph is **undirected**, which means every edge works both ways. So each edge appears in two lists.

| Node | Neighbours |
|---|---|
| 1 | 2, 3 |
| 2 | 1, 4 |
| 3 | 1, 6 |
| 4 | 2, 5 |
| 5 | 4 |
| 6 | 3, 7 |
| 7 | 6 |

The neighbours are in the order the edges were added. BFS reads them in this order, which decides the order inside a level.

### The queue

**Push** adds a node at the back of the queue and **pop** removes the node at the front. In the queue `[3, 4]`, 3 was added first, so 3 leaves first.

![Queue holding 3 at the front and 4 at the back: pop takes from the front, push adds at the back](images/graphs-bfs/04-queue-fifo-849188b4.png)

*Pop from the front, push at the back: first in, first out.*

### The visited array

`visited[x]` becomes true as soon as node x is pushed. It stops BFS from pushing a node twice and from walking back to where it came from, such as from node 2 back to node 1.

### The steps

- **Start**: mark the source visited and push it.
- **Pop**: while the queue is not empty, pop the front node and process it, for example print it.
- **Push new neighbours**: for every neighbour of that node that is not visited yet, mark it visited and push it.
- **Stop**: when the queue is empty, every node that can be reached from the source has been visited.

> **Note:** Mark a node visited when you **push** it, not when you pop it. If you wait until the pop, the same node can be pushed by two different neighbours and wait in the queue twice.

## 4. Step by Step Example

Let us run BFS on our graph from node 1. In the pictures a blue node is waiting in the queue, the red node is the one being popped now, grey nodes are finished and white nodes are not reached yet.

### Start with node 1

Mark node 1 visited and push it. The queue is `[1]`.

![Graph with node 1 in blue, all other nodes white, queue = 1](images/graphs-bfs/05-step-0-734ef2dc.png)

*The source starts alone in the queue.*

### Pop node 1

Pop 1 and print it. Its neighbours are 2 and 3. Neither is visited, so mark both and push them. The queue is `[2, 3]`.

![Node 1 in red and nodes 2 and 3 in blue with queue = 2, 3](images/graphs-bfs/06-pop-1-40a427f0.png)

*Pop 1: its neighbours 2 and 3 join the queue.*

### Pop node 2

Pop 2 and print it. Its neighbours are 1 and 4. Node 1 is already visited, so skip it. Node 4 is new, so mark it and push it. The queue is `[3, 4]`.

![Node 1 grey and node 2 red. Nodes 3 and 4 blue with queue = 3, 4](images/graphs-bfs/07-pop-2-788b4f12.png)

*Pop 2: skip 1, push 4.*

### Pop node 3

Pop 3 and print it. Its neighbours are 1 and 6. Skip 1 and push 6. The queue is `[4, 6]`. Level 1 is finished and the queue now holds exactly level 2.

![Nodes 1 and 2 grey and node 3 red. Nodes 4 and 6 blue with queue = 4, 6](images/graphs-bfs/08-pop-3-fe472812.png)

*Pop 3: skip 1, push 6. The queue holds all of level 2.*

### Pop node 4

Pop 4 and print it. Its neighbours are 2 and 5. Skip 2 and push 5. The queue is `[6, 5]`.

![Nodes 1 to 3 grey and node 4 red. Nodes 6 and 5 blue with queue = 6, 5](images/graphs-bfs/09-pop-4-de63407f.png)

*Pop 4: skip 2, push 5.*

### Pop node 6

Pop 6 and print it. Its neighbours are 3 and 7. Skip 3 and push 7. The queue is `[5, 7]`.

![Nodes 1 to 4 grey and node 6 red. Nodes 5 and 7 blue with queue = 5, 7](images/graphs-bfs/10-pop-6-0e82c2cb.png)

*Pop 6: skip 3, push 7.*

### Pop nodes 5 and 7

Pop 5 and print it. Its only neighbour 4 is visited, so nothing is pushed and the queue is `[7]`. Pop 7 and print it. Its only neighbour 6 is visited, so the queue is empty and BFS stops.

| Step | Pop | Neighbours | Pushed | Queue after | Order so far |
|---|---|---|---|---|---|
| 0 | none | none | 1 | [1] | none |
| 1 | 1 | 2, 3 | 2, 3 | [2, 3] | 1 |
| 2 | 2 | 1, 4 | 4 | [3, 4] | 1, 2 |
| 3 | 3 | 1, 6 | 6 | [4, 6] | 1, 2, 3 |
| 4 | 4 | 2, 5 | 5 | [6, 5] | 1, 2, 3, 4 |
| 5 | 6 | 3, 7 | 7 | [5, 7] | 1, 2, 3, 4, 6 |
| 6 | 5 | 4 | none | [7] | 1, 2, 3, 4, 6, 5 |
| 7 | 7 | 6 | none | [] empty | 1, 2, 3, 4, 6, 5, 7 |

The BFS order is **1, 2, 3, 4, 6, 5, 7**. Notice that 6 comes before 5: 6 is on level 2 and 5 is on level 3, so the order follows the levels and not the node numbers.

Every node was pushed once and popped once, 7 pops in total. Reading the neighbour lists took 12 checks. That is 2 × 6 edges, because each undirected edge sits in two lists.

The order inside a level depends on the order of the neighbour lists. If the edge 1-3 had been added before 1-2, the order would be 1, 3, 2, 6, 4, 7, 5. The levels stay the same.

## 5. Shortest Distance With BFS

BFS reaches the nodes level by level, so the level of a node is its **shortest distance** from the source. We can record it with one extra array.

Keep `dist[x]` for every node. Start with `dist[x] = -1`, meaning not reached yet, and set `dist[source] = 0`. Because -1 already marks unreached nodes, `dist` also does the job of the visited array.

> 💡 When a node is pushed for the first time, set **`dist[neighbour] = dist[node] + 1`**. It is one edge further than the node that found it.

| Node | Found from | dist |
|---|---|---|
| 1 | source | 0 |
| 2 | 1 | 0 + 1 = 1 |
| 3 | 1 | 0 + 1 = 1 |
| 4 | 2 | 1 + 1 = 2 |
| 6 | 3 | 1 + 1 = 2 |
| 5 | 4 | 2 + 1 = 3 |
| 7 | 6 | 2 + 1 = 3 |

![Final distances from node 1: node 1 is 0, nodes 2 and 3 are 1, nodes 4 and 6 are 2, nodes 5 and 7 are 3](images/graphs-bfs/11-distances-f5a07d6b.png)

*When the queue is empty every node holds its shortest distance from 1.*

These are exactly the levels from the core idea. For example `dist[7] = 3`, and indeed the shortest path from 1 to 7 has 3 edges.

### Rebuilding the path

To get the path itself, also store `parent[neighbour] = node` when you push a neighbour. Then walk back from the target: 7 came from 6, 6 from 3 and 3 from 1. Reversed, the shortest path is 1 → 3 → 6 → 7.

### The BFS tree

The edges BFS uses to discover new nodes, the parent links, form the **BFS tree**. Every tree edge goes from level L to level L + 1. In our graph all 6 edges are tree edges because the graph has no cycle.

An edge that is not in the BFS tree is called a **cross edge**. In an undirected graph it joins two nodes on the same level or on two levels next to each other, never levels two or more apart.

> **Note:** BFS distances are correct only when every edge counts the same. If edges have different weights, a path with more edges can be cheaper. Use Dijkstra's algorithm there instead.

## 6. Code Implementation

The `Graph` class stores the adjacency list. `addEdge` adds an undirected edge, `bfs` returns the nodes in BFS order from `start`, and `bfsDistance` returns the shortest distance from `start` to every node, with -1 for nodes it cannot reach.

C# uses PascalCase names (`AddEdge`, `Bfs`, `BfsDistance`) and Python uses snake_case names (`add_edge`, `bfs_distance`). The main function builds our example graph and prints both results.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <queue>
using namespace std;

class Graph {
public:
    int V;
    vector<vector<int>> adj;

    Graph(int v) {
        V = v;
        adj.resize(v);
    }

    void addEdge(int u, int v) {
        adj[u].push_back(v);
        adj[v].push_back(u);
    }

    vector<int> bfs(int start) {
        vector<bool> visited(V, false);
        vector<int> order;
        queue<int> q;
        visited[start] = true;
        q.push(start);
        while (!q.empty()) {
            int node = q.front();
            q.pop();
            order.push_back(node);
            for (int neighbour : adj[node]) {
                if (!visited[neighbour]) {
                    visited[neighbour] = true;
                    q.push(neighbour);
                }
            }
        }
        return order;
    }

    vector<int> bfsDistance(int start) {
        vector<int> dist(V, -1);
        queue<int> q;
        dist[start] = 0;
        q.push(start);
        while (!q.empty()) {
            int node = q.front();
            q.pop();
            for (int neighbour : adj[node]) {
                if (dist[neighbour] == -1) {
                    dist[neighbour] = dist[node] + 1;
                    q.push(neighbour);
                }
            }
        }
        return dist;
    }
};

int main() {
    Graph g(8);
    g.addEdge(1, 2);
    g.addEdge(1, 3);
    g.addEdge(2, 4);
    g.addEdge(4, 5);
    g.addEdge(3, 6);
    g.addEdge(6, 7);
    for (int node : g.bfs(1)) {
        cout << node << " ";
    }
    cout << "\n";
    vector<int> dist = g.bfsDistance(1);
    for (int i = 1; i < 8; i++) {
        cout << "Distance from 1 to " << i << " = " << dist[i] << "\n";
    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Graph g = new Graph(8);
        g.addEdge(1, 2);
        g.addEdge(1, 3);
        g.addEdge(2, 4);
        g.addEdge(4, 5);
        g.addEdge(3, 6);
        g.addEdge(6, 7);
        for (int node : g.bfs(1)) {
            System.out.print(node + " ");
        }
        System.out.println();
        int[] dist = g.bfsDistance(1);
        for (int i = 1; i < 8; i++) {
            System.out.println("Distance from 1 to " + i + " = " + dist[i]);
        }
    }
}

class Graph {
    int V;
    List<List<Integer>> adj;

    Graph(int v) {
        V = v;
        adj = new ArrayList<>();
        for (int i = 0; i < v; i++) {
            adj.add(new ArrayList<>());
        }
    }

    void addEdge(int u, int v) {
        adj.get(u).add(v);
        adj.get(v).add(u);
    }

    List<Integer> bfs(int start) {
        boolean[] visited = new boolean[V];
        List<Integer> order = new ArrayList<>();
        Queue<Integer> q = new ArrayDeque<>();
        visited[start] = true;
        q.offer(start);
        while (!q.isEmpty()) {
            int node = q.poll();
            order.add(node);
            for (int neighbour : adj.get(node)) {
                if (!visited[neighbour]) {
                    visited[neighbour] = true;
                    q.offer(neighbour);
                }
            }
        }
        return order;
    }

    int[] bfsDistance(int start) {
        int[] dist = new int[V];
        Arrays.fill(dist, -1);
        Queue<Integer> q = new ArrayDeque<>();
        dist[start] = 0;
        q.offer(start);
        while (!q.isEmpty()) {
            int node = q.poll();
            for (int neighbour : adj.get(node)) {
                if (dist[neighbour] == -1) {
                    dist[neighbour] = dist[node] + 1;
                    q.offer(neighbour);
                }
            }
        }
        return dist;
    }
}

```

**python**

```python
from collections import deque


class Graph:
    def __init__(self, v):
        self.V = v
        self.adj = [[] for _ in range(v)]

    def add_edge(self, u, v):
        self.adj[u].append(v)
        self.adj[v].append(u)

    def bfs(self, start):
        visited = [False] * self.V
        order = []
        q = deque()
        visited[start] = True
        q.append(start)
        while q:
            node = q.popleft()
            order.append(node)
            for neighbour in self.adj[node]:
                if not visited[neighbour]:
                    visited[neighbour] = True
                    q.append(neighbour)
        return order

    def bfs_distance(self, start):
        dist = [-1] * self.V
        q = deque()
        dist[start] = 0
        q.append(start)
        while q:
            node = q.popleft()
            for neighbour in self.adj[node]:
                if dist[neighbour] == -1:
                    dist[neighbour] = dist[node] + 1
                    q.append(neighbour)
        return dist


if __name__ == "__main__":
    g = Graph(8)
    g.add_edge(1, 2)
    g.add_edge(1, 3)
    g.add_edge(2, 4)
    g.add_edge(4, 5)
    g.add_edge(3, 6)
    g.add_edge(6, 7)
    print(*g.bfs(1))
    dist = g.bfs_distance(1)
    for i in range(1, 8):
        print(f"Distance from 1 to {i} = {dist[i]}")

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Graph
{
    public int V;
    public List<List<int>> Adj;

    public Graph(int v)
    {
        V = v;
        Adj = new List<List<int>>();
        for (int i = 0; i < v; i++)
        {
            Adj.Add(new List<int>());
        }
    }

    public void AddEdge(int u, int v)
    {
        Adj[u].Add(v);
        Adj[v].Add(u);
    }

    public List<int> Bfs(int start)
    {
        bool[] visited = new bool[V];
        List<int> order = new List<int>();
        Queue<int> q = new Queue<int>();
        visited[start] = true;
        q.Enqueue(start);
        while (q.Count > 0)
        {
            int node = q.Dequeue();
            order.Add(node);
            foreach (int neighbour in Adj[node])
            {
                if (!visited[neighbour])
                {
                    visited[neighbour] = true;
                    q.Enqueue(neighbour);
                }
            }
        }
        return order;
    }

    public int[] BfsDistance(int start)
    {
        int[] dist = new int[V];
        Array.Fill(dist, -1);
        Queue<int> q = new Queue<int>();
        dist[start] = 0;
        q.Enqueue(start);
        while (q.Count > 0)
        {
            int node = q.Dequeue();
            foreach (int neighbour in Adj[node])
            {
                if (dist[neighbour] == -1)
                {
                    dist[neighbour] = dist[node] + 1;
                    q.Enqueue(neighbour);
                }
            }
        }
        return dist;
    }
}

class Program
{
    static void Main()
    {
        Graph g = new Graph(8);
        g.AddEdge(1, 2);
        g.AddEdge(1, 3);
        g.AddEdge(2, 4);
        g.AddEdge(4, 5);
        g.AddEdge(3, 6);
        g.AddEdge(6, 7);
        Console.WriteLine(string.Join(" ", g.Bfs(1)));
        int[] dist = g.BfsDistance(1);
        for (int i = 1; i < 8; i++)
        {
            Console.WriteLine($"Distance from 1 to {i} = {dist[i]}");
        }
    }
}

```

**go**

```go
package main

import "fmt"

type Graph struct {
	V   int
	adj [][]int
}

func NewGraph(v int) *Graph {
	return &Graph{V: v, adj: make([][]int, v)}
}

func (g *Graph) addEdge(u, v int) {
	g.adj[u] = append(g.adj[u], v)
	g.adj[v] = append(g.adj[v], u)
}

func (g *Graph) bfs(start int) []int {
	visited := make([]bool, g.V)
	order := []int{}
	q := []int{}
	visited[start] = true
	q = append(q, start)
	for len(q) > 0 {
		node := q[0]
		q = q[1:]
		order = append(order, node)
		for _, neighbour := range g.adj[node] {
			if !visited[neighbour] {
				visited[neighbour] = true
				q = append(q, neighbour)
			}
		}
	}
	return order
}

func (g *Graph) bfsDistance(start int) []int {
	dist := make([]int, g.V)
	for i := range dist {
		dist[i] = -1
	}
	q := []int{}
	dist[start] = 0
	q = append(q, start)
	for len(q) > 0 {
		node := q[0]
		q = q[1:]
		for _, neighbour := range g.adj[node] {
			if dist[neighbour] == -1 {
				dist[neighbour] = dist[node] + 1
				q = append(q, neighbour)
			}
		}
	}
	return dist
}

func main() {
	g := NewGraph(8)
	g.addEdge(1, 2)
	g.addEdge(1, 3)
	g.addEdge(2, 4)
	g.addEdge(4, 5)
	g.addEdge(3, 6)
	g.addEdge(6, 7)
	for _, node := range g.bfs(1) {
		fmt.Print(node, " ")
	}
	fmt.Println()
	dist := g.bfsDistance(1)
	for i := 1; i < 8; i++ {
		fmt.Printf("Distance from 1 to %d = %d\n", i, dist[i])
	}
}

```

- `Graph(8)` makes lists for indices 0 to 7. Our nodes are numbered 1 to 7, so index 0 is never used: it stays unvisited and `dist[0]` stays -1.
- `addEdge(u, v)` puts v in the list of u and u in the list of v. In a **directed graph** an edge goes one way only. There you keep only the first line.
- `visited[start] = true` runs before the loop. Without it, node 2 would see node 1 as unvisited and push it again.
- A neighbour is marked inside the `if` at the moment it is pushed. So every node enters the queue at most once.
- Popping the front is O(1) with C++ `queue`, Java `ArrayDeque`, Python `deque.popleft()` and C# `Queue`. In Go a slice works as the queue: `q[0]` is the front and `q = q[1:]` removes it.
- `bfsDistance` uses `dist[neighbour] == -1` as its visited check and sets `dist[neighbour] = dist[node] + 1` when it pushes.
- Running it prints `1 2 3 4 6 5 7` and then the distances 0, 1, 1, 2, 3, 2, 3 for nodes 1 to 7, the same as the dry run.

## 7. BFS vs DFS

Both BFS and DFS visit every node they can reach in O(V + E) time. They differ in the order of visits, and that order decides which problems each one solves.

On our graph, DFS from node 1 (taking neighbours in list order) visits 1, 2, 4, 5, 3, 6, 7. It finishes the whole branch under 2 before it touches 3. BFS visits 1, 2, 3, 4, 6, 5, 7, one level at a time.

| Property | BFS | DFS |
|---|---|---|
| Data structure | Queue (FIFO) | Stack or recursion (LIFO) |
| Order | Level by level | Deep first, then back up |
| Shortest path, unweighted | Yes, guaranteed | Not guaranteed |
| Extra memory | Grows with the widest level | Grows with the deepest path |
| Cycle detection | Possible | Natural, with back edges |
| Topological sort | Kahn's algorithm | Reverse finish order |
| Best for | Shortest path, levels, nearest node | Cycles, topological sort, all paths |

> **Note:** For a very wide and shallow graph BFS uses more memory, because a whole level sits in the queue. For a very deep and narrow graph DFS uses more, because of the long recursion stack.

## 8. Variations of BFS

The same queue loop solves many problems with small changes. These four come up most often.

### Disconnected graphs

One BFS only reaches nodes joined to the source. A **connected component** is a group of nodes that can all reach each other. To visit every node, loop over all nodes and start a new BFS from each one that is still unvisited. The number of starts is the number of components.

### Multi source BFS

Push several sources at the start, all with distance 0. BFS then spreads from all of them at once, and each node gets its distance to the **nearest** source. This solves questions like the distance to the nearest 0 in a grid or how long rot takes to spread.

### BFS on a grid

Each cell is a node and its neighbours are the cells up, down, left and right that are inside the grid and not walls. No adjacency list is needed. You compute the four neighbours on the fly. The distance to a cell is the fewest moves to reach it.

### 0-1 BFS

When every edge weighs either 0 or 1, use a **deque**, a queue you can push at both ends. A node reached across a 0 edge is pushed at the front, and a node reached across a 1 edge at the back. It still runs in O(V + E), faster than Dijkstra.

## 9. Time and Space Complexity

Here V is the number of nodes and E is the number of edges.

| Approach | Time | Space | Why |
|---|---|---|---|
| BFS, adjacency list | O(V + E) | O(V) | Each node pushed and popped once, each list read once |
| BFS, adjacency matrix | O(V²) | O(V) | Finding neighbours scans a full row of V cells |
| Naive, every path | Exponential | O(V) | The number of paths can explode with cycles |

Time: a node is marked when it is pushed, so it is pushed and popped at most once. That is O(V). When it is popped, its neighbour list is read once. All lists together hold 2E entries in an undirected graph and E in a directed one, which is O(E). Our graph needed 7 pops and 12 neighbour checks.

Space: the visited or dist array has V entries and the queue never holds more than V nodes, so the extra space is O(V). The adjacency list itself takes O(V + E) to store the graph.

## 10. Common Mistakes

These are the bugs beginners hit most often with BFS.

- **Marking visited on pop instead of on push.** With the edges 1-2, 1-3, 2-4, 3-4, node 4 is pushed by 2 and again by 3, so it is processed twice. Fix: mark a node the moment you push it.
- **Forgetting to mark the source.** Its neighbours then see it as new and push it back into the queue. Fix: set `visited[start] = true` (or `dist[start] = 0`) before the loop.
- **Using a slow or wrong queue.** Python `list.pop(0)` costs O(n) per pop and makes BFS O(V²), and popping from the back gives a deep first order that loses shortest paths. Fix: use a real FIFO queue such as `deque.popleft()`.
- **Using BFS on a weighted graph.** Fewer edges does not mean lower cost when weights differ. Fix: use Dijkstra, or 0-1 BFS when weights are only 0 and 1.
- **Missing disconnected parts.** One BFS never reaches nodes outside the source's component. Fix: loop over all nodes and start BFS from each unvisited one.
- **Wrong size with nodes numbered from 1.** `Graph(7)` for nodes 1 to 7 has no index 7 and crashes. Fix: create n + 1 slots, as `Graph(8)` does in the code.

## 11. When To Use It

Look for these signals in the problem statement.

- It asks for the **minimum number of steps**, moves, jumps or edges to reach something.
- Every move costs the same, as in an unweighted graph or a grid.
- It asks for things **level by level**, such as each level of a tree.
- It asks for the **nearest** target, or for how something spreads from many starts at once such as fire or rot.

![Decision chart: fewest steps with equal edge costs leads to BFS. Unequal costs lead to Dijkstra or 0-1 BFS](images/graphs-bfs/12-when-to-use-acdc37e5.png)

*Fewest steps with equal edge costs points to BFS.*

### Classic problems

- Binary Tree Level Order Traversal, LeetCode 102 (BFS by levels)
- Shortest Path in Binary Matrix, LeetCode 1091 (BFS on a grid)
- Rotting Oranges, LeetCode 994 (multi source BFS on a grid)
- 01 Matrix, LeetCode 542 (multi source BFS)
- Word Ladder, LeetCode 127 (words as nodes, one letter change as an edge)

## 12. Key Takeaways

- BFS visits a graph level by level from a source: distance 0, then 1, then 2 and so on.
- A queue drives it. Pop from the front and push new neighbours to the back, first in first out.
- Mark a node visited when you push it, so every node enters the queue only once.
- In an unweighted graph BFS first reaches every node by a shortest path, so `dist[neighbour] = dist[node] + 1` gives shortest distances.
- With an adjacency list it runs in O(V + E) time and O(V) extra space.
- Use it for fewest steps, level order, nearest target and multi source spreading. Use Dijkstra when edge weights differ.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Rotting Oranges](https://leetcode.com/problems/rotting-oranges/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/rotting-oranges.md) |
| 2 | [01 Matrix](https://leetcode.com/problems/01-matrix/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/01-matrix.md) |
| 3 | [Open the Lock](https://leetcode.com/problems/open-the-lock/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Queues/open-the-lock.md) |
| 4 | [Bus Routes](https://leetcode.com/problems/bus-routes/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/bus-routes.md) |
| 5 | [Word Ladder](https://leetcode.com/problems/word-ladder/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/word-ladder.md) |
