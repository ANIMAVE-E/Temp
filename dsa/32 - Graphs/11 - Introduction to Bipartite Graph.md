# Introduction to Bipartite Graph

*Graphs › Bipartite Graph*

> Graphs whose nodes split into two groups with edges only crossing between them

Source: https://algorithmxlr8.io/dsa-topic/graphs-bipartite-graph

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/graphs-bipartite-graph-8f2310ded55cfb020e55.mp4)

[![Video lesson](images/graphs-bipartite-graph/video-poster.webp)](https://media.algorithmxlr8.io/dsa/graphs-bipartite-graph-8f2310ded55cfb020e55.mp4)

## Introduction

A **bipartite graph** is a graph whose nodes can be split into two groups so that every edge joins a node of one group to a node of the other group. No edge stays inside a group.

Think of students and the courses they take. A student is linked to a course. Two students are never linked to each other directly and neither are two courses. Students sit on one side and courses on the other.

This shape comes up often in interviews. Questions about splitting people into two teams, or about pairs that must stay apart, are bipartite checks in disguise. It is also the starting point for matching problems such as giving jobs to workers.

By the end you will be able to test any graph for this property in one pass and explain why the test is correct.

![Nodes A, B and C in blue and nodes 1 and 2 in grey, with edges A-1, A-2, B-2 and C-1 that all cross between the groups](images/graphs-bipartite-graph/01-overview-5165d461.png)

*Letters form group U and numbers form group V. Every edge crosses.*

## 1. The Problem It Solves

The question is simple. Given an undirected graph, can we split its nodes into two groups so that no edge has both ends in the same group?

In an **undirected** graph an edge can be walked both ways. We write the edge between nodes 0 and 1 as 0-1.

Take a graph with 6 nodes numbered 0 to 5 and these 5 edges: 0-1, 0-3, 1-2, 2-3 and 4-5. We call it **graph 1** and use it through the whole doc.

### The Naive Way

Each node can go into group U or group V. That is 2 choices per node, so 6 nodes have 2⁶ = 64 possible splits.

For every split we read all 5 edges and check that each one crosses. In the worst case that is 64 × 5 = 320 edge checks for a tiny graph.

![6 nodes with 2 choices each give 64 splits, and 5 edges each give 320 edge checks](images/graphs-bipartite-graph/02-naive-b976acac.png)

*Trying every split: 64 splits × 5 edges = 320 checks.*

### Why the Naive Way Is Slow

Let E be the number of edges. With n nodes there are 2ⁿ splits and each one costs E checks, so the work is O(2ⁿ × E). For just 30 nodes that is more than a billion splits.

Most of those splits are hopeless from the start. If nodes 0 and 1 share an edge and both sit in U, every split that keeps them together fails. We need a way to stop guessing.

## 2. The Core Idea

Call the two groups colour 0 and colour 1. Splitting the nodes is now the same as **colouring** them so that the two ends of every edge get different colours. This is called a **two colouring**.

A **neighbour** of a node is any node joined to it by an edge. Here is the key observation. Once node 0 gets colour 0, its neighbours 1 and 3 have no choice. They must get colour 1.

Then node 2 is a neighbour of 1 and 3, so it must get colour 0. Nothing was guessed after the first node.

![Cycle 0, 1, 2, 3 where node 0 is blue, nodes 1 and 3 are grey and node 2 is blue, each edge marked must differ](images/graphs-bipartite-graph/03-core-idea-ec5ebdd1.png)

*One choice for node 0 forces every other colour in the cycle.*

> 💡 **Colour one node, then give every neighbour the opposite colour.** If an edge ever joins two nodes of the same colour, the graph is not bipartite.

Why is this enough? A **connected component** is a part of the graph where you can walk from any node to any other node. Inside one component the first choice decides every other colour.

So each component has only two possible colourings. One is the colouring we build and the other is the same one with the colours swapped. If ours has a clash, the swapped one has the same clash. So no valid split exists.

Instead of 2ⁿ guesses we make one pass over the graph. Each node is coloured once and each edge is checked from both ends.

## 3. Odd Cycles Decide Everything

A **cycle** is a path that starts and ends at the same node without repeating an edge. Its **length** is the number of edges in it.

A cycle of length k has k nodes. Walk around it from the first node and the colours must alternate 0, 1, 0, 1. When k is odd the last node lands on colour 0 again.

That last node is joined back to the first node, which also has colour 0. So the closing edge joins two equal colours.

When k is even the last node gets colour 1 and the cycle closes cleanly. The cycle 0, 1, 2, 3 in graph 1 has length 4, which is why it coloured without trouble.

![Triangle of A, B and C. A is blue and B is grey. C is red because the edge B-C joins colour 1 to colour 1](images/graphs-bipartite-graph/04-odd-cycle-9b11e538.png)

*In a triangle B and C both need colour 1, yet they share an edge.*

The smallest odd cycle is a triangle. Give A colour 0. B and C are both neighbours of A, so both get colour 1. But B and C are also joined, and that edge now has colour 1 at both ends.

> 💡 **A graph is bipartite if and only if it has no cycle of odd length.**

The other direction is also true. If the graph has no odd cycle, the colouring never clashes. So the colouring test and the odd cycle test always give the same answer.

> **Note:** Trees have no cycles at all, so they are always bipartite. A graph with no edges is bipartite too. A **self loop** is an edge from a node to itself. It is a cycle of length 1, so it makes the graph non bipartite.

## 4. How It Works

We colour the graph with **BFS** (breadth first search). BFS visits nodes level by level using a **queue**, which is first in first out. We push at the back and pop from the front.

We keep an array `color` of size n. `color[u] = -1` means node u has no colour yet. Otherwise it holds 0 or 1.

### The Rules

- Pick a node with `color = -1`. Give it colour 0 and push it.
- Pop a node `u` and look at each neighbour `v`.
- If `v` has no colour, give it the opposite colour `color[u] ^ 1` and push it.
- If `v` already has the same colour as `u`, stop and return false.
- If `v` has the other colour, the edge is fine and nothing happens.

`color[u] ^ 1` is XOR with 1. It turns 0 into 1 and 1 into 0, so it always gives the opposite colour.

![Level 0 has colour 0, level 1 has colour 1 and level 2 has colour 0, each one edge further from the start](images/graphs-bipartite-graph/05-levels-96e5ab3a.png)

*BFS levels alternate colours: 0, 1, 0 and so on.*

BFS moves out one level at a time and each level is one edge further from the start. So the colours simply alternate by level. Even levels get colour 0 and odd levels get colour 1.

### Every Component Needs Its Own Start

One BFS only reaches the component of its start node. In graph 1 the edge 4-5 is not connected to node 0 at all, so a BFS from 0 never sees it.

So an outer loop runs over every node. Whenever it finds a node with `color = -1`, it starts a new BFS from there. The graph is bipartite only if every component is.

> **Note:** Without the outer loop a component that the first BFS never reaches goes unchecked. If that component has an odd cycle, the function wrongly returns true.

## 5. Step by Step Example

Let us run the BFS check on graph 1. We add the edges in the order 0-1, 0-3, 1-2, 2-3 and 4-5. Each edge goes into the neighbour lists of both its ends.

| Node | Neighbours |
|---|---|
| 0 | 1, 3 |
| 1 | 0, 2 |
| 2 | 1, 3 |
| 3 | 0, 2 |
| 4 | 5 |
| 5 | 4 |

In the pictures blue means colour 0 and grey means colour 1. White means no colour yet.

![Graph 1 with the cycle 0, 1, 2, 3 and a separate edge 4-5, all nodes white](images/graphs-bipartite-graph/06-example-graph-59e24e7b.png)

*Graph 1 has 6 nodes, 5 edges and two components.*

### Start at Node 0

The outer loop starts with node 0. It has no colour, so set `color[0] = 0` and push it. The queue is `[0]`.

![Node 0 is blue and all other nodes are white, queue = 0](images/graphs-bipartite-graph/07-start-4ea205f0.png)

*Node 0 gets colour 0 and waits in the queue.*

### Pop Node 0

Pop 0. Its neighbours are 1 and 3. Neither has a colour, so both get `0 ^ 1 = 1` and join the queue. The queue is `[1, 3]`.

![Node 0 is blue and nodes 1 and 3 are grey. Nodes 2, 4 and 5 are white and queue = 1, 3](images/graphs-bipartite-graph/08-pop-0-6850e2a8.png)

*Pop 0: nodes 1 and 3 get colour 1.*

### Pop Node 1

Pop 1. Neighbour 0 has colour 0 and node 1 has colour 1, so that edge is fine. Neighbour 2 has no colour, so it gets `1 ^ 1 = 0` and joins the queue. The queue is `[3, 2]`.

![Nodes 0 and 2 are blue and nodes 1 and 3 are grey. Nodes 4 and 5 are white and queue = 3, 2](images/graphs-bipartite-graph/09-pop-1-3aafff38.png)

*Pop 1: the edge to 0 is fine and node 2 gets colour 0.*

### Pop Nodes 3 and 2

Pop 3, which has colour 1. Its neighbours 0 and 2 both have colour 0, so both edges are fine. Nothing is pushed and the queue is `[2]`.

Pop 2, which has colour 0. Its neighbours 1 and 3 both have colour 1. Both edges are fine and the queue is empty. The first component is done.

### The Second Component

The outer loop moves on. Nodes 1, 2 and 3 already have colours, so they are skipped. Node 4 has none, so a new BFS starts there with `color[4] = 0`.

Pop 4. Neighbour 5 gets colour 1 and is pushed. Pop 5. Its neighbour 4 has colour 0, which is fine. The queue is empty and the outer loop finds nothing left to start.

![Nodes 0, 2 and 4 blue and nodes 1, 3 and 5 grey, with the result bipartite = true](images/graphs-bipartite-graph/10-done-3489d91f.png)

*Every edge joins blue to grey, so graph 1 is bipartite.*

| Step | Pop | Neighbours | What happens | Queue after | color |
|---|---|---|---|---|---|
| 0 | none | none | start BFS at 0, color[0] = 0 | [0] | [0, -1, -1, -1, -1, -1] |
| 1 | 0 | 1, 3 | 1 and 3 get colour 1 | [1, 3] | [0, 1, -1, 1, -1, -1] |
| 2 | 1 | 0, 2 | 0 is fine, 2 gets colour 0 | [3, 2] | [0, 1, 0, 1, -1, -1] |
| 3 | 3 | 0, 2 | both fine | [2] | [0, 1, 0, 1, -1, -1] |
| 4 | 2 | 1, 3 | both fine | [ ] | [0, 1, 0, 1, -1, -1] |
| 5 | none | none | start BFS at 4, color[4] = 0 | [4] | [0, 1, 0, 1, 0, -1] |
| 6 | 4 | 5 | 5 gets colour 1 | [5] | [0, 1, 0, 1, 0, 1] |
| 7 | 5 | 4 | 4 is fine | [ ] | [0, 1, 0, 1, 0, 1] |

No edge ever joined two equal colours, so the answer is **true**. The two groups are colour 0 = {0, 2, 4} and colour 1 = {1, 3, 5}.

Each node was popped once, 6 pops in total. The neighbour lists held 10 entries. That is 2 × 5 edges, because each undirected edge sits in two lists.

## 6. When the Check Fails

Now add one more edge 0-2 to graph 1 and call the result **graph 2**. The neighbours of 0 become 1, 3, 2 and the neighbours of 2 become 1, 3, 0.

Start at 0 with colour 0 as before. Pop 0. Its neighbours 1, 3 and 2 have no colour, so all three get colour 1. The queue is `[1, 3, 2]`.

Pop 1, which has colour 1. Neighbour 0 has colour 0, which is fine. Neighbour 2 also has colour 1. The edge 1-2 joins two equal colours, so the function returns **false** right away.

![Graph 2: node 0 blue, node 3 grey, nodes 1 and 2 red with the edge between them marked clash](images/graphs-bipartite-graph/11-clash-4f1318a1.png)

*Pop 1: nodes 1 and 2 share colour 1 across an edge.*

| Step | Pop | Neighbours | What happens | Queue after |
|---|---|---|---|---|
| 0 | none | none | start BFS at 0, color[0] = 0 | [0] |
| 1 | 0 | 1, 3, 2 | all three get colour 1 | [1, 3, 2] |
| 2 | 1 | 0, 2 | 0 is fine, 2 has colour 1 too, return false | stopped |

The clash comes from the triangle 0, 1, 2. It is a cycle of length 3, which is odd, exactly as section 3 says. Nodes 4 and 5 are never looked at because the answer is already known.

> **Note:** The check tells you that an odd cycle exists but not where it is. To print the cycle, also keep a parent array in BFS. Then walk back from both ends of the clashing edge until the two paths meet.

## 7. Checking with DFS

**DFS** (depth first search) works just as well. It goes as deep as it can along one path before coming back. Here it is a recursive function `dfs(u, c, adj, color)` that gives node `u` the colour `c`.

- Set `color[u] = c`.
- For a neighbour `v` with no colour, call `dfs(v, c ^ 1, adj, color)`. If that call returns false, return false.
- For a neighbour `v` that already has colour `c`, return false.
- If every neighbour is fine, return true.

A driver function `isBipartiteDfs` runs the same outer loop as before. It calls `dfs(start, 0, adj, color)` on every node that has no colour yet.

### DFS on Graph 1

| Call | Colour given | Neighbours | What happens |
|---|---|---|---|
| dfs(0, 0) | color[0] = 0 | 1, 3 | 1 has no colour, call dfs(1, 1) |
| dfs(1, 1) | color[1] = 1 | 0, 2 | 0 is fine, call dfs(2, 0) |
| dfs(2, 0) | color[2] = 0 | 1, 3 | 1 is fine, call dfs(3, 1) |
| dfs(3, 1) | color[3] = 1 | 0, 2 | both fine, return true |
| dfs(4, 0) | color[4] = 0 | 5 | 5 has no colour, call dfs(5, 1) |
| dfs(5, 1) | color[5] = 1 | 4 | 4 is fine, return true |

After `dfs(3, 1)` returns, the calls for 2 and 1 have nothing left to check. Back in `dfs(0, 0)` neighbour 3 now has colour 1, which is fine. The outer loop then starts `dfs(4, 0)` for the second component.

The final colours are the same as with BFS: `[0, 1, 0, 1, 0, 1]`. The answer is true.

On graph 2 DFS also finds a clash, but on a different edge. It colours 0, 1, 2 and 3 as 0, 1, 0 and 1. Then `dfs(2, 0)` reaches its last neighbour 0 and finds colour 0 at both ends of the edge 2-0. That edge is also on the triangle 0, 1, 2.

> **Note:** DFS recursion can go as deep as the number of nodes. On a long chain of 10⁵ nodes this can overflow the call stack. For very large graphs use the BFS version or DFS with your own stack.

## 8. Code Implementation

`addEdge` adds an undirected edge. `isBipartite` runs the BFS check over every component and returns true or false. `isBipartiteDfs` does the same check with the recursive `dfs` helper.

C# uses PascalCase names (`IsBipartite`, `Dfs`) and Python uses snake_case names (`is_bipartite`, `add_edge`). The main function checks graph 1, adds the edge 0-2 to make graph 2 and checks again.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <queue>
using namespace std;

void addEdge(vector<vector<int>>& adj, int u, int v) {
    adj[u].push_back(v);
    adj[v].push_back(u);
}

bool isBipartite(vector<vector<int>>& adj, int n) {
    vector<int> color(n, -1);
    for (int start = 0; start < n; start++) {
        if (color[start] != -1) {
            continue;
        }
        queue<int> q;
        q.push(start);
        color[start] = 0;
        while (!q.empty()) {
            int u = q.front();
            q.pop();
            for (int v : adj[u]) {
                if (color[v] == -1) {
                    color[v] = color[u] ^ 1;
                    q.push(v);
                } else if (color[v] == color[u]) {
                    return false;
                }
            }
        }
    }
    return true;
}

bool dfs(int u, int c, vector<vector<int>>& adj, vector<int>& color) {
    color[u] = c;
    for (int v : adj[u]) {
        if (color[v] == -1) {
            if (!dfs(v, c ^ 1, adj, color)) {
                return false;
            }
        } else if (color[v] == c) {
            return false;
        }
    }
    return true;
}

bool isBipartiteDfs(vector<vector<int>>& adj, int n) {
    vector<int> color(n, -1);
    for (int start = 0; start < n; start++) {
        if (color[start] == -1 && !dfs(start, 0, adj, color)) {
            return false;
        }
    }
    return true;
}

int main() {
    int n = 6;
    vector<vector<int>> adj(n);
    addEdge(adj, 0, 1);
    addEdge(adj, 0, 3);
    addEdge(adj, 1, 2);
    addEdge(adj, 2, 3);
    addEdge(adj, 4, 5);
    cout << boolalpha;
    cout << "Graph 1 with BFS: " << isBipartite(adj, n) << "\n";
    cout << "Graph 1 with DFS: " << isBipartiteDfs(adj, n) << "\n";
    addEdge(adj, 0, 2);
    cout << "Graph 2 with BFS: " << isBipartite(adj, n) << "\n";
    cout << "Graph 2 with DFS: " << isBipartiteDfs(adj, n) << "\n";
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static void addEdge(List<List<Integer>> adj, int u, int v) {
        adj.get(u).add(v);
        adj.get(v).add(u);
    }

    static boolean isBipartite(List<List<Integer>> adj, int n) {
        int[] color = new int[n];
        Arrays.fill(color, -1);
        for (int start = 0; start < n; start++) {
            if (color[start] != -1) {
                continue;
            }
            Queue<Integer> q = new LinkedList<>();
            q.add(start);
            color[start] = 0;
            while (!q.isEmpty()) {
                int u = q.poll();
                for (int v : adj.get(u)) {
                    if (color[v] == -1) {
                        color[v] = color[u] ^ 1;
                        q.add(v);
                    } else if (color[v] == color[u]) {
                        return false;
                    }
                }
            }
        }
        return true;
    }

    static boolean dfs(int u, int c, List<List<Integer>> adj, int[] color) {
        color[u] = c;
        for (int v : adj.get(u)) {
            if (color[v] == -1) {
                if (!dfs(v, c ^ 1, adj, color)) {
                    return false;
                }
            } else if (color[v] == c) {
                return false;
            }
        }
        return true;
    }

    static boolean isBipartiteDfs(List<List<Integer>> adj, int n) {
        int[] color = new int[n];
        Arrays.fill(color, -1);
        for (int start = 0; start < n; start++) {
            if (color[start] == -1 && !dfs(start, 0, adj, color)) {
                return false;
            }
        }
        return true;
    }

    public static void main(String[] args) {
        int n = 6;
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i < n; i++) {
            adj.add(new ArrayList<>());
        }
        addEdge(adj, 0, 1);
        addEdge(adj, 0, 3);
        addEdge(adj, 1, 2);
        addEdge(adj, 2, 3);
        addEdge(adj, 4, 5);
        System.out.println("Graph 1 with BFS: " + isBipartite(adj, n));
        System.out.println("Graph 1 with DFS: " + isBipartiteDfs(adj, n));
        addEdge(adj, 0, 2);
        System.out.println("Graph 2 with BFS: " + isBipartite(adj, n));
        System.out.println("Graph 2 with DFS: " + isBipartiteDfs(adj, n));
    }
}

