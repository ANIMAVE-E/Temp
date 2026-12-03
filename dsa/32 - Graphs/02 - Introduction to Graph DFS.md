# Introduction to Graph DFS

*Graphs › Depth First Search (DFS)*

Source: https://algorithmxlr8.io/dsa-topic/graphs-dfs

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/graphs-dfs-14cced382ce7546e3277.mp4)

[![Video lesson](images/graphs-dfs/video-poster.webp)](https://media.algorithmxlr8.io/dsa/graphs-dfs-14cced382ce7546e3277.mp4)

## Introduction

**Depth First Search (DFS)** is a way to visit every node of a graph by going as deep as possible along one path before backing up and trying the next path.

Think of exploring a maze. You pick a corridor and keep walking until you hit a dead end. Then you walk back to the last junction and try a corridor you have not taken yet.

DFS is one of the two basic ways to walk through a graph (the other is BFS). Many interview questions build on it. Cycle detection, connected components, topological sort and island problems all start from DFS.

In this doc you will learn why a graph walk needs a visited array and the one idea behind DFS. Then you will dry run the recursive and the stack based version, handle disconnected graphs, write the code and learn how to spot DFS in a question.

![Graph with edges 1-2, 1-3, 2-4, 4-5, 3-6 and 6-7 where DFS from 1 walks 1, 2, 4, 5 first](images/graphs-dfs/01-overview-f0275eed.png)

*DFS from 1 walks all the way down 1 → 2 → 4 → 5 before it tries 3.*

## 1. The Problem It Solves

A **graph** is a set of **nodes** (also called vertices) joined by **edges**. Two nodes joined by an edge are **neighbours**.

Here is the graph we will use through the whole doc. Node 1 is linked to 2 and 3. Node 2 is linked to 4 and node 4 to 5. Node 3 is linked to 6 and node 6 to 7. The edges are **undirected**, which means every edge can be walked both ways.

The task: starting from node 1, **visit every node you can reach exactly once**, and print them in the order you visit them.

### The naive way

The first idea is to just follow edges: from a node, walk to any neighbour, and keep going.

Try it from node 1. Walk to 2. Node 2 is linked to 1 and 4, and nothing stops us from picking 1. So we walk back to 1, then to 2 again, and so on forever.

![Walking 1 to 2 and back to 1 again without remembering visited nodes, which loops forever](images/graphs-dfs/02-no-visited-fd1d830a.png)

*Without memory, the walk bounces between 1 and 2 forever.*

### Why the naive way fails

An undirected edge always leads back to where you came from, and a graph can also contain **cycles** (a path that returns to its start). A walk that does not remember where it has been can loop forever or visit the same node many times.

We also need a rule for what to do at a dead end, like node 5, which has no new neighbours. Without that rule we never reach 3, 6 and 7.

## 2. The Core Idea

DFS fixes both problems with two simple rules.

First, keep a **visited** array. When you arrive at a node, mark it. Never enter a marked node again. This stops all loops.

Second, from the current node, go to the first unvisited neighbour and repeat from there. When a node has no unvisited neighbour left, **backtrack**: return to the node you came from and try its next neighbour.

![Decision: arrive at a node and mark it; if an unvisited neighbour is left go to it, else return to the node you came from](images/graphs-dfs/03-core-idea-93e1dd4e.png)

*Go deeper while you can, step back when you cannot.*

> 💡 **Mark a node the moment you arrive, go to an unvisited neighbour while one exists, and step back when none is left.**

Why does every reachable node get visited? A node is only left for good after all its neighbours have been checked. So if node A is visited and B is its neighbour, B is visited too. Following this along any path from the start reaches every node on it.

Why is every node visited only once? A node is entered only if it is not marked, and it is marked as soon as it is entered. So DFS does a fixed amount of work per node and per edge, which makes it fast.

## 3. How It Works

DFS needs the graph stored as an **adjacency list**: for each node, a list of its neighbours. The order inside each list decides which neighbour DFS tries first.

| Node | Neighbours (in order added) |
|---|---|
| 1 | 2, 3 |
| 2 | 1, 4 |
| 3 | 1, 6 |
| 4 | 2, 5 |
| 5 | 4 |
| 6 | 3, 7 |
| 7 | 6 |

### The four steps

- **Visit**: mark the current node as visited and process it (here, print it).
- **Go deeper**: for each neighbour in list order, if it is not visited, run DFS on it.
- **Backtrack**: when the loop over neighbours ends, return to the node that called you.
- **Restart**: if some nodes were never reached (a disconnected graph), start DFS again from any unvisited node.

### Recursion and the call stack

The easiest way to write "go deeper, then come back" is **recursion**: `dfs(node)` calls `dfs(neighbour)`. When the inner call returns, the outer call continues with its next neighbour.

Each call that has not finished waits on the **call stack**. A stack is **Last In, First Out (LIFO)**: the newest call finishes first. That is exactly backtracking: the deepest node finishes first.

![Call stack while DFS is at node 5: dfs(5) on top running, dfs(4), dfs(2) and dfs(1) waiting below](images/graphs-dfs/04-call-stack-b9e09bc9.png)

*When DFS reaches 5, the calls for 1, 2 and 4 wait underneath it.*

The stack always holds the path from the start node to the current node: 1, 2, 4, 5. When `dfs(5)` returns, `dfs(4)` is on top again, which is the backtrack step.

## 4. Step by Step Example

Run `dfs(1)` on our graph. Follow the adjacency lists from section 3 in order, and remember that a visited neighbour is skipped.

### Go deep from 1

Visit 1 and print it. Its first neighbour is 2, not visited, so call `dfs(2)`. Visit 2. Its neighbours are 1 (visited, skip) and 4, so call `dfs(4)`.

Visit 4. Its neighbours are 2 (visited, skip) and 5, so call `dfs(5)`. Visit 5. Its only neighbour 4 is visited. The output is 1 2 4 5.

![Nodes 1, 2 and 4 visited, node 5 current, nodes 3, 6, 7 not reached; output 1 2 4 5, call stack 1, 2, 4, 5](images/graphs-dfs/05-deep-35e3fdc1.png)

*DFS reaches the dead end 5 with 1, 2 and 4 still on the call stack.*

### Backtrack to 1 and try 3

Node 5 has nothing left, so `dfs(5)` returns to 4. Node 4 has no more neighbours, so it returns to 2. Node 2 is also done and returns to 1.

Back in `dfs(1)`, the loop moves to the next neighbour, 3. It is not visited, so call `dfs(3)` and print 3.

![Nodes 1, 2, 4, 5 visited, node 3 current, nodes 6 and 7 not reached; output 1 2 4 5 3](images/graphs-dfs/06-backtrack-02d61962.png)

*5, 4 and 2 finish, and DFS continues from 1 into 3.*

### Go deep from 3

From 3, neighbour 1 is visited, so go to 6 and print it. From 6, neighbour 3 is visited, so go to 7 and print it. Node 7 has only 6, which is visited.

Now 7, 6, 3 and finally 1 return. The call stack is empty and DFS is done.

![All nodes 1 to 7 visited, node 7 last; output 1 2 4 5 3 6 7](images/graphs-dfs/07-done-6e44c655.png)

*Every node reachable from 1 is visited once: 1 2 4 5 3 6 7.*

| Step | Running | What happens | Call stack | Output |
|---|---|---|---|---|
| 1 | dfs(1) | visit 1, go to 2 | 1 | 1 |
| 2 | dfs(2) | skip 1, go to 4 | 1, 2 | 1 2 |
| 3 | dfs(4) | skip 2, go to 5 | 1, 2, 4 | 1 2 4 |
| 4 | dfs(5) | skip 4, dead end | 1, 2, 4, 5 | 1 2 4 5 |
| 5 | back to dfs(1) | 5, 4, 2 return | 1 | 1 2 4 5 |
| 6 | dfs(3) | visit 3, skip 1, go to 6 | 1, 3 | 1 2 4 5 3 |
| 7 | dfs(6) | skip 3, go to 7 | 1, 3, 6 | 1 2 4 5 3 6 |
| 8 | dfs(7) | skip 6, dead end | 1, 3, 6, 7 | 1 2 4 5 3 6 7 |
| 9 | none | 7, 6, 3, 1 return | empty | 1 2 4 5 3 6 7 |

The final order is **1 2 4 5 3 6 7**. DFS went all the way down the branch through 2 before it touched 3.

## 5. Iterative DFS With a Stack

Recursion uses the call stack for us. We can also keep our own **explicit stack** and use a loop instead. This avoids running out of call stack space on very deep graphs.

### The rule

- Push the start node.
- Pop the top node. If it is already visited, skip it.
- Otherwise mark it, print it, and push every unvisited neighbour.
- Repeat until the stack is empty.

A node can be pushed twice, by two different neighbours, before it is popped. That is why the visited check happens when we pop.

### Dry run from 1

Pop 1, visit it, and push its neighbours 2 and then 3. Because a stack is LIFO, 3 sits on top and is popped next.

![Stack after popping 1: 2 at the bottom and 3 on top, popped next; output 1](images/graphs-dfs/08-stack-push-a6ab517a.png)

*Neighbours are pushed in list order, so the last one pushed, 3, comes out first.*

| Step | Pop | Push | Stack after (bottom → top) | Output |
|---|---|---|---|---|
| 1 | 1 | 2, 3 | 2, 3 | 1 |
| 2 | 3 | 6 | 2, 6 | 1 3 |
| 3 | 6 | 7 | 2, 7 | 1 3 6 |
| 4 | 7 | nothing | 2 | 1 3 6 7 |
| 5 | 2 | 4 | 4 | 1 3 6 7 2 |
| 6 | 4 | 5 | 5 | 1 3 6 7 2 4 |
| 7 | 5 | nothing | empty | 1 3 6 7 2 4 5 |

![Graph with 1 visited first, then 3, 6, 7, then 2, 4, 5; iterative order 1 3 6 7 2 4 5](images/graphs-dfs/09-iterative-order-fbe113cf.png)

*The stack version explores the 3 branch first: 1 3 6 7 2 4 5.*

The order is **1 3 6 7 2 4 5**, not 1 2 4 5 3 6 7. It is still a correct DFS: it goes all the way down one branch before the other. It just picks the last neighbour first.

> **Note:** To get the same order as the recursive version, push the neighbours in reverse order (3 first, then 2). Then 2 is on top and is popped first.

## 6. Disconnected Graphs

A **connected component** is a group of nodes that can all reach each other. A graph can have several components with no edge between them.

One `dfs(start)` call only visits the component that contains `start`. To visit every node we loop over all nodes and start a new DFS from each one that is still unvisited. Each new start finds exactly one new component.

Our code creates `Graph(8)`, which has nodes 0 to 7. The edges only use 1 to 7, so node 0 has no edges at all. It is a component of its own.

`dfsAll(1)` first runs `dfs(1)`, which prints 1 2 4 5 3 6 7. The loop then finds node 0 unvisited, runs `dfs(0)`, prints 0 and counts a second component.

![Component 1 with nodes 1 to 7 found by dfs(1) and component 2 with node 0 found by dfs(0); output 1 2 4 5 3 6 7 0, components = 2](images/graphs-dfs/10-components-7c73af59.png)

*Two DFS starts, two components: output 1 2 4 5 3 6 7 0.*

> 💡 **The number of times the outer loop starts a new DFS is the number of connected components.**

## 7. DFS Tree and Edge Types

The edges DFS uses to reach a new node are called **tree edges**. Together they form the **DFS tree**, rooted at the start node. With several components you get one tree per component, a **DFS forest**.

Our example graph has no cycle, so every edge is a tree edge. Now imagine one extra edge between 5 and 2, added after all the others. When DFS is at 5, it sees neighbour 2 already visited and still on the call stack. 2 is an **ancestor** of 5 (it lies on the path from the root to 5).

![Tree edges 1-2, 2-4, 4-5 and a dotted back edge from 5 to its ancestor 2](images/graphs-dfs/11-back-edge-97412209.png)

*An edge from a node to its ancestor is a back edge, and it closes the cycle 2 → 4 → 5 → 2.*

An edge to an ancestor is a **back edge**. A back edge means the graph has a **cycle**. In an undirected graph, ignore the edge to the node you just came from (the **parent**). That is the same edge walked backwards, not a cycle.

### Discovery and finish times

Keep a counter that goes up by one each time DFS enters or leaves a node. The **discovery time** is when a node is entered and the **finish time** is when all its neighbours are done.

| Node | Discovery | Finish |
|---|---|---|
| 1 | 1 | 14 |
| 2 | 2 | 7 |
| 4 | 3 | 6 |
| 5 | 4 | 5 |
| 3 | 8 | 13 |
| 6 | 9 | 12 |
| 7 | 10 | 11 |

A node finishes only after everything below it in the DFS tree finishes, so 5 finishes first and 1 last. In a directed graph with no cycle, listing nodes from the latest finish time to the earliest gives a **topological order**.

## 8. Code Implementation

The `Graph` class stores an adjacency list for `V` nodes. `addEdge` adds an undirected edge, `dfs` is the recursive DFS, `dfsAll` visits every node and returns the number of connected components, and `dfsIterative` is the stack version.

C# uses PascalCase method names. Python uses snake_case names. Go uses `NewGraph` to build the graph and exported names for the public methods.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <stack>
using namespace std;

class Graph {
private:
    vector<vector<int>> adj;
    int V;

public:
    Graph(int v) {
        V = v;
        adj.resize(v);
    }

    void addEdge(int u, int v) {
        adj[u].push_back(v);
        adj[v].push_back(u);
    }

    void dfs(int node, vector<bool>& visited) {
        visited[node] = true;
        cout << node << " ";
        for (int neighbour : adj[node]) {
            if (!visited[neighbour]) {
                dfs(neighbour, visited);
            }
        }
    }

    int dfsAll(int start) {
        vector<bool> visited(V, false);
        dfs(start, visited);
        int components = 1;
        for (int node = 0; node < V; node++) {
            if (!visited[node]) {
                dfs(node, visited);
                components++;
            }
        }
        return components;
    }

    void dfsIterative(int start) {
        vector<bool> visited(V, false);
        stack<int> st;
        st.push(start);
        while (!st.empty()) {
            int node = st.top();
            st.pop();
            if (visited[node]) {
                continue;
            }
            visited[node] = true;
            cout << node << " ";
            for (int neighbour : adj[node]) {
                if (!visited[neighbour]) {
                    st.push(neighbour);
                }
            }
        }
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

    int components = g.dfsAll(1);
    cout << "\ncomponents = " << components << "\n";
    g.dfsIterative(1);
    cout << "\n";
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

        int components = g.dfsAll(1);
        System.out.println();
        System.out.println("components = " + components);
        g.dfsIterative(1);
        System.out.println();
    }
}

class Graph {
    List<List<Integer>> adj;
    int V;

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

    void dfs(int node, boolean[] visited) {
        visited[node] = true;
        System.out.print(node + " ");
        for (int neighbour : adj.get(node)) {
            if (!visited[neighbour]) {
                dfs(neighbour, visited);
            }
        }
    }

    int dfsAll(int start) {
        boolean[] visited = new boolean[V];
        dfs(start, visited);
        int components = 1;
        for (int node = 0; node < V; node++) {
            if (!visited[node]) {
                dfs(node, visited);
                components++;
            }
        }
        return components;
    }

    void dfsIterative(int start) {
        boolean[] visited = new boolean[V];
        Deque<Integer> st = new ArrayDeque<>();
        st.push(start);
        while (!st.isEmpty()) {
            int node = st.pop();
            if (visited[node]) {
                continue;
            }
            visited[node] = true;
            System.out.print(node + " ");
            for (int neighbour : adj.get(node)) {
                if (!visited[neighbour]) {
                    st.push(neighbour);
                }
            }
        }
    }
}

```

**python**

```python
class Graph:
    def __init__(self, v):
        self.V = v
        self.adj = [[] for _ in range(v)]

    def add_edge(self, u, v):
        self.adj[u].append(v)
        self.adj[v].append(u)

    def dfs(self, node, visited):
        visited[node] = True
        print(node, end=" ")
        for neighbour in self.adj[node]:
            if not visited[neighbour]:
                self.dfs(neighbour, visited)

    def dfs_all(self, start):
        visited = [False] * self.V
        self.dfs(start, visited)
        components = 1
        for node in range(self.V):
            if not visited[node]:
                self.dfs(node, visited)
                components += 1
        return components

    def dfs_iterative(self, start):
        visited = [False] * self.V
        st = [start]
        while st:
            node = st.pop()
            if visited[node]:
                continue
            visited[node] = True
            print(node, end=" ")
            for neighbour in self.adj[node]:
                if not visited[neighbour]:
                    st.append(neighbour)


if __name__ == "__main__":
    g = Graph(8)
    g.add_edge(1, 2)
    g.add_edge(1, 3)
    g.add_edge(2, 4)
    g.add_edge(4, 5)
    g.add_edge(3, 6)
    g.add_edge(6, 7)

    components = g.dfs_all(1)
    print()
    print("components =", components)
    g.dfs_iterative(1)
    print()
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Graph
{
    private List<List<int>> adj;
    private int V;

    public Graph(int v)
    {
        V = v;
        adj = new List<List<int>>();
        for (int i = 0; i < v; i++)
        {
            adj.Add(new List<int>());
        }
    }

    public void AddEdge(int u, int v)
    {
        adj[u].Add(v);
        adj[v].Add(u);
    }

    public void Dfs(int node, bool[] visited)
    {
        visited[node] = true;
        Console.Write(node + " ");
        foreach (int neighbour in adj[node])
        {
            if (!visited[neighbour])
            {
                Dfs(neighbour, visited);
            }
        }
    }

    public int DfsAll(int start)
    {
        bool[] visited = new bool[V];
        Dfs(start, visited);
        int components = 1;
        for (int node = 0; node < V; node++)
        {
            if (!visited[node])
            {
                Dfs(node, visited);
                components++;
            }
        }
        return components;
    }

    public void DfsIterative(int start)
    {
        bool[] visited = new bool[V];
        Stack<int> st = new Stack<int>();
        st.Push(start);
        while (st.Count > 0)
        {
            int node = st.Pop();
            if (visited[node])
            {
                continue;
            }
            visited[node] = true;
            Console.Write(node + " ");
            foreach (int neighbour in adj[node])
            {
                if (!visited[neighbour])
                {
                    st.Push(neighbour);
                }
            }
        }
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

        int components = g.DfsAll(1);
        Console.WriteLine();
        Console.WriteLine("components = " + components);
        g.DfsIterative(1);
        Console.WriteLine();
    }
}
```

**go**

```go
package main

import "fmt"

type Graph struct {
	adj [][]int
	V   int
}

func NewGraph(v int) *Graph {
	return &Graph{adj: make([][]int, v), V: v}
}

func (g *Graph) AddEdge(u, v int) {
	g.adj[u] = append(g.adj[u], v)
	g.adj[v] = append(g.adj[v], u)
}

func (g *Graph) dfs(node int, visited []bool) {
	visited[node] = true
	fmt.Printf("%d ", node)
	for _, neighbour := range g.adj[node] {
		if !visited[neighbour] {
			g.dfs(neighbour, visited)
		}
	}
}

func (g *Graph) DfsAll(start int) int {
	visited := make([]bool, g.V)
	g.dfs(start, visited)
	components := 1
	for node := 0; node < g.V; node++ {
		if !visited[node] {
			g.dfs(node, visited)
			components++
		}
	}
	return components
}

func (g *Graph) DfsIterative(start int) {
	visited := make([]bool, g.V)
	st := []int{start}
	for len(st) > 0 {
		node := st[len(st)-1]
		st = st[:len(st)-1]
		if visited[node] {
			continue
		}
		visited[node] = true
		fmt.Printf("%d ", node)
		for _, neighbour := range g.adj[node] {
			if !visited[neighbour] {
				st = append(st, neighbour)
			}
		}
	}
}

func main() {
	g := NewGraph(8)
	g.AddEdge(1, 2)
	g.AddEdge(1, 3)
	g.AddEdge(2, 4)
	g.AddEdge(4, 5)
	g.AddEdge(3, 6)
	g.AddEdge(6, 7)

	components := g.DfsAll(1)
	fmt.Println()
	fmt.Println("components =", components)
	g.DfsIterative(1)
	fmt.Println()
}
```

- `visited[node] = true` comes first in `dfs`, before the loop. So the node can never be entered again from one of its own neighbours.
- The loop calls `dfs(neighbour, visited)` only for unvisited neighbours. When the loop ends the function returns. That return is the backtrack step.
- `dfsAll` creates one shared `visited` array, runs `dfs(start)`, then loops over all nodes. Every unvisited node starts a new DFS and adds one to `components`.
- In `dfsIterative` the visited check right after the pop skips copies of a node that was pushed twice.
- For a directed graph, remove the second line of `addEdge` so the edge is stored only from `u` to `v`.
- All five programs print three lines: `1 2 4 5 3 6 7 0`, `components = 2` and `1 3 6 7 2 4 5`. They match the dry runs.

## 9. Time and Space Complexity

Let V be the number of nodes and E the number of edges. Each node is visited once, and each node's neighbour list is scanned once, when that node is visited.

| Approach | Time | Space | Why |
|---|---|---|---|
| Recursive DFS, adjacency list | O(V + E) | O(V) | Each node once, each list once; visited array and call stack up to V |
| Iterative DFS, adjacency list | O(V + E) | O(V + E) | Same work; the stack can hold one entry per edge |
| DFS on adjacency matrix | O(V²) | O(V) | Each node scans a full row of V cells |

In an undirected graph each edge appears in two lists, so DFS checks 2E neighbours in total. In our graph E = 6, so there are 12 neighbour checks. That is still O(V + E).

The recursion depth equals the length of the current path. In the worst case, a graph shaped like one long line, it reaches V. Python stops at about 1000 nested calls by default, so very deep graphs need the iterative version.

## 10. Common Mistakes

These are the bugs beginners hit most often with DFS.

- **No visited array.** DFS bounces on an undirected edge or loops around a cycle forever. Fix: mark a node visited the moment you enter it.
- **Calling DFS only once on a disconnected graph.** Nodes in other components are never seen, like node 0 here. Fix: loop over all nodes and start DFS from each unvisited one.
- **Skipping the visited check on pop in iterative DFS.** A node pushed twice gets printed twice. Fix: after popping, continue if it is already visited.
- **Expecting both versions to give the same order.** The stack version prints 1 3 6 7 2 4 5. Fix: push neighbours in reverse order if the order must match.
- **Treating the parent as a cycle.** In an undirected graph the edge back to the parent is the same edge, not a back edge. Fix: pass the parent into `dfs` and skip it when looking for cycles.
- **Stack overflow on deep graphs.** A line of 100,000 nodes makes 100,000 nested calls. Fix: use the iterative version, or raise the limit in Python with `sys.setrecursionlimit`.

## 11. When To Use It

Look for these signals in the problem statement.

- Items are joined by links. It may be a graph, a tree, a grid of cells or a list of dependencies.
- You must visit **everything reachable** from a point, count groups (components or islands), or check if a path exists.
- You must detect a **cycle**, find an order of tasks with dependencies, or explore all paths and backtrack.
- You do not need the **shortest** path in steps. For that, BFS is the right tool.

![Decision: if nodes or cells are joined by links, use BFS when the fewest steps are needed and DFS otherwise](images/graphs-dfs/12-when-to-use-a223e461.png)

*First check for linked nodes, then check whether the fewest steps are needed.*

### Classic problems

- Number of Islands, LeetCode 200 (DFS on a grid, one DFS per island)
- Number of Provinces, LeetCode 547 (count connected components)
- Find if Path Exists in Graph, LeetCode 1971 (one DFS from the source)
- Course Schedule, LeetCode 207 (cycle detection in a directed graph)
- Clone Graph, LeetCode 133 (DFS with a map of copied nodes)

## 12. Key Takeaways

- DFS visits a graph by going as deep as possible along one path, then backtracking to try the next one.
- Mark a node visited the moment you enter it. This stops loops and makes every node visited exactly once.
- Recursion uses the call stack. It is LIFO, so backtracking comes for free. The iterative version uses an explicit stack.
- On our graph recursive DFS prints 1 2 4 5 3 6 7 and the stack version prints 1 3 6 7 2 4 5. Both are valid DFS orders.
- To cover a disconnected graph, start a new DFS from every unvisited node. The number of starts is the number of components.
- Time is O(V + E) with an adjacency list and O(V²) with a matrix. Space is O(V) for the visited array and recursion.
- Use DFS to check reachability, count components, find cycles and explore with backtracking. Use BFS when you need the fewest steps.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Number of Islands](https://leetcode.com/problems/number-of-islands/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/number-of-islands.md) |
| 2 | [All Paths From Source to Target](https://leetcode.com/problems/all-paths-from-source-to-target/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/all-paths-from-source-to-target.md) |
| 3 | [Clone Graph](https://leetcode.com/problems/clone-graph/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/clone-graph.md) |
| 4 | [Is Graph Bipartite?](https://leetcode.com/problems/is-graph-bipartite/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/is-graph-bipartite.md) |
| 5 | [Surrounded Regions](https://leetcode.com/problems/surrounded-regions/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/surrounded-regions.md) |
| 6 | [Pacific Atlantic Water Flow](https://leetcode.com/problems/pacific-atlantic-water-flow/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/pacific-atlantic-water-flow.md) |
| 7 | [Making A Large Island](https://leetcode.com/problems/making-a-large-island/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/making-a-large-island.md) |
