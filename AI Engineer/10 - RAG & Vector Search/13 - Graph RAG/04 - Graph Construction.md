# Graph Construction

*AI Engineer › RAG & Vector Search › Graph RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/graph-construction

The previous lesson covered relation extraction identifying how extracted entities connect. This lesson covers graph construction assembling extracted entities and relations into a complete working knowledge graph.

![Extracted entities and extracted relations assembled into an actual graph structure](../images/graph-construction/1785845338258-45028881.png)

*This is exactly what graph construction does: it turns extracted entities and relations into a real queryable graph.*

---

## 1. Introduction

### 1.1 What is it?

Graph construction assembles extracted entities and relations into a complete knowledge graph resolving duplicates and ensuring overall consistency.

### 1.2 Why does it exist?

Graph construction exists because raw extracted entities and relations from many documents need to be merged and deduplicated into one coherent usable graph.

### 1.3 Why should you learn it?

Graph construction is the practical assembly step that turns entity and relation extraction covered in the previous two lessons into an actual usable knowledge graph.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Combining notes from several different meetings into one master document means recognizing when two notes actually refer to the same person or decision rather than treating them as separate. Graph construction performs this same merging and deduplication.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Entities extracted from thousands of documents include many duplicate mentions of the same real-world entity like Jane Smith appearing as both Jane Smith and J. Smith. Graph construction solves this by merging these duplicates into a single canonical node.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without graph construction as a distinct step extracted entities and relations from many separate documents would remain fragmented rather than forming one coherent connected graph.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Graph construction | Assembling extracted entities and relations into a complete knowledge graph |
| Entity resolution | Identifying when different mentions refer to the same real-world entity |
| Canonical node | The single merged representation of an entity after resolving duplicates |

### 3.2 Fundamental principles

Extracted entities and extracted relations both feed into two jobs. The first job merges duplicate mentions into one node. The second job rewrites every relation so it points at those merged nodes. Only then are nodes and edges written to the graph store.

![Extracted entities and extracted relations feeding into merge duplicates build graph producing complete knowledge graph](../images/graph-construction/1785796221517-185900073.png)

*This assembly step is exactly what turns the separate outputs of entity extraction and relation extraction covered in the previous two lessons into one usable structure.*

The second job is easy to forget. If Jane Smith and J. Smith are merged but a triple still says J. Smith FOUNDED AlgoCorp then the edge either fails to load or creates a stray duplicate node. Every relation must be remapped to the canonical id of its subject and object.

### 3.3 Important components

- Extracted entities and relations covered in the previous two lessons as raw input.
- An entity resolution step merging duplicate mentions of the same real-world entity.
- A quality validation step checking the resulting graph for consistency and completeness.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect extracted entities and relations from entity and relation extraction covered in the previous two lessons.
> - Resolve duplicate entity mentions into single canonical nodes.
> - Assemble the resolved entities and their relations into the graph structure.
> - Validate the resulting graph for consistency and completeness.

### 4.2 Internal processing

Entity resolution decides that Jane Smith and J. Smith are the same entity and merges them into one canonical node. It usually runs in three stages. Normalisation lowercases names and strips suffixes such as Pvt Ltd and maps known aliases like Bangalore to Bengaluru. Blocking compares only mentions of the same type so a Person is never matched with a Location. Matching then applies rules or string similarity or embedding similarity to decide if two mentions are one entity.

![Entity resolution identifying Jane Smith and J. Smith as the same entity merging into single canonical node](../images/graph-construction/1785796223089-454483956.png)

*This deduplication step is exactly what prevents a knowledge graph from becoming fragmented with many separate nodes representing the same real-world thing.*

Matching must also handle ambiguity. J. Smith fits Jane Smith but it also fits John Smith. When a mention fits more than one candidate the safe choice is to keep it separate and send it for review. A wrong merge joins two real people into one node and is much harder to undo than a missed merge.

### 4.3 Data flow

Batch construction builds the entire graph at once from a corpus. Incremental construction adds new entities and relations as new documents arrive. Incremental runs must resolve each new mention against nodes already in the graph and must also remove edges whose source document was deleted.

![Batch construction building entire graph at once from a corpus and incremental construction adding new entities and relations over time](../images/graph-construction/1785796224642-441038629.png)

