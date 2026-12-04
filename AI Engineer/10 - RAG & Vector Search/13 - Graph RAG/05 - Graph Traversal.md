# Graph Traversal

*AI Engineer › RAG & Vector Search › Graph RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/graph-traversal

The previous lesson covered graph construction assembling entities and relations into a full graph. This lesson covers graph traversal actually navigating that constructed graph to answer real questions.

![A starting node navigating along relationships to find relevant information](../images/graph-traversal/1785845339810-310823272.png)

*This is exactly what graph traversal does: it moves from node to node along relationships to find what is relevant.*

---

## 1. Introduction

### 1.1 What is it?

Graph traversal navigates a knowledge graph by following edges from node to node gathering the connected facts needed to answer a question.

### 1.2 Why does it exist?

Graph traversal exists because a constructed knowledge graph is only useful if there is a way to actually navigate it and find the specific connections needed for a given question.

### 1.3 Why should you learn it?

Graph traversal is how a Graph RAG system turns a question into a small set of connected facts. It makes the multi-hop retrieval idea from the advanced RAG module concrete. Instead of hoping several text chunks happen to connect the system follows explicit edges from one entity to the next.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Following a chain of connections on a map from one city to a connecting road to a destination is exactly how you find a route between two places. Graph traversal follows this same connection-by-connection path through a knowledge graph.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A question requires following a specific chain of relationships like who founded the company that makes a specific product through a knowledge graph. Graph traversal solves this by navigating exactly this chain of edges to find the answer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without graph traversal a knowledge graph would just be a static structure with no way to actually navigate it and answer real relationship-based questions.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Graph traversal | Navigating a knowledge graph by following edges between nodes |
| Breadth-first traversal | Exploring all nearby nodes before moving further out |
| Depth-first traversal | Following one path as deeply as possible before backtracking |

### 3.2 Fundamental principles

Starting from the node AlgoCorp following the founded_by edge reaches Jane Smith then following the born_in edge reaches 1985.

![Starting from node AlgoCorp following founded_by edge to Jane Smith following born_in edge to 1985](../images/graph-traversal/1785796307252-440667036.png)

*This edge-by-edge navigation is exactly what defines graph traversal chaining connections to reach an answer several steps removed from the starting point.*

### 3.3 Important components

- A starting node. In Graph RAG it comes from entity linking which matches names in the question such as AlgoPhone to nodes in the graph.
- Edges built in the earlier lessons of this module. Each edge has a type and a direction that decide which connections can be followed.
- A traversal strategy that decides the order in which nodes are explored.
- Limits such as maximum depth and maximum number of facts that keep the result small enough for the prompt.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Identify the starting entity relevant to the question.
> - Choose a traversal strategy such as breadth-first or depth-first.
> - Follow edges from the starting node gathering connected entities and facts.
> - Stop once enough information has been gathered to answer the question or a depth limit is reached.

### 4.2 Internal processing

Traversal strategies include breadth-first exploring nearby nodes first depth-first following one path deeply first and shortest path finding the quickest connection between two nodes.

![Traversal strategies including breadth-first exploring nearby nodes first depth-first following one path deeply first and shortest path finding quickest connection](../images/graph-traversal/1785796308820-383475977.png)

*Choosing the right strategy depends on exactly what kind of question is being asked and how the relevant information is distributed across the graph.*

### 4.3 Data flow

Unbounded traversal risks exploring the entire graph. In a real graph a few nodes have huge numbers of edges. A node like India or Python may connect to lakhs of other nodes. These are called supernodes. One hop through a supernode can explode the result. Bounded traversal limits depth and also filters by relation type and caps how many neighbours are taken from each node.

![A multi-hop question covered in advanced RAG module being answered by graph traversal following edges](../images/graph-traversal/1785796310261-135864161.png)

*This connection is exactly why Graph RAG introduced in the advanced RAG module and covered in depth throughout this module handles multi-hop questions so naturally.*

In a Graph RAG query the flow is simple. Link the entities in the question to seed nodes. Collect the facts within one or two hops using only relation types that matter. Turn those facts into short lines of text. Add them to the prompt as context for the LLM.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Unbounded traversal risks exploring the entire graph while bounded traversal produces efficient focused exploration limited to what is actually relevant.

![Unbounded traversal risking exploring entire graph and bounded traversal producing efficient focused exploration](../images/graph-traversal/1785796311808-745676517.png)

*This bounding is exactly what keeps graph traversal practical and efficient similar to the depth limits covered for recursive RAG in an earlier module.*

### 5.2 Component interaction

