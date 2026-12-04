# Graph Theory Basics

*AI Engineer › Statistics & Probability › Discrete Mathematics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/graph-theory-basics

A graph is the mathematics of connections: a set of points called vertices and a set of links between pairs of those points called edges. It is one of the most directly useful structures in this entire curriculum because so much of the data an AI system actually touches is naturally shaped like a graph rather than like a flat table: a social network a knowledge base of linked facts a citation network of papers or the neighborhood structure an approximate nearest neighbor index builds over embedding vectors. This lesson builds the vocabulary vertices edges degree paths and the two standard ways to represent a graph in code that every later graph-based AI topic assumes.

![A graph as vertices connected by edges](../images/graph-theory-basics/1785439732277-440777567.png)

*Graphs can be directed or undirected weighted or unweighted and stored as a matrix or a list*

---

## 1. Vertices and Edges

A graph is formally a pair written G equals (V E) where V is a set of vertices also called nodes and E is a set of edges each edge connecting two vertices. A vertex represents an entity such as a person a webpage or a city and an edge represents a relationship between two entities such as a friendship a hyperlink or a road.

An edge is often written as a pair of vertices it connects such as edge (A B) connecting vertex A to vertex B. Whether that pair is ordered or unordered is exactly the distinction between a directed and an undirected graph covered in the next section; for now think of an edge simply as "these two vertices are linked."

![A small undirected graph with six vertices](../images/graph-theory-basics/inline-63.svg)

*Circles are vertices thin lines are edges connecting them*

```python
vertices = {"A", "B", "C", "D", "E", "F"}
edges = {("A", "B"), ("A", "E"), ("A", "F"), ("B", "C"), ("B", "F"), ("C", "D"), ("D", "E"), ("E", "F")}

print(len(vertices))  # 6
print(len(edges))     # 8
```

---

## 2. Directed Versus Undirected Graphs

In an undirected graph an edge represents a two-way connection: if edge (A B) exists it means A is connected to B and B is connected to A with no distinction between the two directions. A friendship where being friends is mutual by definition is naturally modeled as an undirected edge.

In a directed graph sometimes called a digraph each edge has a specific direction from one vertex to another and an edge from A to B does not imply an edge from B to A exists at all. A follows relationship on a social network a hyperlink from one webpage to another and a citation from one paper to another are all naturally directed: A can point to B without B pointing back.

| Graph type | Edge meaning | Real world example |
|---|---|---|
| Undirected | Connection goes both ways automatically | Facebook style mutual friendship |
| Directed | Connection has one specific direction | Twitter style follow a webpage hyperlink a paper citation |

```python
undirected_edges = {frozenset({"A", "B"}), frozenset({"B", "C"})}
print(frozenset({"B", "A"}) in undirected_edges)   # True

directed_edges = {("A", "B"), ("B", "C")}
print(("A", "B") in directed_edges)   # True
print(("B", "A") in directed_edges)   # False
```

Storing an undirected edge as a frozenset makes the order of its two vertices irrelevant so the edge between B and A is found even though it was written as A and B. A tuple keeps the order which is exactly what a directed edge needs: A follows B does not mean B follows A.

---

## 3. Weighted Graphs

In a weighted graph every edge carries a number called its weight alongside the two vertices it connects. The weight typically represents a cost a distance a duration or a strength of connection depending on what the graph is modeling. An unweighted graph can be thought of as a special case where every edge implicitly has weight 1.

A road network is a natural weighted graph with edge weights representing distance or travel time between intersections. A similarity graph built from embedding vectors is another common example in AI: an edge between two items might be weighted by their cosine similarity with a higher weight meaning the two items are more alike.

```python
weighted_edges = {
    ("A", "B"): 4.0,
    ("A", "E"): 1.5,
    ("B", "C"): 2.0,
    ("C", "D"): 3.0,
}

print(weighted_edges[("A", "E")])  # 1.5, the weight of that specific edge
```

---