*Choosing between these two approaches depends on whether the underlying content is static or continuously growing over time.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A constructed graph gets validated for consistency and completeness catching structural issues before the graph gets used in production.

![A constructed graph being validated for consistency and completeness](../images/graph-construction/1785796226168-910355440.png)

*This validation step is exactly what ensures the knowledge graph is reliable and trustworthy before it becomes part of a production Graph RAG system.*

### 5.2 Component interaction

- Graph construction combines entity extraction and relation extraction both covered in the previous two lessons into one assembled structure.
- It produces the actual knowledge graph covered earlier in this module ready for storage and querying.
- Graph traversal covered in the next lesson navigates exactly this constructed graph to answer questions.

### 5.3 Scalability considerations

Comparing every mention with every other mention is quadratic. One lakh mentions means about five billion pairs. Blocking by type and by a cheap key such as the first three letters of the normalised name cuts this to a small fraction. For fuzzy matching at scale teams embed the names and use an approximate nearest neighbour index from the vector search modules to fetch only the closest candidates.

### 5.4 Where it fits in production

Graph construction fits into every production knowledge graph pipeline as the essential assembly stage following extraction.

---

## 6. Examples

### 6.1 Beginner example

Merge these five mentions by hand: Jane Smith and J. Smith and AlgoCorp and AlgoCorp Pvt Ltd and Bangalore and Bengaluru. You should end up with three nodes if you know only one Smith exists in the data.

| Canonical node | Type | Aliases |
|---|---|---|
| Jane Smith | Person | Jane Smith and J. Smith |
| AlgoCorp Pvt Ltd | Organization | AlgoCorp and AlgoCorp Pvt Ltd |
| Bengaluru | Location | Bangalore and Bengaluru |

### 6.2 Intermediate example

Loading into Neo4j should be idempotent so running the pipeline twice does not double every node. A uniqueness constraint plus MERGE gives that. The edges parameter is a list of already resolved triples.

```cypher
CREATE CONSTRAINT entity_id IF NOT EXISTS
FOR (e:Entity) REQUIRE e.id IS UNIQUE;

UNWIND $edges AS edge
MERGE (s:Entity {id: edge.subject})
  ON CREATE SET s.type = edge.subject_type
MERGE (o:Entity {id: edge.object})
  ON CREATE SET o.type = edge.object_type
MERGE (s)-[r:RELATED {type: edge.predicate}]->(o)
SET r.sources = coalesce(r.sources, []) + edge.doc_id;
```

MERGE creates a node or edge only if it does not already exist. The SET line appends the source document id so each edge keeps its provenance. Run the constraint once and the UNWIND statement for every batch as two separate queries. Cypher cannot take a relationship type as a parameter so the predicate is stored as a property here. The APOC procedure apoc.merge.relationship can create properly typed edges such as FOUNDED from a variable.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Microsoft's GraphRAG merges entities that share the same name and type across all chunks and then asks an LLM to summarise the combined descriptions into one. It also groups the finished graph into communities with the Leiden algorithm and writes a summary for each community. Those summaries are what its global search answers from.

---

## 7. Code Implementation

### 7.1 Complete implementation

This version runs as is with networkx. It resolves mentions then remaps every triple to canonical nodes then builds a directed multigraph. It merges duplicate edges while keeping the list of source documents.