```

**python**

```python
from collections import deque


def add_edge(adj, u, v):
    adj[u].append(v)
    adj[v].append(u)


def is_bipartite(adj, n):
    color = [-1] * n
    for start in range(n):
        if color[start] != -1:
            continue
        q = deque([start])
        color[start] = 0
        while q:
            u = q.popleft()
            for v in adj[u]:
                if color[v] == -1:
                    color[v] = color[u] ^ 1
                    q.append(v)
                elif color[v] == color[u]:
                    return False
    return True


def dfs(u, c, adj, color):
    color[u] = c
    for v in adj[u]:
        if color[v] == -1:
            if not dfs(v, c ^ 1, adj, color):
                return False
        elif color[v] == c:
            return False
    return True


def is_bipartite_dfs(adj, n):
    color = [-1] * n
    for start in range(n):
        if color[start] == -1 and not dfs(start, 0, adj, color):
            return False
    return True


if __name__ == "__main__":
    n = 6
    adj = [[] for _ in range(n)]
    add_edge(adj, 0, 1)
    add_edge(adj, 0, 3)
    add_edge(adj, 1, 2)
    add_edge(adj, 2, 3)
    add_edge(adj, 4, 5)
    print("Graph 1 with BFS:", str(is_bipartite(adj, n)).lower())
    print("Graph 1 with DFS:", str(is_bipartite_dfs(adj, n)).lower())
    add_edge(adj, 0, 2)
    print("Graph 2 with BFS:", str(is_bipartite(adj, n)).lower())
    print("Graph 2 with DFS:", str(is_bipartite_dfs(adj, n)).lower())

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static void AddEdge(List<List<int>> adj, int u, int v)
    {
        adj[u].Add(v);
        adj[v].Add(u);
    }

    static bool IsBipartite(List<List<int>> adj, int n)
    {
        int[] color = new int[n];
        Array.Fill(color, -1);
        for (int start = 0; start < n; start++)
        {
            if (color[start] != -1)
            {
                continue;
            }
            Queue<int> q = new Queue<int>();
            q.Enqueue(start);
            color[start] = 0;
            while (q.Count > 0)
            {
                int u = q.Dequeue();
                foreach (int v in adj[u])
                {
                    if (color[v] == -1)
                    {
                        color[v] = color[u] ^ 1;
                        q.Enqueue(v);
                    }
                    else if (color[v] == color[u])
                    {
                        return false;
                    }
                }
            }
        }
        return true;
    }

    static bool Dfs(int u, int c, List<List<int>> adj, int[] color)
    {
        color[u] = c;
        foreach (int v in adj[u])
        {
            if (color[v] == -1)
            {
                if (!Dfs(v, c ^ 1, adj, color))
                {
                    return false;
                }
            }
            else if (color[v] == c)
            {
                return false;
            }
        }
        return true;
    }

    static bool IsBipartiteDfs(List<List<int>> adj, int n)
    {
        int[] color = new int[n];
        Array.Fill(color, -1);
        for (int start = 0; start < n; start++)
        {
            if (color[start] == -1 && !Dfs(start, 0, adj, color))
            {
                return false;
            }
        }
        return true;
    }

    static string Show(bool value)
    {
        return value ? "true" : "false";
    }

    static void Main()
    {
        int n = 6;
        List<List<int>> adj = new List<List<int>>();
        for (int i = 0; i < n; i++)
        {
            adj.Add(new List<int>());
        }
        AddEdge(adj, 0, 1);
        AddEdge(adj, 0, 3);
        AddEdge(adj, 1, 2);
        AddEdge(adj, 2, 3);
        AddEdge(adj, 4, 5);
        Console.WriteLine("Graph 1 with BFS: " + Show(IsBipartite(adj, n)));
        Console.WriteLine("Graph 1 with DFS: " + Show(IsBipartiteDfs(adj, n)));
        AddEdge(adj, 0, 2);
        Console.WriteLine("Graph 2 with BFS: " + Show(IsBipartite(adj, n)));
        Console.WriteLine("Graph 2 with DFS: " + Show(IsBipartiteDfs(adj, n)));
    }
}