## 4. Degree of a Vertex

The degree of a vertex in an undirected graph is the number of edges touching it equivalently the number of other vertices it is directly connected to. A vertex with degree 0 is called isolated meaning it has no connections at all; a vertex with a high degree is often called a hub since it participates in many connections at once.

In a directed graph degree splits into two separate counts: in-degree the number of edges pointing into the vertex and out-degree the number of edges pointing out of it. A social media account followed by a million people but following only ten others has a huge in-degree and a tiny out-degree a pattern typical of a celebrity or a broadcast account. In the code below A connects to B E and F so its degree is 3 and the star account has in-degree 3 and out-degree 1.

```python
def degree(vertex, edges):
    return sum(1 for (u, v) in edges if u == vertex or v == vertex)

edges = {("A", "B"), ("A", "E"), ("A", "F"), ("B", "C"), ("B", "F")}
print(degree("A", edges))  # 3
print(degree("B", edges))  # 3

def in_out_degree(vertex, directed_edges):
    in_deg = sum(1 for (u, v) in directed_edges if v == vertex)
    out_deg = sum(1 for (u, v) in directed_edges if u == vertex)
    return in_deg, out_deg

follows = {("fan1", "star"), ("fan2", "star"), ("fan3", "star"), ("star", "fan1")}
print(in_out_degree("star", follows))  # (3, 1)
```

---

## 5. Paths and Cycles

A path is a sequence of vertices where each consecutive pair is connected by an edge such as A B C meaning there is an edge from A to B and an edge from B to C. The length of a path is usually measured by the number of edges it uses so the path A B C has length 2.

A cycle is a path that starts and ends at the same vertex without otherwise repeating any vertex along the way such as A B C A in a graph containing edges (A B) (B C) and (C A). A graph with no cycles at all is called acyclic; a directed graph with no cycles is specifically called a directed acyclic graph or DAG a structure that shows up constantly in dependency graphs task scheduling and the computation graphs underlying automatic differentiation.

---

### 5.1 Connectivity Through Paths

Two vertices are said to be connected if at least one path exists between them even if that path is long and indirect passing through several intermediate vertices. This idea of reachability through a chain of edges is exactly what powers "degrees of separation" features and shortest path routing.

```python
def path_exists(start, end, edges):
    from collections import deque
    adjacency = {}
    for (u, v) in edges:
        adjacency.setdefault(u, []).append(v)
        adjacency.setdefault(v, []).append(u)

    visited = {start}
    queue = deque([start])
    while queue:
        current = queue.popleft()
        if current == end:
            return True
        for neighbor in adjacency.get(current, []):
            if neighbor not in visited:
                visited.add(neighbor)
                queue.append(neighbor)
    return False

edges = {("A", "B"), ("B", "C"), ("D", "E")}
print(path_exists("A", "C", edges))  # True, via B
print(path_exists("A", "D", edges))  # False, no connecting edge at all
```

---

## 6. Adjacency Matrix Representation

An adjacency matrix represents a graph with V vertices as a V by V grid of numbers exactly as introduced in the relations lesson two lessons back. The entry in row u column v is 1 or the edge weight if an edge exists from u to v and 0 otherwise. For an undirected graph the matrix is always symmetric across its diagonal since an edge between u and v means the same connection is recorded from both sides.

The adjacency matrix makes checking whether a specific edge exists extremely fast a single lookup regardless of graph size but it uses space proportional to the vertex count squared even if the graph has very few actual edges. This makes it a poor fit for sparse graphs graphs with far fewer edges than the maximum possible that describes most large real world graphs such as social networks or the web.

|  | A | B | C |
|---|---|---|---|
| A | 0 | 1 | 0 |
| B | 1 | 0 | 1 |
| C | 0 | 1 | 0 |