```python
import re
from collections import defaultdict

import networkx as nx

mentions = [
    {"name": "Jane Smith", "type": "Person", "doc": "d1"},
    {"name": "J. Smith", "type": "Person", "doc": "d2"},
    {"name": "AlgoCorp", "type": "Organization", "doc": "d1"},
    {"name": "AlgoCorp Pvt Ltd", "type": "Organization", "doc": "d2"},
    {"name": "Bengaluru", "type": "Location", "doc": "d1"},
    {"name": "Bangalore", "type": "Location", "doc": "d3"},
    {"name": "John Smith", "type": "Person", "doc": "d3"},
]

triples = [
    ("Jane Smith", "FOUNDED", "AlgoCorp", "d1"),
    ("J. Smith", "FOUNDED", "AlgoCorp Pvt Ltd", "d2"),
    ("AlgoCorp", "HEADQUARTERED_IN", "Bangalore", "d3"),
    ("Priya", "WORKS_AT", "AlgoCorp", "d4"),
]

ALIASES = {"bangalore": "bengaluru"}
SUFFIXES = r"\b(pvt|private|ltd|limited|inc)\b\.?"


def normalize(name):
    key = re.sub(SUFFIXES, "", name.lower())
    key = re.sub(r"[^a-z ]", " ", key)
    key = " ".join(key.split())
    return ALIASES.get(key, key)


def same_person(a, b):
    first_a, *_, last_a = a.split()
    first_b, *_, last_b = b.split()
    if last_a != last_b:
        return False
    return first_a == first_b or len(first_a) == 1 or len(first_b) == 1


def resolve(mentions):
    canonical, nodes, review = {}, {}, []
    for m in sorted(mentions, key=lambda m: -len(m["name"])):
        key = normalize(m["name"])
        candidates = [
            node_id for node_id, node in nodes.items()
            if node["type"] == m["type"]
            and (node["key"] == key or (m["type"] == "Person" and same_person(node["key"], key)))
        ]
        if len(candidates) > 1:
            review.append((m["name"], candidates))
        match = candidates[0] if len(candidates) == 1 else None
        if match is None:
            match = m["name"]
            nodes[match] = {"type": m["type"], "key": key, "aliases": set()}
        nodes[match]["aliases"].add(m["name"])
        canonical[m["name"]] = match
    return nodes, canonical, review


def build_graph(mentions, triples):
    nodes, canonical, review = resolve(mentions)
    g = nx.MultiDiGraph()
    for node_id, node in nodes.items():
        g.add_node(node_id, type=node["type"], aliases=sorted(node["aliases"]))
    sources = defaultdict(set)
    rejected = []
    for s, p, o, doc in triples:
        if s not in canonical or o not in canonical:
            rejected.append((s, p, o))
            continue
        sources[(canonical[s], p, canonical[o])].add(doc)
    for (s, p, o), docs in sources.items():
        g.add_edge(s, o, key=p, sources=sorted(docs))
    return g, rejected, review


g, rejected, review = build_graph(mentions, triples)
for node, data in g.nodes(data=True):
    print(node, data["type"], data["aliases"])
for s, o, p, data in g.edges(keys=True, data=True):
    print(f"{s} -[{p}]-> {o} from {data['sources']}")
print("rejected:", rejected)
print("needs review:", review)
```

Running it prints:

```text
AlgoCorp Pvt Ltd Organization ['AlgoCorp', 'AlgoCorp Pvt Ltd']
Jane Smith Person ['Jane Smith']
John Smith Person ['John Smith']
Bengaluru Location ['Bangalore', 'Bengaluru']
J. Smith Person ['J. Smith']
AlgoCorp Pvt Ltd -[HEADQUARTERED_IN]-> Bengaluru from ['d3']
Jane Smith -[FOUNDED]-> AlgoCorp Pvt Ltd from ['d1']
J. Smith -[FOUNDED]-> AlgoCorp Pvt Ltd from ['d2']
rejected: [('Priya', 'WORKS_AT', 'AlgoCorp')]
needs review: [('J. Smith', ['Jane Smith', 'John Smith'])]
```

AlgoCorp and AlgoCorp Pvt Ltd became one node. Bangalore joined Bengaluru through the alias table. J. Smith was not merged because it fits both Jane Smith and John Smith so it went to the review list. The Priya triple was rejected because Priya was never extracted as an entity.

### 7.2 Code explanation

- normalize lowercases names and removes company suffixes and applies a small alias table.
- resolve only compares mentions of the same type. That is blocking in its simplest form.
- Longer names are processed first so the fullest name such as AlgoCorp Pvt Ltd becomes the canonical id.
- A mention with more than one candidate is kept separate and added to the review list instead of being merged by guess.
- build_graph remaps each triple through canonical before adding the edge and rejects triples that point at unknown entities.
- Duplicate edges from different documents become one edge whose sources list records every document that stated it.

### 7.3 Best coding practices

- Tune the entity resolution similarity threshold carefully avoiding both under-merging and accidentally over-merging distinct entities.
- Validate the final graph structure before deploying it for production queries.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Neo4j and its neo4j-graphrag Python package which includes a SimpleKGPipeline for extraction plus loading.
- networkx for building and checking small graphs in memory as in section 7.
- Splink and dedupe for probabilistic record linkage when entity resolution needs more than simple rules.
- RapidFuzz for fast fuzzy string similarity during matching.