- Graph traversal navigates the graph produced by graph construction covered in the previous lesson.
- It formalizes the multi-hop retrieval concept covered in the advanced RAG module using explicit graph edges instead of implicit text connections.
- Cypher queries covered in the next lesson provide a formal language for expressing precise traversal patterns.

### 5.3 Scalability considerations

Graph databases store each node's edges next to the node so following an edge does not need a table scan. That keeps one hop cheap. The cost grows with the number of neighbours at each level. With an average of 50 neighbours two hops can touch 2,500 nodes and three hops 1,25,000. So depth limits matter more than raw database speed.

### 5.4 Where it fits in production

Graph traversal fits into every Graph RAG query pipeline as the core mechanism for actually finding answers within the knowledge graph.

---

## 6. Examples

### 6.1 Beginner example

Answer this question by tracing edges by hand. When was the founder of the company that makes AlgoPhone born?

| Hop | From | Edge | To |
|---|---|---|---|
| 1 | AlgoPhone | MADE_BY | AlgoCorp |
| 2 | AlgoCorp | FOUNDED_BY | Jane Smith |
| 3 | Jane Smith | BORN_IN | 1985 |

Three hops give the answer 1985. A vector search would need all three facts to sit in retrieved chunks at the same time. The graph gets there by following edges.

### 6.2 Intermediate example

The follow function in section 7 does this programmatically. You pass a start node and a list of relation types and it walks them in order. This is a fixed path query. The bounded_bfs function does the other common job which is collecting everything near an entity up to a depth limit.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Enterprise knowledge graph applications commonly use bounded graph traversal to answer relationship-based questions such as finding all direct reports of a manager or tracing a product's supply chain dependencies.

---

## 7. Code Implementation

### 7.1 Complete implementation

This code runs as is. It stores the graph as adjacency lists in both directions. It answers a fixed three hop question and collects the neighbourhood of a node and finds a shortest path with networkx.

```python
from collections import deque

import networkx as nx

edges = [
    ("AlgoPhone", "MADE_BY", "AlgoCorp"),
    ("AlgoCorp", "FOUNDED_BY", "Jane Smith"),
    ("Jane Smith", "BORN_IN", "1985"),
    ("AlgoCorp", "HEADQUARTERED_IN", "Bengaluru"),
    ("Rahul Verma", "WORKS_AT", "AlgoCorp"),
    ("Rahul Verma", "REPORTS_TO", "Jane Smith"),
]

graph = {}
incoming = {}
for s, rel, o in edges:
    graph.setdefault(s, []).append((rel, o))
    incoming.setdefault(o, []).append((rel, s))


def follow(start, relations):
    frontier = [start]
    for rel in relations:
        frontier = [o for node in frontier for r, o in graph.get(node, []) if r == rel]
    return frontier


def bounded_bfs(start, max_depth):
    visited = {start}
    queue = deque([(start, 0)])
    facts = []
    while queue:
        node, depth = queue.popleft()
        if depth == max_depth:
            continue
        out_edges = [(f"{node} -{rel}-> {n}", n) for rel, n in graph.get(node, [])]
        in_edges = [(f"{n} -{rel}-> {node}", n) for rel, n in incoming.get(node, [])]
        for fact, neighbor in out_edges + in_edges:
            if fact not in facts:
                facts.append(fact)
            if neighbor not in visited:
                visited.add(neighbor)
                queue.append((neighbor, depth + 1))
    return facts


print("Founder birth year:", follow("AlgoPhone", ["MADE_BY", "FOUNDED_BY", "BORN_IN"]))

print("Facts within 1 hop of AlgoCorp:")
for fact in bounded_bfs("AlgoCorp", max_depth=1):
    print(" ", fact)

g = nx.Graph()
g.add_edges_from((s, o) for s, _, o in edges)
print("Shortest path:", nx.shortest_path(g, "Rahul Verma", "Bengaluru"))
```

Running it prints:

```text
Founder birth year: ['1985']
Facts within 1 hop of AlgoCorp:
  AlgoCorp -FOUNDED_BY-> Jane Smith
  AlgoCorp -HEADQUARTERED_IN-> Bengaluru
  AlgoPhone -MADE_BY-> AlgoCorp
  Rahul Verma -WORKS_AT-> AlgoCorp
Shortest path: ['Rahul Verma', 'AlgoCorp', 'Bengaluru']
```

### 7.2 Code explanation

- follow walks a fixed sequence of relation types. Each step keeps only neighbours reached through the next required relation.
- bounded_bfs uses collections.deque so taking from the front of the queue is O(1). A plain list with pop(0) is O(n) per call.
- It looks at outgoing and incoming edges. Without incoming edges the facts AlgoPhone MADE_BY AlgoCorp and Rahul Verma WORKS_AT AlgoCorp would be missed.
- The visited set stops cycles such as Rahul Verma to AlgoCorp to Jane Smith and back to Rahul Verma from looping forever.
- The facts are returned as readable lines so they can go straight into an LLM prompt.