```python
import numpy as np

vertices = ["A", "B", "C"]
index = {v: i for i, v in enumerate(vertices)}
edges = {("A", "B"), ("B", "A"), ("B", "C"), ("C", "B")}

matrix = np.zeros((len(vertices), len(vertices)), dtype=int)
for (u, v) in edges:
    matrix[index[u], index[v]] = 1

print(matrix)
# [[0 1 0]
#  [1 0 1]
#  [0 1 0]]
print((matrix == matrix.T).all())   # True
```

---

## 7. Adjacency List Representation

An adjacency list represents a graph as a dictionary or array mapping each vertex to the list of vertices it directly connects to. Instead of storing a full grid with mostly zeros it stores only the connections that actually exist that uses space proportional to the number of edges rather than the number of vertices squared.

This makes the adjacency list the standard choice for sparse graphs that is the overwhelming majority of graphs encountered in practice: a social network with a billion users each having a few hundred friends has far far fewer edges than the roughly one billion squared entries a full adjacency matrix would require.

```python
adjacency_list = {
    "A": ["B", "E", "F"],
    "B": ["A", "C", "F"],
    "C": ["B", "D"],
    "D": ["C", "E"],
    "E": ["A", "D", "F"],
    "F": ["A", "B", "E"],
}

print(adjacency_list["A"])  # ['B', 'E', 'F']: A's direct neighbors
print("B" in adjacency_list["A"])  # True: A connects directly to B
```

| Representation | Space used | Best for |
|---|---|---|
| Adjacency matrix | Vertex count squared | Dense graphs fast direct edge lookup |
| Adjacency list | Proportional to edge count | Sparse graphs most real world graphs |

---

## 8. Connected Components

A connected component is a maximal group of vertices where every vertex can reach every other vertex in the group through some path and no vertex outside the group can reach into it. A graph can consist of a single connected component meaning everything is reachable from everything else or it can be split into several separate components with no paths crossing between them at all.

Finding connected components is a standard graph algorithm typically done with a breadth first or depth first search started from an unvisited vertex expanding outward until nothing new is reachable then repeating from any vertex not yet visited. In a social network connected components correspond to isolated clusters of users with no path of mutual connections linking one cluster to another.

```python
def connected_components(vertices, edges):
    adjacency = {v: [] for v in vertices}
    for (u, v) in edges:
        adjacency[u].append(v)
        adjacency[v].append(u)

    visited = set()
    components = []
    for start in sorted(vertices):
        if start in visited:
            continue
        component = set()
        stack = [start]
        while stack:
            node = stack.pop()
            if node not in component:
                component.add(node)
                visited.add(node)
                stack.extend(adjacency[node])
        components.append(sorted(component))
    return components

vertices = {"A", "B", "C", "D", "E"}
edges = {("A", "B"), ("B", "C"), ("D", "E")}
print(connected_components(vertices, edges))
# [['A', 'B', 'C'], ['D', 'E']]
```

---

### 8.1 Components in Directed Graphs

Connectivity in a directed graph is more subtle. A strongly connected component requires that every vertex can reach every other vertex following edges strictly in their given direction. A weakly connected component only requires connectivity once edge direction is ignored exactly as done in the worked example later in this lesson. One weakly connected component can split into several strongly connected components once direction is respected. In the citation example P1 P2 and P3 form one weak component but since citations only point backwards in time no paper can reach back to itself and each of the three papers is its own strongly connected component.

---

## 9. AI Relevance: Knowledge Graphs

A knowledge graph stores facts as a directed graph: each vertex is an entity such as a person place or concept and each edge is a labeled relationship connecting two entities such as "was born in" or "is a subclass of." A fact like "Marie Curie was born in Warsaw" becomes a directed edge labeled "was born in" from the vertex Marie Curie to the vertex Warsaw.

Because knowledge graphs are graphs every tool from this lesson applies directly: answering a multi-hop question such as "in which country was the winner of a particular prize born" is a path finding problem tracing a chain of edges from one entity through intermediate entities to a final answer. Retrieval augmented generation systems increasingly pull structured context from knowledge graphs precisely because the graph structure makes these multi-hop relationships explicit and traceable.

