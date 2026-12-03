# Introduction to Graphs

> Understand nodes, edges, adjacency lists, and common graph representations

Source: https://algorithmxlr8.io/dsa-topic/graphs-introduction

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/graphs-introduction-ac5aaf020ee2e8a61dd6.mp4)

[![Video lesson](images/graphs-introduction/video-poster.webp)](https://media.algorithmxlr8.io/dsa/graphs-introduction-ac5aaf020ee2e8a61dd6.mp4)

## Introduction

A **graph** is a set of things called **nodes** together with the connections between them, called **edges**. Nodes are also called **vertices**.

Think of a city map. Every city is a node and every road between two cities is an edge. When you ask "which cities can I drive to from here?", you are asking a graph question.

Graphs model anything with connections: friends on a social network, web pages and their links, tasks that depend on other tasks. Many interview problems are graph problems underneath. Examples are shortest routes, islands in a grid and course order.

In this doc you will learn the words used for graphs and the two ways to store a graph in code. These are the adjacency list and the adjacency matrix. Then comes a full dry run that builds one by hand, the code, and how to pick the right storage.

![Graph with 5 nodes A to E and 6 edges. The edges are A-B and A-C. Then B-D and C-D. Then C-E and D-E.](images/graphs-introduction/01-overview-dbb4312a.png)

*The example graph used in this doc: 5 nodes and 6 edges.*

## 1. The Problem It Solves

Here is the graph we will use through the whole doc. It has 5 nodes named A to E. It has 6 edges: A-B and A-C, B-D and C-D, C-E and D-E.

An edge A-B means A and B are directly connected. Two nodes joined by an edge are called **neighbours** (or **adjacent** nodes). We write **V** for the number of nodes and **E** for the number of edges, so here V = 5 and E = 6.

Almost every graph algorithm keeps asking two questions: **who are the neighbours of this node?** and **is there an edge between u and v?** How we store the graph decides how fast we can answer them.

### The naive way

The simplest storage is an **edge list**: one long list of pairs, exactly as the edges were given. To find the neighbours of A, we check every pair and keep the ones that contain A.

![Edge list of 6 pairs e0 to e5: only A-B and A-C touch A, the other 4 checks are wasted](images/graphs-introduction/02-edge-list-753bf17d.png)

*To find A's neighbours the edge list checks all 6 edges and keeps only 2.*

### Why the naive way is slow

Each neighbour question costs O(E), because every edge must be checked. The question "is there an edge between B and D?" also costs O(E).

A graph search visits every node and asks for its neighbours once. With an edge list that means V × E checks, written O(V × E). For V = 100,000 and E = 200,000 that is 20 billion checks, almost all of them wasted.

## 2. The Core Idea

Instead of one long list of all edges, give **every node its own list of neighbours**. Then the neighbours of A are already sitting together, and nothing else has to be checked.

![The question neighbours of A goes straight to the list A: B, C and reads 2 items to get the answer B, C](images/graphs-introduction/03-core-idea-1cb73176.png)

*With one list per node, A's neighbours are read directly: 2 items instead of 6 checks.*

> 💡 **Store, for each node, who it connects to.** Then finding a node's neighbours costs only as many steps as it has neighbours.

Why does this work? Every edge u-v belongs to exactly two nodes, u and v. If we file the edge under both of them once while building, we never have to search the whole edge list again.

There are two common ways to file edges by node. An **adjacency list** keeps a list of neighbours per node. An **adjacency matrix** keeps a V × V grid of 1s and 0s. Sections 5 and 6 explain both.

## 3. Types of Graphs

Graphs differ in two things: whether edges have a direction, and whether edges carry a number.

### Undirected graph

In an **undirected graph** an edge goes both ways. If A connects to B, then B also connects to A, like a mutual friendship. Our 5 node example is undirected.

### Directed graph

In a **directed graph** every edge has a direction, drawn as an arrow. A → B does not mean B → A, like following someone on a social app who does not follow you back.

![Directed graph with edges A → B, A → C, B → D and C → D; A has out 2 and in 0, D has in 2 and out 0](images/graphs-introduction/04-directed-f4dcf583.png)

*Arrows show direction: edges only leave A and only enter D.*

### Weighted graph

In a **weighted graph** each edge carries a number called its **weight**: a distance, a cost or a time. A graph without numbers is **unweighted**, and every edge counts as one step.

![Weighted directed graph: A → B costs 4, A → C costs 1 and C → B costs 2, so A to B through C costs 3](images/graphs-introduction/05-weighted-912f54b2.png)

*The direct edge costs 4, but going through C costs 1 + 2 = 3.*

Here the cheapest way from A to B is not the direct edge. It is A → C → B with total weight 1 + 2 = 3. Shortest path algorithms such as Dijkstra's use weights to find routes like this.

| Type | An edge means | Real example |
|---|---|---|
| Undirected | u-v works both ways | Friendships, two way roads |
| Directed | u → v works one way only | Followers, web links |
| Weighted | The edge carries a number | Roads with distances |

> **Note:** The types mix. A road map with distances is a weighted undirected graph. A flight network with ticket prices is a weighted directed graph.

## 4. Key Graph Terms

These words appear in almost every graph problem. Each one uses the example graph from section 1 unless the picture shows another graph.

### Degree

The **degree** of a node in an undirected graph is the number of edges touching it. C touches A, D and E. So C has degree 3. D also has degree 3, and A, B and E have degree 2.

Add all the degrees: 2 + 2 + 3 + 3 + 2 = 12, which is 2 × 6 edges. This is always true, because every edge adds 1 to the degree of each of its two ends.

### In degree and out degree

In a directed graph the two directions are counted apart. **In degree** is the number of edges coming into a node and **out degree** is the number going out. In the directed picture in section 3, A has out degree 2 and in degree 0, and D has in degree 2 and out degree 0.

### Path

A **path** is a sequence of nodes where each node is joined to the next one by an edge. Its **length** is the number of edges it crosses, not the number of nodes.

![Path A → B → D → E highlighted in the example graph: 4 nodes and length 3](images/graphs-introduction/06-path-af353d03.png)

*A → B → D → E visits 4 nodes and crosses 3 edges, so its length is 3.*

### Cycle

A **cycle** is a path that starts and ends at the same node without using any edge twice. C → D → E → C is a cycle of length 3, and A → B → D → C → A is a cycle of length 4.

![Cycle C → D → E → C highlighted in the example graph](images/graphs-introduction/07-cycle-a151c37a.png)

*C → D → E → C comes back to where it started, so it is a cycle.*

Finding cycles is a classic interview task. In a graph of tasks, a cycle means some tasks wait on each other forever.

### Connected graph and components

An undirected graph is **connected** if every node can reach every other node. Our example is connected.

If it is not, it splits into groups called **connected components**. Inside a component every node can reach every other one, and no edge joins two different components.

![Graph with edges A-B, B-C and D-E. It forms two components: A, B and C in one and D and E in the other.](images/graphs-introduction/08-components-80ebfa40.png)

*No edge joins the two groups, so this graph has 2 components.*

### DAG

A **DAG** (directed acyclic graph) is a directed graph with no cycle. Edges only flow forward and never loop back. Build systems, course prerequisites and task schedulers are DAGs.

![DAG of build steps: Install deps → Compile → Test → Deploy](images/graphs-introduction/09-dag-cec899a4.png)

*Every step points forward only, so there is no cycle.*

| Term | Meaning | Example |
|---|---|---|
| Degree | Edges touching a node | C has degree 3 |
| In / out degree | Arrows in / arrows out | A out 2, D in 2 |
| Path | Nodes linked one by one by edges | A → B → D → E, length 3 |
| Cycle | A path back to its start | C → D → E → C |
| Component | Group of nodes that reach each other | The example is 1 component |
| DAG | Directed graph with no cycle | The build steps |

## 5. Adjacency List

An **adjacency list** stores, for every node, the list of its neighbours. It is the most common way to store a graph and the one most interview problems need.

![Adjacency list with one row per node. A holds B and C. B holds A and D. C holds A, D and E. D holds B, C and E. E holds C and D.](images/graphs-introduction/10-adj-list-b48071ed.png)

*Each node points to the list of its neighbours.*

| Node | Neighbours | Degree |
|---|---|---|
| A | B, C | 2 |
| B | A, D | 2 |
| C | A, D, E | 3 |
| D | B, C, E | 3 |
| E | C, D | 2 |

The length of a node's list is its degree. In an undirected graph every edge appears twice, once in the list of each end. So the lists hold 2 × 6 = **12 entries** in total.

### How the questions are answered

- **Neighbours of u**: read u's list. This costs O(degree of u). The neighbours of A are B and C, read in 2 steps.
- **Is there an edge u-v**: scan u's list for v. This also costs O(degree of u). For B-D we scan B's list A, D and find D.
- **Add an edge u-v**: append v to u's list and u to v's list, O(1). In a directed graph append v to u's list only.

> **Note:** The space is O(V + E): one list per node plus one entry per edge end. A node with no edges costs only an empty list.

## 6. Adjacency Matrix

An **adjacency matrix** is a V × V grid. The nodes are numbered 0 to V − 1, and `matrix[i][j] = 1` means there is an edge from node i to node j. A 0 means no edge.

We use a small graph with 4 nodes and the edges 0-1, 0-2, 1-3 and 2-3.

![Graph with nodes 0, 1, 2, 3 and edges 0-1, 0-2, 1-3, 2-3; matrix02 is 1](images/graphs-introduction/11-matrix-graph-6b2cbec8.png)

*A 4 node square: 0 links to 1 and 2, and 3 links to 1 and 2.*

| Row | col 0 | col 1 | col 2 | col 3 |
|---|---|---|---|---|
| 0 | 0 | 1 | 1 | 0 |
| 1 | 1 | 0 | 0 | 1 |
| 2 | 1 | 0 | 0 | 1 |
| 3 | 0 | 1 | 1 | 0 |

To check the edge 0-2, read `matrix[0][2]`. It is 1, so the edge exists. `matrix[0][3]` is 0, so 0 and 3 are not neighbours. Each check is one array read, O(1).

In an undirected graph the matrix is **symmetric**: `matrix[i][j]` always equals `matrix[j][i]`, because each edge is stored in both directions. In a weighted graph the cell holds the weight instead of 1.

### The cost

The matrix always has V × V cells, even when most of them are 0. Our 4 node graph uses 16 cells to store 4 edges. With V = 100,000 it would need 10 billion cells.

Finding the neighbours of a node means reading its whole row of V cells, O(V), even if the node has just one neighbour.

A graph is **sparse** when E is close to V, and **dense** when E is close to V², the most edges it can have. Most real graphs and most interview graphs are sparse.

> 💡 **Adjacency list: O(V + E) space, neighbours in O(degree). Adjacency matrix: O(V²) space, edge check in O(1).**

## 7. Step by Step Example

Let us build the adjacency list of the example graph by hand. The input is the list of 6 edges from section 1, read in this order: A-B and A-C, then B-D and C-D, then C-E and D-E.

The rule for an undirected edge u-v: append v to u's list, then append u to v's list. A node gets its list the first time it appears in an edge.

### Add A-B and A-C

A-B puts B in A's list and A in B's list. A-C puts C in A's list and A in C's list. D and E have not appeared yet, so their lists are empty.

![After A-B and A-C. A holds B and C. B holds A. C holds A. D and E are empty.](images/graphs-introduction/12-build-step-1-51bf3346.png)

*After 2 edges: A holds B and C, while B and C each hold A.*

### Add B-D and C-D

B-D puts D in B's list and B in D's list. C-D puts D in C's list and C in D's list.

![After B-D and C-D. B holds A and D. C holds A and D. D holds B and C. E is still empty.](images/graphs-introduction/13-build-step-2-a3f89e62.png)

*After 4 edges: D now holds B and C, and E is still empty.*

### Add C-E and D-E

C-E puts E in C's list and C in E's list. D-E puts E in D's list and D in E's list. All 6 edges are now filed.

![After C-E and D-E. C holds A, D and E. D holds B, C and E. E holds C and D.](images/graphs-introduction/14-build-step-3-8966895b.png)

*After all 6 edges every list is complete.*

| Edge no. | Edge u-v | u's list now | v's list now | Entries |
|---|---|---|---|---|
| 1 | A-B | A: B | B: A | 2 |
| 2 | A-C | A: B, C | C: A | 4 |
| 3 | B-D | B: A, D | D: B | 6 |
| 4 | C-D | C: A, D | D: B, C | 8 |
| 5 | C-E | C: A, D, E | E: C | 10 |
| 6 | D-E | D: B, C, E | E: C, D | 12 |

Now use the result. The neighbours of A are B and C. Is there an edge B-D? B's list holds A and D, so **yes**. Is there an edge A-D? A's list holds B and C, so **no**.

The lists hold 12 entries. That is 2 × 6 edges. The list lengths 2, 2, 3, 3, 2 are exactly the degrees from section 4. Each edge cost 2 appends, so the build took 6 × 2 = 12 appends.

## 8. Code Implementation

`buildGraph` turns an edge list into the adjacency list of an undirected graph. `hasEdge` checks whether u and v are neighbours by scanning u's list. `buildMatrix` builds the adjacency matrix of a graph whose n nodes are numbered 0 to n − 1.

The node names are letters, so the adjacency list is a map from a name to a list of names. C++ `map`, Java `TreeMap` and C# `SortedDictionary` keep the nodes in sorted order. Python and Go sort the keys before printing. C# uses PascalCase names and Python uses snake_case names.

**cpp**

```cpp
#include <iostream>
#include <map>
#include <string>
#include <utility>
#include <vector>
using namespace std;

map<string, vector<string>> buildGraph(const vector<pair<string, string>>& edges) {
    map<string, vector<string>> graph;
    for (const auto& edge : edges) {
        graph[edge.first].push_back(edge.second);
        graph[edge.second].push_back(edge.first);
    }
    return graph;
}

bool hasEdge(const map<string, vector<string>>& graph, const string& u, const string& v) {
    auto it = graph.find(u);
    if (it == graph.end()) {
        return false;
    }
    for (const string& neighbour : it->second) {
        if (neighbour == v) {
            return true;
        }
    }
    return false;
}

vector<vector<int>> buildMatrix(int n, const vector<pair<int, int>>& edges) {
    vector<vector<int>> matrix(n, vector<int>(n, 0));
    for (const auto& edge : edges) {
        matrix[edge.first][edge.second] = 1;
        matrix[edge.second][edge.first] = 1;
    }
    return matrix;
}

int main() {
    vector<pair<string, string>> edges = {
        {"A", "B"}, {"A", "C"}, {"B", "D"}, {"C", "D"}, {"C", "E"}, {"D", "E"}
    };
    map<string, vector<string>> graph = buildGraph(edges);
    for (const auto& entry : graph) {
        cout << entry.first << ":";
        for (const string& neighbour : entry.second) {
            cout << " " << neighbour;
        }
        cout << "\n";
    }
    cout << "B-D edge: " << (hasEdge(graph, "B", "D") ? "true" : "false") << "\n";
    cout << "A-D edge: " << (hasEdge(graph, "A", "D") ? "true" : "false") << "\n";

    vector<vector<int>> matrix = buildMatrix(4, {{0, 1}, {0, 2}, {1, 3}, {2, 3}});
    cout << "matrix[0][2] = " << matrix[0][2] << "\n";
    cout << "matrix[0][3] = " << matrix[0][3] << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static Map<String, List<String>> buildGraph(String[][] edges) {
        Map<String, List<String>> graph = new TreeMap<>();
        for (String[] edge : edges) {
            graph.computeIfAbsent(edge[0], key -> new ArrayList<>()).add(edge[1]);
            graph.computeIfAbsent(edge[1], key -> new ArrayList<>()).add(edge[0]);
        }
        return graph;
    }

    static boolean hasEdge(Map<String, List<String>> graph, String u, String v) {
        for (String neighbour : graph.getOrDefault(u, new ArrayList<>())) {
            if (neighbour.equals(v)) {
                return true;
            }
        }
        return false;
    }

    static int[][] buildMatrix(int n, int[][] edges) {
        int[][] matrix = new int[n][n];
        for (int[] edge : edges) {
            matrix[edge[0]][edge[1]] = 1;
            matrix[edge[1]][edge[0]] = 1;
        }
        return matrix;
    }

    public static void main(String[] args) {
        String[][] edges = {
            {"A", "B"}, {"A", "C"}, {"B", "D"}, {"C", "D"}, {"C", "E"}, {"D", "E"}
        };
        Map<String, List<String>> graph = buildGraph(edges);
        for (Map.Entry<String, List<String>> entry : graph.entrySet()) {
            System.out.println(entry.getKey() + ": " + String.join(" ", entry.getValue()));
        }
        System.out.println("B-D edge: " + hasEdge(graph, "B", "D"));
        System.out.println("A-D edge: " + hasEdge(graph, "A", "D"));

        int[][] matrix = buildMatrix(4, new int[][] {{0, 1}, {0, 2}, {1, 3}, {2, 3}});
        System.out.println("matrix[0][2] = " + matrix[0][2]);
        System.out.println("matrix[0][3] = " + matrix[0][3]);
    }
}
```

**python**

```python
def build_graph(edges):
    graph = {}
    for u, v in edges:
        graph.setdefault(u, []).append(v)
        graph.setdefault(v, []).append(u)
    return graph


def has_edge(graph, u, v):
    for neighbour in graph.get(u, []):
        if neighbour == v:
            return True
    return False


def build_matrix(n, edges):
    matrix = [[0] * n for _ in range(n)]
    for u, v in edges:
        matrix[u][v] = 1
        matrix[v][u] = 1
    return matrix


if __name__ == "__main__":
    edges = [("A", "B"), ("A", "C"), ("B", "D"), ("C", "D"), ("C", "E"), ("D", "E")]
    graph = build_graph(edges)
    for node in sorted(graph):
        print(node + ": " + " ".join(graph[node]))
    print("B-D edge:", str(has_edge(graph, "B", "D")).lower())
    print("A-D edge:", str(has_edge(graph, "A", "D")).lower())

    matrix = build_matrix(4, [(0, 1), (0, 2), (1, 3), (2, 3)])
    print("matrix[0][2] =", matrix[0][2])
    print("matrix[0][3] =", matrix[0][3])
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static SortedDictionary<string, List<string>> BuildGraph(string[][] edges)
    {
        var graph = new SortedDictionary<string, List<string>>(StringComparer.Ordinal);
        foreach (string[] edge in edges)
        {
            if (!graph.ContainsKey(edge[0]))
            {
                graph[edge[0]] = new List<string>();
            }
            if (!graph.ContainsKey(edge[1]))
            {
                graph[edge[1]] = new List<string>();
            }
            graph[edge[0]].Add(edge[1]);
            graph[edge[1]].Add(edge[0]);
        }
        return graph;
    }

    static bool HasEdge(SortedDictionary<string, List<string>> graph, string u, string v)
    {
        if (!graph.ContainsKey(u))
        {
            return false;
        }
        foreach (string neighbour in graph[u])
        {
            if (neighbour == v)
            {
                return true;
            }
        }
        return false;
    }

    static int[][] BuildMatrix(int n, int[][] edges)
    {
        int[][] matrix = new int[n][];
        for (int i = 0; i < n; i++)
        {
            matrix[i] = new int[n];
        }
        foreach (int[] edge in edges)
        {
            matrix[edge[0]][edge[1]] = 1;
            matrix[edge[1]][edge[0]] = 1;
        }
        return matrix;
    }

    public static void Main()
    {
        string[][] edges =
        {
            new[] { "A", "B" }, new[] { "A", "C" }, new[] { "B", "D" },
            new[] { "C", "D" }, new[] { "C", "E" }, new[] { "D", "E" }
        };
        var graph = BuildGraph(edges);
        foreach (var entry in graph)
        {
            Console.WriteLine(entry.Key + ": " + string.Join(" ", entry.Value));
        }
        Console.WriteLine("B-D edge: " + (HasEdge(graph, "B", "D") ? "true" : "false"));
        Console.WriteLine("A-D edge: " + (HasEdge(graph, "A", "D") ? "true" : "false"));
        int[][] matrix = BuildMatrix(4, new[] { new[] { 0, 1 }, new[] { 0, 2 }, new[] { 1, 3 }, new[] { 2, 3 } });
        Console.WriteLine("matrix[0][2] = " + matrix[0][2]);
        Console.WriteLine("matrix[0][3] = " + matrix[0][3]);
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
	"strings"
)

func buildGraph(edges [][2]string) map[string][]string {
	graph := map[string][]string{}
	for _, edge := range edges {
		graph[edge[0]] = append(graph[edge[0]], edge[1])
		graph[edge[1]] = append(graph[edge[1]], edge[0])
	}
	return graph
}

func hasEdge(graph map[string][]string, u, v string) bool {
	for _, neighbour := range graph[u] {
		if neighbour == v {
			return true
		}
	}
	return false
}

func buildMatrix(n int, edges [][2]int) [][]int {
	matrix := make([][]int, n)
	for i := range matrix {
		matrix[i] = make([]int, n)
	}
	for _, edge := range edges {
		matrix[edge[0]][edge[1]] = 1
		matrix[edge[1]][edge[0]] = 1
	}
	return matrix
}

func main() {
	edges := [][2]string{
		{"A", "B"}, {"A", "C"}, {"B", "D"}, {"C", "D"}, {"C", "E"}, {"D", "E"},
	}
	graph := buildGraph(edges)
	nodes := make([]string, 0, len(graph))
	for node := range graph {
		nodes = append(nodes, node)
	}
	sort.Strings(nodes)
	for _, node := range nodes {
		fmt.Println(node + ": " + strings.Join(graph[node], " "))
	}
	fmt.Println("B-D edge:", hasEdge(graph, "B", "D"))
	fmt.Println("A-D edge:", hasEdge(graph, "A", "D"))

	matrix := buildMatrix(4, [][2]int{{0, 1}, {0, 2}, {1, 3}, {2, 3}})
	fmt.Println("matrix[0][2] =", matrix[0][2])
	fmt.Println("matrix[0][3] =", matrix[0][3])
}
```

- In `buildGraph` every edge is added twice: `v` goes into the list of `u` and `u` goes into the list of `v`. That is what makes the graph undirected. For a directed graph keep only the first append.
- A node's list is created the first time the node appears in an edge (`graph[u]` in C++ and Go, `computeIfAbsent` in Java, `setdefault` in Python, the `ContainsKey` check in C#). When a problem gives V, create all V lists first so that nodes with no edges exist too.
- `hasEdge` walks only the neighbours of `u` and never the whole graph. So it costs O(degree of u). If `u` has no list at all it returns false.
- `buildMatrix` starts with an n × n grid of zeros and sets both `matrix[u][v]` and `matrix[v][u]` to 1, which keeps the matrix symmetric.
- `main` builds the example graph and prints the five lists from the dry run, from A: B C to E: C D. `hasEdge` gives true for B-D and false for A-D. On the 4 node square `matrix[0][2]` is 1 and `matrix[0][3]` is 0.

## 9. Time and Space Complexity

V is the number of nodes and E the number of edges. The first table compares the naive edge list with building each storage.

| Approach | Time | Space | Why |
|---|---|---|---|
| Edge list, find neighbours | O(E) per query | O(E) | Checks every edge each time |
| Build adjacency list | O(V + E) | O(V + E) | 2 appends per edge |
| Build adjacency matrix | O(V² + E) | O(V²) | Fills V × V zeros first |

Once built, the two storages trade space for the speed of an edge check.

| Operation | Adjacency list | Adjacency matrix | Why |
|---|---|---|---|
| Add edge | O(1) | O(1) | Append vs set one cell |
| Check edge u-v | O(degree of u) | O(1) | Scan a list vs read a cell |
| Neighbours of u | O(degree of u) | O(V) | The row has all V cells |
| Add node | O(1) | O(V²) | The grid is copied to a bigger one |
| Space | O(V + E) | O(V²) | Only real edges vs every pair |

Visiting the neighbours of every node, as graph searches do, costs the sum of all degrees with a list. That sum is 2E, so the total is O(V + E). With a matrix it is V rows of V cells, O(V²).

For our example the list holds 5 lists and 12 entries, while a matrix would hold 5 × 5 = 25 cells. For a sparse graph with V = 100,000 and E = 200,000, the list holds 400,000 entries but the matrix needs 10 billion cells.

![Decision: if many O(1) edge checks are not needed use an adjacency list; if they are and V is small use a matrix, otherwise an adjacency list with a hash set](images/graphs-introduction/15-list-or-matrix-0f5380de.png)

*Default to an adjacency list. Use a matrix only for a small graph that needs many O(1) edge checks.*

If V is large and you still need fast edge checks, keep each node's neighbours in a hash set instead of a list. The check then takes O(1) on average while the space stays O(V + E).

## 10. Common Mistakes

These are the bugs beginners hit most often when storing graphs.

- **Adding an undirected edge only once.** Appending v to u's list but not u to v's list makes the graph directed by accident, so a search from v never sees u. Fix: for undirected edges append both ways.
- **Adding a directed edge both ways.** For A → B, putting A in B's list creates a road that does not exist. Fix: read the statement, edges written as u → v or "u depends on v" go one way only.
- **Using a matrix for a big sparse graph.** V = 100,000 means 10 billion cells and the program runs out of memory. Fix: use an adjacency list unless V is small, about a few thousand at most.
- **Forgetting nodes with no edges.** Lists built only from edges have no entry for a node that appears in no edge, so a loop over all nodes can crash or skip it. Fix: when V is given, create V empty lists first.
- **Off by one node numbers.** Many problems number nodes 1 to n, but arrays start at 0. Fix: make the storage size n + 1, or subtract 1 from every node number.
- **Counting path length in nodes.** A → B → D → E has 4 nodes but length 3. Fix: length always counts edges.

## 11. When To Use It

Look for these signals in the problem statement.

- Things are **connected** to other things. Think of cities and roads, people and friendships, or courses and prerequisites.
- The input is a list of pairs such as `edges[i] = [u, v]` or `prerequisites[i] = [a, b]`.
- The question asks whether one node can **reach** another or wants the **shortest route**. It may also ask how many **groups** there are or in what **order** tasks can be done.
- A 2D grid where you move between neighbouring cells. Each cell is a node and each move is an edge, even when the word graph never appears.

### Classic problems

- Find if Path Exists in Graph, LeetCode 1971 (build an adjacency list, then search)
- Number of Islands, LeetCode 200 (a grid as a graph, count the components)
- Clone Graph, LeetCode 133 (walk an adjacency list)
- Course Schedule, LeetCode 207 (directed graph, look for a cycle)
- Find the Town Judge, LeetCode 997 (in degree and out degree)

### Where graphs show up

- **Social networks**: people are nodes, friendships are edges.
- **Maps and navigation**: cities are nodes, roads are weighted edges.
- **Web crawling**: pages are nodes, links are directed edges.
- **Task scheduling**: tasks and their dependencies form a DAG.
- **Network routing**: finding the fastest path between servers.
- **Recommendations**: users and products as connected nodes.

> **Note:** Storing a graph is the first step. The next docs teach how to walk it with BFS (breadth first search) and DFS (depth first search), the base of almost every graph algorithm.

## 12. Key Takeaways

- A graph is a set of nodes joined by edges, and it models anything with connections.
- Edges are undirected (both ways) or directed (one way), and weighted (carry a number) or unweighted.
- Degree counts the edges at a node. In an undirected graph all degrees add up to 2 × E.
- A path's length counts edges, and a cycle returns to its start. A component is a group of nodes that reach each other, and a DAG is a directed graph with no cycle.
- An adjacency list keeps each node's neighbours: O(V + E) space and neighbours in O(degree). It is the default choice.
- An adjacency matrix is a V × V grid: O(1) edge checks but O(V²) space, so use it only for small or dense graphs.
- To build an undirected adjacency list, add every edge u-v twice: v to u's list and u to v's list.
