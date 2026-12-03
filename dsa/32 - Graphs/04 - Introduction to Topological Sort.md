# Introduction to Topological Sort

*Graphs › Topological Sort*

Source: https://algorithmxlr8.io/dsa-topic/graphs-topological-sort

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/graphs-topological-sort-8d1ea4c6ec1a33092b6b.mp4)

[![Video lesson](images/graphs-topological-sort/video-poster.webp)](https://media.algorithmxlr8.io/dsa/graphs-topological-sort-8d1ea4c6ec1a33092b6b.mp4)

## Introduction

**Topological sort** lines up the nodes of a directed graph so that every arrow points forward. If there is an edge A → B, then A comes before B in the order.

Think of getting ready in the morning. You put on socks before shoes and you brush your teeth before breakfast. Some tasks have no rule between them, but every before rule must hold. Topological sort finds an order that respects all such rules.

Build tools, package managers and course planners all depend on it. In interviews it is the base of problems like Course Schedule and Alien Dictionary. It runs in O(V + E) time, where V is the number of nodes and E is the number of edges.

By the end you will be able to sort any dependency graph by hand and in code, and tell when a cycle makes it impossible.

![Six tasks A to F joined by before arrows. One valid order is A B C D E F](images/graphs-topological-sort/01-overview-f0841b24.png)

*Every arrow points from an earlier task to a later one.*

## 1. The Problem It Solves

We start with a small graph of 6 tasks. Each arrow means **must happen before**. The edges are `A → B`, `A → C`, `B → D`, `C → E`, `D → F` and `E → F`.

A graph whose edges have a direction is called a **directed graph**. We want a list of all 6 tasks where every arrow goes from an earlier task to a later one. Such a list is called a **topological order**.

### The Naive Way

The first idea is to try every possible order of the tasks. For each order we check every edge and see if its start comes before its end.

The order `A, D, B, C, E, F` fails. The edge B → D needs B first, but D comes before B. The order `A, B, D, C, E, F` passes all 6 checks.

![One order fails because D comes before B, the next order passes all 6 edges, and there are 720 orders to try](images/graphs-topological-sort/02-brute-force-ad748bb5.png)

*The naive way tries orders one by one and checks every edge.*

### Why the Naive Way Is Slow

With V tasks there are V! possible orders. Checking one order costs E steps, so the total work is O(V! × E).

For 6 tasks that is 720 orders, which is fine. For 20 tasks it is about 2.4 × 10¹⁸ orders. No computer can finish that.

A smarter guess is to scan the whole graph again and again for a task with nothing pending. Each round still rescans every edge, so it costs about O(V × (V + E)). We want O(V + E).

## 2. The Core Idea

The **in-degree** of a node is the number of arrows coming into it. In our graph A has in-degree 0 and F has in-degree 2. Every other task has in-degree 1.

![The A to F graph with in-degrees: A 0, B 1, C 1, D 1, E 1 and F 2](images/graphs-topological-sort/03-in-degree-14ea5d59.png)

*Only A has no arrow coming in, so A can go first.*

A node with in-degree 0 has nothing that must come before it. So it is safe to put it first.

After we place A, we remove its outgoing arrows. B and C lose their only incoming arrow and their in-degree becomes 0. Now they are free to go next.

![A is placed and its two arrows are removed, so B and C now have in-degree 0](images/graphs-topological-sort/04-core-idea-a9e236b8.png)

*Removing A's arrows frees B and C.*

> 💡 **Pick any node with in-degree 0, add it to the order, remove its outgoing edges and repeat.**

Why is the order always correct? A node reaches in-degree 0 only after every node pointing to it has been placed. So every arrow into a node starts at a node that is already earlier in the order.

Why do we never get stuck? A **DAG** (directed acyclic graph) is a directed graph with no cycle. If every node in a DAG had an incoming arrow, you could walk backwards along arrows forever. With a limited number of nodes you would meet some node twice, and that is a cycle.

So every DAG has at least one node with in-degree 0. Removing a node cannot create a cycle, so the rest is still a DAG. Until the graph is empty there is always a free node.

> **Note:** A topological order is **not unique**. After A both B and C are free, so `A, B, C, D, E, F` and `A, C, E, B, D, F` are both valid.

## 3. Why It Needs a DAG

A **cycle** is a path of arrows that comes back to where it started. Take A → B → C → A.

A must come before B and B must come before C. But C must also come before A. That means A has to come before itself, and no order can do that.

![Cycle A to B to C to A where every node has in-degree 1](images/graphs-topological-sort/05-cycle-732fd6fa.png)

*In a cycle no node is free, so there is no place to start.*

In-degrees show the same thing. Every node in the cycle has in-degree 1, so the algorithm never finds a free node to start from.

> 💡 **A topological order exists only for a DAG.** If the graph has a cycle, no valid order exists.

This gives us a cycle check for free. If the algorithm stops before placing all V nodes, the leftover nodes are part of a cycle or depend on one.

## 4. Kahn's Algorithm

**Kahn's algorithm** is the core idea written as code. It keeps the free nodes in a **queue**. A queue is a line where the first node added is the first one taken out.

BFS (breadth first search) also works with a queue, so Kahn's algorithm is often called the BFS based method.

![Flow of Kahn's algorithm. Pop nodes and lower neighbour counts until the queue is empty. Then check if all V nodes were placed](images/graphs-topological-sort/06-kahn-flow-3a2e3e3e.png)

*Kahn's algorithm loops until the queue is empty, then checks the count.*

- **Count in-degrees.** For every edge u → v add 1 to `inDegree[v]`.
- **Start the queue.** Push every node whose in-degree is 0.
- **Pop and place.** Take the front node out of the queue and append it to `result`.
- **Update neighbours.** For each neighbour of that node subtract 1 from its in-degree. This is how we remove the edge.
- **Push new free nodes.** If a neighbour's in-degree becomes 0, push it into the queue.
- **Check for a cycle.** When the queue is empty, compare the size of `result` with V. If it is smaller, the graph has a cycle.

> **Note:** Kahn's algorithm never deletes edges from the graph. It only lowers numbers in `inDegree`, and that has the same effect as removing the edges.

## 5. Step by Step Example

Now a graph with 6 nodes numbered 0 to 5. Its edges are `5 → 2`, `5 → 0`, `4 → 0`, `4 → 1`, `2 → 3` and `3 → 1`. The code section uses the same graph.

The graph is stored as an **adjacency list**. For each node it keeps the list of nodes its arrows point to, in the order the edges were added. So `adj[5] = [2, 0]` and `adj[4] = [0, 1]`.

### Count the In-Degrees

Node 0 has two arrows coming in, from 5 and 4. Node 1 also has two, from 4 and 3. Nodes 2 and 3 have one each. Nodes 4 and 5 have none.

| Node | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| in-degree | 2 | 2 | 1 | 1 | 0 | 0 |

Nodes 4 and 5 have in-degree 0. We push them in index order, so the queue starts as `[4, 5]`.

![Graph with edges 5 to 2, 5 to 0, 4 to 0, 4 to 1, 2 to 3 and 3 to 1, with nodes 4 and 5 at in-degree 0](images/graphs-topological-sort/07-example-graph-42205be9.png)

*Nodes 4 and 5 start in the queue.*

### Pop 4

Pop 4 and add it to the order. Its neighbours are 0 and 1. Node 0 drops from 2 to 1 and node 1 drops from 2 to 1. Neither reaches 0, so nothing new is pushed. The queue is now `[5]`.

![4 is placed, nodes 0 and 1 drop to in-degree 1 and the queue holds 5](images/graphs-topological-sort/08-pop-4-d191323a.png)

*After popping 4 the queue holds only 5.*

### Pop 5

Pop 5. Its neighbours are 2 and 0. Node 2 drops from 1 to 0, so we push it. Node 0 drops from 1 to 0, so we push it too. The queue is now `[2, 0]`.

![5 is placed, nodes 2 and 0 reach in-degree 0 and join the queue](images/graphs-topological-sort/09-pop-5-d40a8739.png)

*Popping 5 frees both 2 and 0.*

### Pop 2

Pop 2. Its only neighbour is 3, which drops from 1 to 0. We push 3 and the queue is now `[0, 3]`.

![2 is placed, node 3 reaches in-degree 0 and the queue holds 0 and 3](images/graphs-topological-sort/10-pop-2-bc89b67c.png)

*Popping 2 frees 3.*

### Pop 0 Then 3 Then 1

Pop 0. It has no outgoing edges, so the queue is just `[3]`. Pop 3. Its neighbour 1 drops from 1 to 0, so we push 1. Pop 1. It has no outgoing edges and the queue is empty.

![All 6 nodes placed in the order 4, 5, 2, 0, 3, 1](images/graphs-topological-sort/11-kahn-done-a888810c.png)

*All 6 nodes are placed, so the graph has no cycle.*

| Step | Pop | In-degree changes | Queue after | Order so far |
|---|---|---|---|---|
| 1 | 4 | 0: 2 → 1, 1: 2 → 1 | [5] | 4 |
| 2 | 5 | 2: 1 → 0 push, 0: 1 → 0 push | [2, 0] | 4, 5 |
| 3 | 2 | 3: 1 → 0 push | [0, 3] | 4, 5, 2 |
| 4 | 0 | none | [3] | 4, 5, 2, 0 |
| 5 | 3 | 1: 1 → 0 push | [1] | 4, 5, 2, 0, 3 |
| 6 | 1 | none | [] | 4, 5, 2, 0, 3, 1 |

All 6 nodes were placed, so there is no cycle. The order is **4, 5, 2, 0, 3, 1**.

Check every edge against this order. 5 comes before 2 and 0. 4 comes before 0 and 1. 2 comes before 3 and 3 comes before 1. Every arrow points forward.

## 6. DFS Based Topological Sort

The second method uses **depth first search** (DFS). DFS follows arrows as deep as it can before it comes back.

A node **finishes** when DFS has explored all its neighbours and is about to return from it. The rule is to push a node onto a **stack** when it finishes. A stack gives back the last item pushed first. At the end we pop the whole stack, and that is the topological order.

### Why Finish Order Works

Take any edge u → v and look at the moment DFS is at u. If v is not visited yet, DFS visits it now and v finishes before u. If v is already done, it finished even earlier.

The only other case is v still being in progress higher up in the recursion. That needs a path from v to u, and together with u → v that path is a cycle. A DAG has no cycle, so this never happens.

So for every edge u → v, v is pushed first and u later. Popping the stack reverses this and u comes out before v.

![The 0 to 5 graph with finish numbers: 0 is 1, 1 is 2, 3 is 3, 2 is 4, 4 is 5 and 5 is 6](images/graphs-topological-sort/12-dfs-finish-82d021e9.png)

*Every arrow goes from a node that finishes later to one that finishes earlier.*

### Dry Run on the Same Graph

The outer loop starts DFS from every node that is not visited yet, in the order 0 to 5. This way no node is missed, even if it cannot be reached from the others.

| Step | Call | What happens | Stack (bottom to top) |
|---|---|---|---|
| 1 | dfs(0) | no neighbours, 0 finishes | 0 |
| 2 | dfs(1) | no neighbours, 1 finishes | 0, 1 |
| 3 | dfs(2) → dfs(3) | 3 sees 1 already visited, 3 finishes | 0, 1, 3 |
| 4 | back in dfs(2) | 2 finishes | 0, 1, 3, 2 |
| 5 | node 3 | already visited, skip | 0, 1, 3, 2 |
| 6 | dfs(4) | 0 and 1 visited, 4 finishes | 0, 1, 3, 2, 4 |
| 7 | dfs(5) | 2 and 0 visited, 5 finishes | 0, 1, 3, 2, 4, 5 |

![Stack from bottom to top holds 0, 1, 3, 2, 4, 5 and popping gives 5, 4, 2, 3, 1, 0](images/graphs-topological-sort/13-dfs-stack-190be90c.png)

*Popping the stack reverses the finish order.*

Popping from the top gives **5, 4, 2, 3, 1, 0**. It is different from Kahn's answer 4, 5, 2, 0, 3, 1, and both are valid.

> **Note:** This plain DFS does not detect cycles. To find one, give each node three states: not visited, in progress and done. Reaching a node that is still in progress means there is a cycle.

## 7. Kahn's Algorithm or DFS

Both methods run in O(V + E) time and give a valid order for any DAG. They differ in style and in what they give you for free.

| Feature | Kahn's (BFS) | DFS based |
|---|---|---|
| Style | Loop with a queue | Recursion with a stack |
| Cycle check | Built in: result size < V | Needs three node states |
| Level by level order | Natural, each queue round is one level | Not directly |
| Very deep graphs | No recursion, safe | Recursion can overflow |
| Order on our graph | 4, 5, 2, 0, 3, 1 | 5, 4, 2, 3, 1, 0 |

> **Note:** For interviews learn Kahn's algorithm first. The cycle check comes for free and a plain loop is easier to write without bugs.

## 8. Code Implementation

`kahnTopSort` takes an adjacency list and the node count V. It returns a topological order, or throws an error when the graph has a cycle. The `Graph` class builds the graph with `addEdge` and returns the DFS order from `topoSortDFS`.

C# uses PascalCase names and Python uses snake_case names. Go has no exceptions, so its `kahnTopSort` returns an error value instead.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <queue>
#include <stack>
#include <stdexcept>
using namespace std;

vector<int> kahnTopSort(vector<vector<int>>& adj, int V) {
    vector<int> inDegree(V, 0);
    for (int u = 0; u < V; u++)
        for (int v : adj[u])
            inDegree[v]++;

    queue<int> q;
    for (int i = 0; i < V; i++)
        if (inDegree[i] == 0)
            q.push(i);

    vector<int> result;
    while (!q.empty()) {
        int node = q.front();
        q.pop();
        result.push_back(node);
        for (int neighbour : adj[node]) {
            inDegree[neighbour]--;
            if (inDegree[neighbour] == 0)
                q.push(neighbour);
        }
    }

    if ((int)result.size() != V)
        throw runtime_error("Graph has a cycle, no topological order");
    return result;
}

class Graph {
private:
    int V;
    vector<vector<int>> adj;
    stack<int> st;
    vector<bool> visited;

    void dfs(int node) {
        visited[node] = true;
        for (int neighbour : adj[node])
            if (!visited[neighbour])
                dfs(neighbour);
        st.push(node);
    }

public:
    Graph(int v) : V(v), adj(v), visited(v, false) {}

    void addEdge(int u, int v) {
        adj[u].push_back(v);
    }

    vector<int> topoSortDFS() {
        for (int i = 0; i < V; i++)
            if (!visited[i])
                dfs(i);
        vector<int> result;
        while (!st.empty()) {
            result.push_back(st.top());
            st.pop();
        }
        return result;
    }
};

int main() {
    int V = 6;
    vector<vector<int>> adj(V);
    adj[5].push_back(2);
    adj[5].push_back(0);
    adj[4].push_back(0);
    adj[4].push_back(1);
    adj[2].push_back(3);
    adj[3].push_back(1);

    cout << "Kahn: ";
    for (int node : kahnTopSort(adj, V))
        cout << node << " ";
    cout << "\n";

    Graph g(6);
    g.addEdge(5, 2);
    g.addEdge(5, 0);
    g.addEdge(4, 0);
    g.addEdge(4, 1);
    g.addEdge(2, 3);
    g.addEdge(3, 1);

    cout << "DFS: ";
    for (int node : g.topoSortDFS())
        cout << node << " ";
    cout << "\n";

    vector<vector<int>> cyc = {{1}, {2}, {0}};
    try {
        kahnTopSort(cyc, 3);
    } catch (const runtime_error& e) {
        cout << e.what() << "\n";
    }
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static List<Integer> kahnTopSort(List<List<Integer>> adj, int V) {
        int[] inDegree = new int[V];
        for (int u = 0; u < V; u++)
            for (int v : adj.get(u))
                inDegree[v]++;

        Queue<Integer> q = new ArrayDeque<>();
        for (int i = 0; i < V; i++)
            if (inDegree[i] == 0)
                q.offer(i);

        List<Integer> result = new ArrayList<>();
        while (!q.isEmpty()) {
            int node = q.poll();
            result.add(node);
            for (int neighbour : adj.get(node)) {
                inDegree[neighbour]--;
                if (inDegree[neighbour] == 0)
                    q.offer(neighbour);
            }
        }

        if (result.size() != V)
            throw new RuntimeException("Graph has a cycle, no topological order");
        return result;
    }

    static class Graph {
        int V;
        List<List<Integer>> adj = new ArrayList<>();
        Deque<Integer> st = new ArrayDeque<>();
        boolean[] visited;

        Graph(int v) {
            V = v;
            for (int i = 0; i < v; i++)
                adj.add(new ArrayList<>());
            visited = new boolean[v];
        }

        void addEdge(int u, int v) {
            adj.get(u).add(v);
        }

        void dfs(int node) {
            visited[node] = true;
            for (int neighbour : adj.get(node))
                if (!visited[neighbour])
                    dfs(neighbour);
            st.push(node);
        }

        List<Integer> topoSortDFS() {
            for (int i = 0; i < V; i++)
                if (!visited[i])
                    dfs(i);
            List<Integer> result = new ArrayList<>();
            while (!st.isEmpty())
                result.add(st.pop());
            return result;
        }
    }

    public static void main(String[] args) {
        int V = 6;
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i < V; i++)
            adj.add(new ArrayList<>());
        adj.get(5).add(2);
        adj.get(5).add(0);
        adj.get(4).add(0);
        adj.get(4).add(1);
        adj.get(2).add(3);
        adj.get(3).add(1);

        System.out.print("Kahn: ");
        for (int node : kahnTopSort(adj, V))
            System.out.print(node + " ");
        System.out.println();

        Graph g = new Graph(6);
        g.addEdge(5, 2);
        g.addEdge(5, 0);
        g.addEdge(4, 0);
        g.addEdge(4, 1);
        g.addEdge(2, 3);
        g.addEdge(3, 1);

        System.out.print("DFS: ");
        for (int node : g.topoSortDFS())
            System.out.print(node + " ");
        System.out.println();

        List<List<Integer>> cyc = List.of(List.of(1), List.of(2), List.of(0));
        try {
            kahnTopSort(cyc, 3);
        } catch (RuntimeException e) {
            System.out.println(e.getMessage());
        }
    }
}
```

**python**

```python
from collections import deque


def kahn_top_sort(adj, V):
    in_degree = [0] * V
    for u in range(V):
        for v in adj[u]:
            in_degree[v] += 1

    q = deque(i for i in range(V) if in_degree[i] == 0)

    result = []
    while q:
        node = q.popleft()
        result.append(node)
        for neighbour in adj[node]:
            in_degree[neighbour] -= 1
            if in_degree[neighbour] == 0:
                q.append(neighbour)

    if len(result) != V:
        raise RuntimeError("Graph has a cycle, no topological order")
    return result


class Graph:
    def __init__(self, v):
        self.V = v
        self.adj = [[] for _ in range(v)]
        self.st = []
        self.visited = [False] * v

    def add_edge(self, u, v):
        self.adj[u].append(v)

    def dfs(self, node):
        self.visited[node] = True
        for neighbour in self.adj[node]:
            if not self.visited[neighbour]:
                self.dfs(neighbour)
        self.st.append(node)

    def topo_sort_dfs(self):
        for i in range(self.V):
            if not self.visited[i]:
                self.dfs(i)
        result = []
        while self.st:
            result.append(self.st.pop())
        return result


if __name__ == "__main__":
    V = 6
    adj = [[] for _ in range(V)]
    adj[5].append(2)
    adj[5].append(0)
    adj[4].append(0)
    adj[4].append(1)
    adj[2].append(3)
    adj[3].append(1)
    print("Kahn:", *kahn_top_sort(adj, V))

    g = Graph(6)
    g.add_edge(5, 2)
    g.add_edge(5, 0)
    g.add_edge(4, 0)
    g.add_edge(4, 1)
    g.add_edge(2, 3)
    g.add_edge(3, 1)
    print("DFS:", *g.topo_sort_dfs())

    try:
        kahn_top_sort([[1], [2], [0]], 3)
    except RuntimeError as e:
        print(e)
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Graph
{
    private int V;
    private List<List<int>> adj = new List<List<int>>();
    private Stack<int> st = new Stack<int>();
    private bool[] visited;

    public Graph(int v)
    {
        V = v;
        for (int i = 0; i < v; i++)
            adj.Add(new List<int>());
        visited = new bool[v];
    }

    public void AddEdge(int u, int v)
    {
        adj[u].Add(v);
    }

    private void Dfs(int node)
    {
        visited[node] = true;
        foreach (int neighbour in adj[node])
            if (!visited[neighbour])
                Dfs(neighbour);
        st.Push(node);
    }

    public List<int> TopoSortDfs()
    {
        for (int i = 0; i < V; i++)
            if (!visited[i])
                Dfs(i);
        List<int> result = new List<int>();
        while (st.Count > 0)
            result.Add(st.Pop());
        return result;
    }
}

public class Program
{
    public static List<int> KahnTopSort(List<List<int>> adj, int V)
    {
        int[] inDegree = new int[V];
        for (int u = 0; u < V; u++)
            foreach (int v in adj[u])
                inDegree[v]++;

        Queue<int> q = new Queue<int>();
        for (int i = 0; i < V; i++)
            if (inDegree[i] == 0)
                q.Enqueue(i);

        List<int> result = new List<int>();
        while (q.Count > 0)
        {
            int node = q.Dequeue();
            result.Add(node);
            foreach (int neighbour in adj[node])
            {
                inDegree[neighbour]--;
                if (inDegree[neighbour] == 0)
                    q.Enqueue(neighbour);
            }
        }

        if (result.Count != V)
            throw new InvalidOperationException("Graph has a cycle, no topological order");
        return result;
    }

    public static void Main()
    {
        int V = 6;
        List<List<int>> adj = new List<List<int>>();
        for (int i = 0; i < V; i++)
            adj.Add(new List<int>());
        adj[5].Add(2);
        adj[5].Add(0);
        adj[4].Add(0);
        adj[4].Add(1);
        adj[2].Add(3);
        adj[3].Add(1);

        Console.WriteLine("Kahn: " + string.Join(" ", KahnTopSort(adj, V)));

        Graph g = new Graph(6);
        g.AddEdge(5, 2);
        g.AddEdge(5, 0);
        g.AddEdge(4, 0);
        g.AddEdge(4, 1);
        g.AddEdge(2, 3);
        g.AddEdge(3, 1);

        Console.WriteLine("DFS: " + string.Join(" ", g.TopoSortDfs()));

        List<List<int>> cyc = new List<List<int>>
        {
            new List<int> { 1 },
            new List<int> { 2 },
            new List<int> { 0 }
        };
        try
        {
            KahnTopSort(cyc, 3);
        }
        catch (InvalidOperationException e)
        {
            Console.WriteLine(e.Message);
        }
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

func kahnTopSort(adj [][]int, V int) ([]int, error) {
	inDegree := make([]int, V)
	for u := 0; u < V; u++ {
		for _, v := range adj[u] {
			inDegree[v]++
		}
	}

	q := []int{}
	for i := 0; i < V; i++ {
		if inDegree[i] == 0 {
			q = append(q, i)
		}
	}

	result := []int{}
	for len(q) > 0 {
		node := q[0]
		q = q[1:]
		result = append(result, node)
		for _, neighbour := range adj[node] {
			inDegree[neighbour]--
			if inDegree[neighbour] == 0 {
				q = append(q, neighbour)
			}
		}
	}

	if len(result) != V {
		return nil, errors.New("Graph has a cycle, no topological order")
	}
	return result, nil
}

type Graph struct {
	V       int
	adj     [][]int
	st      []int
	visited []bool
}

func NewGraph(v int) *Graph {
	return &Graph{V: v, adj: make([][]int, v), visited: make([]bool, v)}
}

func (g *Graph) addEdge(u, v int) {
	g.adj[u] = append(g.adj[u], v)
}

func (g *Graph) dfs(node int) {
	g.visited[node] = true
	for _, neighbour := range g.adj[node] {
		if !g.visited[neighbour] {
			g.dfs(neighbour)
		}
	}
	g.st = append(g.st, node)
}

func (g *Graph) topoSortDFS() []int {
	for i := 0; i < g.V; i++ {
		if !g.visited[i] {
			g.dfs(i)
		}
	}
	result := []int{}
	for len(g.st) > 0 {
		top := g.st[len(g.st)-1]
		g.st = g.st[:len(g.st)-1]
		result = append(result, top)
	}
	return result
}

func main() {
	V := 6
	adj := make([][]int, V)
	adj[5] = append(adj[5], 2)
	adj[5] = append(adj[5], 0)
	adj[4] = append(adj[4], 0)
	adj[4] = append(adj[4], 1)
	adj[2] = append(adj[2], 3)
	adj[3] = append(adj[3], 1)

	order, _ := kahnTopSort(adj, V)
	fmt.Print("Kahn: ")
	for _, node := range order {
		fmt.Print(node, " ")
	}
	fmt.Println()

	g := NewGraph(6)
	g.addEdge(5, 2)
	g.addEdge(5, 0)
	g.addEdge(4, 0)
	g.addEdge(4, 1)
	g.addEdge(2, 3)
	g.addEdge(3, 1)
	fmt.Print("DFS: ")
	for _, node := range g.topoSortDFS() {
		fmt.Print(node, " ")
	}
	fmt.Println()

	if _, err := kahnTopSort([][]int{{1}, {2}, {0}}, 3); err != nil {
		fmt.Println(err)
	}
}
```

- The first loop walks every edge once and fills `inDegree`.
- Every node with in-degree 0 goes into the queue before the main loop starts. This also covers graphs made of several separate parts.
- `inDegree[neighbour]--` is the edge removal. A neighbour enters the queue only at the moment its count hits 0, so each node is pushed once.
- The size check at the end is the cycle check. In the cycle 0 → 1 → 2 → 0 no node starts at in-degree 0. The result stays empty and the program prints the cycle error.
- In `dfs` the push comes after the loop over neighbours. That is what makes it finish order.
- `topoSortDFS` starts DFS from every unvisited node and then pops the stack. The program prints `Kahn: 4 5 2 0 3 1` and `DFS: 5 4 2 3 1 0`, the same as the dry runs.

## 9. Time and Space Complexity

Here V is the number of nodes and E is the number of edges.

| Approach | Time | Space | Why |
|---|---|---|---|
| Try every order | O(V! × E) | O(V) | V! orders, E checks each |
| Kahn's algorithm | O(V + E) | O(V) | Each node popped once, each edge seen twice |
| DFS based | O(V + E) | O(V) | Each node visited once, each edge seen once |

In Kahn's algorithm every node enters and leaves the queue once. That is O(V). Every edge is seen twice in total: once when counting in-degrees and once when its start node is popped. That is O(E).

In DFS every node is visited once and every edge is checked once from its start node. The total is again O(V + E).

The extra space is O(V) for `inDegree` and the queue, or for `visited`, the stack and the recursion. The adjacency list itself takes O(V + E), but that is the input.

## 10. Common Mistakes

These are the bugs beginners hit most often with topological sort.

- **Skipping the cycle check.** Without a size check Kahn's loop just stops early on a cycle and returns a short list that looks fine. Fix: always compare the result size with V.
- **Getting the edge direction wrong.** In Course Schedule the pair `[a, b]` means b must come before a, so the edge is b → a. Fix: write down what one edge means before you build the graph.
- **Pushing in DFS before visiting neighbours.** That records the order in which nodes are first reached, and that is not a topological order. Fix: push only after the loop over neighbours ends.
- **Forgetting to reverse the DFS finish order.** Finish order puts every node after the nodes it points to. Fix: pop the stack or reverse the list at the end.
- **Starting from only one node.** Nodes that cannot be reached from it are lost. Fix: in Kahn's algorithm push every in-degree 0 node at the start. In DFS loop over all nodes.
- **Using a plain visited array to find cycles in DFS.** A visited node may simply be finished, and that is not a cycle. Fix: use three states and report a cycle only for a node still in progress.

## 11. When To Use It

Look for these signals in the problem statement.

- Some things must happen **before** other things. Look for words like prerequisites, dependencies or ordering rules.
- The question asks for **an order** of all items, or whether such an order **exists**.
- The question asks if all tasks can be finished. That is the same as asking if the graph has no cycle.
- Rules come as pairs like `[a, b]`, or they hide in sorted data such as the words of an alien dictionary.

![Decision: if edges mean must come before, use Kahn's algorithm when a cycle check or level by level order is needed, otherwise Kahn's or DFS](images/graphs-topological-sort/14-when-to-use-7420e6e1.png)

*First check that edges mean before, then pick the method.*

Outside interviews package managers like npm and pip use it to decide the install order. Build tools like Make and Gradle use it to compile each file after the files it depends on. Spreadsheets use it to recalculate cells in the right order.

### Classic Problems

- Course Schedule, LeetCode 207 (cycle check with Kahn's algorithm)
- Course Schedule II, LeetCode 210 (return the order itself)
- Alien Dictionary, LeetCode 269 (build edges from sorted words)
- Parallel Courses, LeetCode 1136 (count the levels of Kahn's algorithm)
- Find All Possible Recipes from Given Supplies, LeetCode 2115 (recipes depend on ingredients)

## 12. Key Takeaways

- A topological order lists every node so that each edge u → v has u before v.
- It exists only for a DAG. A cycle makes it impossible.
- Kahn's algorithm keeps placing a node with in-degree 0 and lowers the in-degree of its neighbours.
- If Kahn's algorithm places fewer than V nodes, the graph has a cycle.
- The DFS method pushes each node when it finishes and reverses that order at the end.
- Both run in O(V + E) time and O(V) extra space. The order is often not unique.
- Spot it when a problem talks about prerequisites, dependencies or an order that must follow rules.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Course Schedule II](https://leetcode.com/problems/course-schedule-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/course-schedule-ii.md) |
| 2 | [Find Eventual Safe States](https://leetcode.com/problems/find-eventual-safe-states/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/find-eventual-safe-states.md) |
| 3 | [Minimum Height Trees](https://leetcode.com/problems/minimum-height-trees/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/minimum-height-trees.md) |