Knowledge graph embeddings take this one step further by learning a vector for each vertex and each relation type such that graph structure like which entities connect via which edges is approximately preserved in the geometry of the vector space bridging the discrete graph representation covered here with the continuous vector representations used elsewhere in machine learning.

---

## 10. AI Relevance: Graph Neural Networks

A graph neural network is a model architecture built to operate directly on graph structured data rather than forcing that data into a flat vector or a grid first. At its core a graph neural network layer updates each vertex's representation by aggregating information from its direct neighbors exactly the neighbor set an adjacency list already stores then repeats this process across several layers so information can propagate further across the graph with each additional layer.

This is why the vocabulary in this lesson is a direct prerequisite for graph neural networks: a network's "receptive field" corresponds to how many hops away in the graph a vertex can gather information from and with k message passing layers that is k hops degree affects how much a hub vertex influences its neighbors relative to a low degree vertex and whether the graph is directed or undirected changes exactly which neighbors are aggregated from.

Message passing the standard term for how a graph neural network layer updates a vertex is worth connecting explicitly back to the adjacency list from section 7: at each layer a vertex looks up its neighbor list gathers a representation from each neighbor and combines them that is exactly the lookup pattern shown in the adjacency list code example just repeated with learned aggregation instead of a raw print statement.

---

## 11. AI Relevance: HNSW and Approximate Nearest Neighbor Search

HNSW short for hierarchical navigable small world is a graph based algorithm for approximate nearest neighbor search: it builds a multi-layer graph over a collection of embedding vectors where each vertex is a vector and edges connect vectors that are close to each other then answers a nearest neighbor query by walking the graph greedily toward the query point rather than comparing against every single stored vector.

Every concept in this lesson maps directly onto how HNSW works: vertices are embeddings edges are proximity links and the search procedure is a path finding walk through the graph toward increasingly close vertices layer by layer. The exact mathematics of how these approximate nearest neighbor graphs are built and searched is covered in the HNSW lesson of the ANN Search Algorithms module in the RAG and Vector Search course; this lesson only needs you to recognize that HNSW is structurally exactly the kind of graph defined in section 1.

---

## 12. AI Relevance: Social Network Analysis

Social network analysis treats a network of people as a graph directly: vertices are accounts or individuals and edges are friendships follows or interactions. Nearly every question asked about a social network is a graph theory question in disguise: "how many degrees of separation between two users" is a shortest path question "who are the influential hubs" is a degree question and "which users form an isolated clique" is a connected components question.

Community detection the task of automatically discovering clusters of closely connected users generalizes the connected components idea from section 8: instead of requiring a path to exist at all it looks for groups of vertices that are much more densely connected to each other than to the rest of the graph even when the whole network technically forms one single connected component.

> **Six degrees of separation**
> 
> The famous "six degrees of separation" idea is a shortest path statement about the graph of human acquaintance: the shortest path between almost any two people following the "knows" edge tends to be short. It comes from Stanley Milgram's letter forwarding experiments in the 1960s where letters that arrived took about six steps on average. Facebook's own 2016 analysis of its friendship graph found an average of about three and a half people in between any two users.

---

## 13. Worked Example

A small citation network has papers P1 through P5 with directed edges representing "cites": P1 cites P2 P2 cites P3 P1 cites P3 P4 cites P5. Build the adjacency list compute the out-degree of P1 and the in-degree of P3 and determine whether P4 and P5 belong to the same connected component as P1 P2 and P3 if direction is ignored.