### 8.2 Frameworks

Most knowledge graph construction frameworks provide graph construction as a combined pipeline stage following extraction.

### 8.3 Tools

Simple Cypher checks catch most structural problems. Count nodes with no edges. Count edges whose type is not in the schema. Count nodes that share the same normalised name but were not merged.

### 8.4 When to use each

Use batch construction for static content and incremental construction for continuously growing document collections.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Turns fragmented extracted entities and relations into one coherent connected graph.
- Entity resolution prevents the same real-world entity from becoming multiple disconnected nodes.

### 9.2 Drawbacks

- Entity resolution can be computationally expensive at large scale.
- An overly aggressive or lenient similarity threshold can produce incorrect merges or missed duplicates.

### 9.3 Trade-offs

Graph construction trades additional processing effort for a coherent deduplicated genuinely usable knowledge graph.

### 9.4 Common mistakes

- Not validating the constructed graph missing structural issues before deployment.
- Using a poorly tuned entity resolution threshold causing either excessive merging or excessive fragmentation.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice validates the constructed graph thoroughly and tunes entity resolution carefully against real evaluation data.

### 10.2 Optimization techniques

Use efficient similarity search techniques covered in earlier modules to speed up entity resolution at large scale.

### 10.3 Performance recommendations

Choose incremental construction for continuously growing content avoiding the cost of rebuilding the entire graph repeatedly.

---

## 11. Real Company Usage

### 11.1 Google

Google's Knowledge Graph was launched in 2012 by combining sources such as Freebase and Wikipedia. Merging the same entity across these sources is entity resolution at very large scale.

### 11.2 Wikidata

Wikidata gives every entity one Q identifier and lists alternative names as aliases. Duplicate items are merged by editors and the old id redirects to the surviving one. This is the canonical node idea in public.

### 11.3 Microsoft

Microsoft's open source GraphRAG builds its graph by merging extracted entities by name and type and then summarising each merged entity.

### 11.4 Production architecture

A typical pipeline runs extraction then normalisation and blocking and matching then remaps triples then loads with MERGE then runs validation queries. Ambiguous merges go to a review queue instead of being guessed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a complete graph construction pipeline combining entity extraction relation extraction and entity resolution.

### 12.2 Step-by-step implementation

1. Extract entities and relations from a set of documents using techniques from the previous two lessons.
2. Implement entity resolution to merge duplicate entity mentions.
3. Assemble the resolved entities and relations into a graph database.
4. Validate the resulting graph for consistency and query it to confirm correctness.

### 12.3 Production-ready approach

A production-ready approach uses incremental construction for growing content with continuous entity resolution and validation as new data arrives.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not tuning entity resolution carefully leading to either duplicate nodes for the same entity or incorrectly merged distinct entities.

### 13.2 Debugging techniques

If graph queries return unexpected or incomplete results check whether entity resolution correctly merged or kept separate the relevant entities.

### 13.3 Monitoring

Monitor graph growth entity resolution merge rates and validation results over time.

### 13.4 Logging

Log entity resolution decisions making it easier to audit and debug incorrect merges or missed duplicates.

### 13.5 Security

Ensure graph construction respects access control boundaries not merging or connecting entities across restricted content improperly.

### 13.6 Cost optimization

Use incremental construction for growing content avoiding the cost of repeatedly rebuilding the entire graph from scratch.

---

## 14. Summary

### 14.1 Key takeaways

- Graph construction assembles extracted entities and relations into a complete knowledge graph.
- Entity resolution merges duplicate mentions of the same real-world entity into canonical nodes.
- The resulting graph needs validation for consistency before production use.

### 14.2 Important points to remember

- Tune entity resolution carefully to avoid both under-merging and over-merging.
- Choose batch or incremental construction based on whether content is static or growing.
- The next lesson covers graph traversal navigating the graph to answer questions.

### 14.3 Quick revision

Graph construction assembles extracted entities and relations into a complete knowledge graph using entity resolution to merge duplicate mentions into canonical nodes. The next lesson covers graph traversal exploring how to navigate this constructed graph to actually answer questions.