```

**go**

```go
package main

import "fmt"

func addEdge(adj [][]int, u, v int) {
	adj[u] = append(adj[u], v)
	adj[v] = append(adj[v], u)
}

func isBipartite(adj [][]int, n int) bool {
	color := make([]int, n)
	for i := range color {
		color[i] = -1
	}
	for start := 0; start < n; start++ {
		if color[start] != -1 {
			continue
		}
		q := []int{start}
		color[start] = 0
		for len(q) > 0 {
			u := q[0]
			q = q[1:]
			for _, v := range adj[u] {
				if color[v] == -1 {
					color[v] = color[u] ^ 1
					q = append(q, v)
				} else if color[v] == color[u] {
					return false
				}
			}
		}
	}
	return true
}

func dfs(u, c int, adj [][]int, color []int) bool {
	color[u] = c
	for _, v := range adj[u] {
		if color[v] == -1 {
			if !dfs(v, c^1, adj, color) {
				return false
			}
		} else if color[v] == c {
			return false
		}
	}
	return true
}

func isBipartiteDfs(adj [][]int, n int) bool {
	color := make([]int, n)
	for i := range color {
		color[i] = -1
	}
	for start := 0; start < n; start++ {
		if color[start] == -1 && !dfs(start, 0, adj, color) {
			return false
		}
	}
	return true
}