```python
def connected_components(vertices, edges):
    adjacency = {v: [] for v in vertices}
    for (u, v) in edges:
        adjacency[u].append(v)
        adjacency[v].append(u)

    visited = set()
    components = []
    for start in sorted(vertices):
        if start in visited:
            continue
        component = set()
        stack = [start]
        while stack:
            node = stack.pop()
            if node not in component:
                component.add(node)
                visited.add(node)
                stack.extend(adjacency[node])
        components.append(sorted(component))
    return components

directed_edges = [("P1", "P2"), ("P2", "P3"), ("P1", "P3"), ("P4", "P5")]

adjacency_list = {}
for (u, v) in directed_edges:
    adjacency_list.setdefault(u, []).append(v)

print(adjacency_list)
# {'P1': ['P2', 'P3'], 'P2': ['P3'], 'P4': ['P5']}

out_degree_P1 = len(adjacency_list.get("P1", []))
in_degree_P3 = sum(1 for (u, v) in directed_edges if v == "P3")
print("out-degree P1:", out_degree_P1)  # out-degree P1: 2
print("in-degree P3:", in_degree_P3)    # in-degree P3: 2

vertices = {"P1", "P2", "P3", "P4", "P5"}
print(connected_components(vertices, directed_edges))
# [['P1', 'P2', 'P3'], ['P4', 'P5']]
```

P4 and P5 do not share a connected component with P1 P2 and P3 since no chain of edges in either direction links the two groups; this citation network actually forms two entirely separate research clusters with no cross-citation between them.

This same pattern treating direction loosely to ask a connectivity question while treating it strictly to ask a degree or path question comes up constantly in practice: a citation network is inherently directed for measuring influence but "which papers form a research cluster" is often a question about undirected reachability.

---

## 14. Common Mistakes

- Treating a directed graph as if edges were automatically bidirectional and assuming an edge from A to B implies an edge from B to A.
- Using an adjacency matrix for a large sparse graph wasting enormous amounts of memory storing mostly zero entries instead of using an adjacency list.
- Confusing degree with in-degree or out-degree in a directed graph; these are three different non-interchangeable numbers.
- Assuming two vertices are connected just because they are both in a large graph without checking that an actual path exists between them.
- Forgetting that a cycle requires returning to the exact starting vertex without repeating any other vertex along the way and miscounting a path that merely revisits an intermediate vertex as a cycle.

A useful habit before writing any graph code is to state out loud whether the graph is directed or undirected and whether it is weighted or unweighted since every one of these common mistakes traces back to silently assuming the wrong answer to one of those two questions.

---

## 15. Practice

Complete the function below to compute the degree of every vertex in an undirected graph then use it to identify the vertex with the highest degree using max with a key. Replace the pass line so each edge adds 1 to both of its vertices. The expected result is {'A': 3 'B': 2 'C': 2 'D': 1 'E': 0} and the graph's most connected hub.

```python
def all_degrees(vertices: set, edges: set) -> dict:
    degrees = {v: 0 for v in sorted(vertices)}
    for (u, v) in edges:
        pass
    return degrees

vertices = {"A", "B", "C", "D", "E"}
edges = {("A", "B"), ("A", "C"), ("A", "D"), ("B", "C")}

degrees = all_degrees(vertices, edges)
print(degrees)
```

As an extension modify all_degrees to also report in-degree and out-degree separately if given a directed edge set reusing the same counting approach but tallying source and target vertices independently.

> **Answer**
> 
> Inside the loop write degrees[u] += 1 and degrees[v] += 1. Then max(degrees, key=degrees.get) returns A the hub with degree 3. A quick check: the degrees add up to 8 which is twice the 4 edges because every edge touches two vertices.

---

## Key Takeaway

A graph reduces to two ideas vertices and the edges connecting them but that simple structure supports an enormous vocabulary: directed versus undirected weighted versus unweighted degree paths cycles and connected components all of which can be stored in code as either an adjacency matrix or an adjacency list with the list preferred for the sparse graphs that dominate real applications.

This vocabulary is not academic scaffolding; it is the literal structure underneath knowledge graphs graph neural networks HNSW based approximate nearest neighbor search and social network analysis. Whenever data has a natural notion of "these things are connected to those things" reaching for graph theory first rather than forcing the data into a flat table is usually the right instinct.