### 7.3 Best coding practices

- Always bound traversal depth preventing runaway exploration on large or densely connected graphs.
- Track visited nodes to avoid infinite loops when the graph contains cycles.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Neo4j runs traversals through Cypher patterns. Its Graph Data Science library adds BFS and DFS and shortest path algorithms.
- networkx offers bfs_edges and dfs_edges and shortest_path for in memory graphs.
- Apache TinkerPop Gremlin is a traversal language supported by Amazon Neptune and JanusGraph.

### 8.2 Frameworks

Most graph database platforms provide optimized built-in traversal algorithms rather than requiring manual implementation.

### 8.3 Tools

Graph visualization tools help inspect traversal paths making it easier to understand and debug query results.

### 8.4 When to use each

Use breadth-first traversal for finding nearby connections broadly and depth-first or shortest path for tracing specific deep chains of relationships.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Directly answers relationship-based multi-hop questions by following explicit graph connections.
- Efficient and precise when the graph is well indexed and traversal is properly bounded.

### 9.2 Drawbacks

- Unbounded traversal can become slow or impractical on large densely connected graphs.
- Traversal quality depends entirely on how complete and accurate the underlying graph is.

### 9.3 Trade-offs

Graph traversal offers precise direct relationship answers but requires a well-constructed properly indexed graph to work efficiently.

### 9.4 Common mistakes

- Not bounding traversal depth risking excessive exploration on large graphs.
- Not tracking visited nodes causing infinite loops on graphs containing cycles.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice always bounds traversal depth and uses a dedicated graph database's optimized traversal algorithms rather than manual implementations.

### 10.2 Optimization techniques

Index frequently traversed relationship types keeping traversal fast even as the graph grows large.

### 10.3 Performance recommendations

Choose the traversal strategy breadth-first depth-first or shortest path based on the specific shape of the question being answered.

---

## 11. Real Company Usage

### 11.1 Microsoft

Microsoft's open source GraphRAG has a local search mode. It finds the entities in the question and then gathers their neighbouring entities and relationships and linked text chunks as context. That is bounded traversal feeding an LLM.

### 11.2 LinkedIn

LinkedIn's 2024 customer service paper retrieved related past tickets by traversing a graph built from them. The paper reports better retrieval than plain text search.

### 11.3 Amazon

Amazon Neptune is a managed graph database that supports Gremlin and openCypher traversals. AWS documents graph use cases such as fraud detection and knowledge graphs.

### 11.4 Production architecture

A typical Graph RAG query links entities in the question then runs a bounded traversal in the graph database then converts the facts to text and passes them to the LLM with the question.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a bounded graph traversal function and use it to answer a multi-hop relationship question.

### 12.2 Step-by-step implementation

1. Use the knowledge graph built in the previous lesson's hands-on project.
2. Implement a bounded breadth-first traversal function.
3. Test it on a question requiring two or three hops through the graph.
4. Verify the traversal correctly finds the connected facts needed to answer the question.

### 12.3 Production-ready approach

A production-ready approach uses a dedicated graph database's optimized traversal algorithms with well-indexed relationship types for fast queries.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not bounding traversal depth causing excessive exploration and slow queries on large graphs.

### 13.2 Debugging techniques

If traversal results seem incomplete or wrong verify the depth limit and traversal strategy actually fit the shape of the question being asked.

### 13.3 Monitoring

Monitor traversal query latency especially as the graph grows watching for performance degradation.

### 13.4 Logging

Log the traversal path taken for each query making it easier to debug incorrect or incomplete relationship answers.

### 13.5 Security

Ensure traversal respects access control boundaries not following edges into content the user is not authorized to see.

### 13.6 Cost optimization

Bounded well-indexed traversal keeps query cost low even as the underlying knowledge graph grows large.

---

## 14. Summary

### 14.1 Key takeaways

- Graph traversal navigates a knowledge graph by following edges between nodes.
- It directly answers relationship-based multi-hop questions by chaining connections.
- It should always be bounded to prevent excessive inefficient exploration.

### 14.2 Important points to remember

- Always bound traversal depth for efficiency and safety.
- Choose a traversal strategy that fits the shape of the specific question.
- The next lesson covers Cypher queries expressing precise graph queries formally.

### 14.3 Quick revision

Graph traversal navigates a knowledge graph by following edges between nodes directly answering relationship-based multi-hop questions by chaining connections. The next lesson covers Cypher queries exploring a formal language for expressing these traversal patterns precisely and efficiently.