func main() {
	n := 6
	adj := make([][]int, n)
	addEdge(adj, 0, 1)
	addEdge(adj, 0, 3)
	addEdge(adj, 1, 2)
	addEdge(adj, 2, 3)
	addEdge(adj, 4, 5)
	fmt.Println("Graph 1 with BFS:", isBipartite(adj, n))
	fmt.Println("Graph 1 with DFS:", isBipartiteDfs(adj, n))
	addEdge(adj, 0, 2)
	fmt.Println("Graph 2 with BFS:", isBipartite(adj, n))
	fmt.Println("Graph 2 with DFS:", isBipartiteDfs(adj, n))
}

```

The program prints true for graph 1 with both methods and false for graph 2 with both methods.

- `color` starts with -1 for every node, which means no colour yet.
- The outer `for` loop skips nodes that already have a colour. It starts a fresh BFS from each node that does not, and this is what covers every component.
- `color[v] = color[u] ^ 1` colours the neighbour at the moment it is pushed. So no node is ever pushed twice.
- The `else if` branch (`elif` in Python) is the clash. Both ends of one edge share a colour, so an odd cycle exists and we return false.
- When a neighbour already has the other colour, neither branch runs. That edge is fine.
- `dfs` returns false as soon as a deeper call returns false. The clash travels all the way up to `isBipartiteDfs`.
- In Go the queue is a slice. `q[0]` is the front and `q = q[1:]` removes it.

## 9. Time and Space Complexity

V is the number of nodes and E is the number of edges. Every node gets a colour once and is popped once. Every edge is looked at twice, once from each end.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive, try every split | O(2ⁿ × E) | O(n) | 2ⁿ splits and every edge checked for each |
| BFS colouring | O(V + E) | O(V) | Each node popped once, each list read once |
| DFS colouring | O(V + E) | O(V) | Each node coloured once, recursion up to V deep |

The extra space is the `color` array plus the queue, and each holds at most V items. DFS uses the call stack instead of the queue.

The adjacency list takes O(V + E) space. It is the input, so we do not count it as extra.

This is the same cost as a plain BFS or DFS. The colour check adds only O(1) work per edge.

## 10. Common Mistakes

These are the bugs beginners hit most often in a bipartite check.

- **Running BFS only from node 0.** Other components are never checked and an odd cycle there is missed. Fix: loop over every node and start a new BFS from each node with no colour.
- **Using a plain visited array.** Visited tells you a node was seen but not which side it is on. Fix: store the colour itself and use -1 for not seen.
- **Colouring a node when it is popped.** Until a node is popped it looks uncoloured, so it can be pushed again and again. Fix: set `color[v]` at the moment you push `v`.
- **Never comparing colours.** Some code only handles `color[v] == -1`, so every graph looks bipartite. Fix: return false when `color[v] == color[u]`.
- **Adding edges in one direction only.** Bipartite is about the undirected shape. Fix: add every edge to the lists of both its ends.
- **Deep recursion in DFS.** A long chain of nodes can overflow the call stack. Fix: use the BFS version for big inputs.

## 11. When To Use It

Look for these signals in the problem statement.

- You must split people or items into **two groups** or two teams.
- Some pairs **must not** be in the same group, such as people who dislike each other.
- The question asks if the nodes can be coloured with **two colours** so that no edge joins equal colours.
- The question asks if an undirected graph has an **odd cycle**.
- Two kinds of things only link across, like workers and jobs, and you must pair them up. That is **bipartite matching**, which needs this structure first.

![Decision: if items must be split into two groups and some pairs must be in different groups, add an edge per pair and two colour the graph](images/graphs-bipartite-graph/12-when-to-use-354b1cce.png)

*Two groups plus pairs that must be apart point to a two colouring.*

### Classic Problems

- Is Graph Bipartite, LeetCode 785 (the check from this doc)
- Possible Bipartition, LeetCode 886 (people who dislike each other go into different groups)
- Divide Nodes Into the Maximum Number of Groups, LeetCode 2493 (bipartite check first, then BFS per component)
- Maximum bipartite matching, such as assigning workers to jobs
- Detecting an odd cycle in an undirected graph

## 12. Key Takeaways

- A bipartite graph splits its nodes into two groups so that every edge crosses between them.
- Bipartite means two colourable. The two ends of every edge get different colours.
- Colour one node, then give each neighbour the opposite colour with `color[u] ^ 1`. An edge with the same colour at both ends means the answer is false.
- A graph is bipartite if and only if it has no odd cycle. Trees and even cycles are always fine.
- Loop over every node so that every component gets its own BFS or DFS.
- The check runs in O(V + E) time and O(V) extra space, the same as one BFS or DFS.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Is Graph Bipartite?](https://leetcode.com/problems/is-graph-bipartite/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/is-graph-bipartite.md) |
| 2 | [Possible Bipartition](https://leetcode.com/problems/possible-bipartition/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/possible-bipartition.md) |
