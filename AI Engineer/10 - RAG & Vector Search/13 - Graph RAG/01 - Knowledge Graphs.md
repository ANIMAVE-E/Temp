# Knowledge Graphs

*AI Engineer › RAG & Vector Search › Graph RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/knowledge-graphs

The previous module covered agentic RAG where an agent plans and reflects and uses tools to retrieve. This lesson starts the Graph RAG module. Earlier lessons used knowledge graphs inside Graph RAG and knowledge graph RAG without stopping to study them. Here we slow down and learn what a knowledge graph is and how it is modelled before learning how to build one from text.

![Entity A connected to entity B through a labeled relationship forming a knowledge graph](../images/knowledge-graphs/1785845333571-642425652.png)

*This is exactly what a knowledge graph is: entities connected by labeled relationships that capture how they relate.*

---

## 1. Introduction

### 1.1 What is it?

A knowledge graph stores facts as a network. Things such as people and companies and cities are nodes. Facts that connect them are edges with a type such as FOUNDED or ACQUIRED. Both nodes and edges can carry properties such as a founding year. Each fact can be read as a small sentence called a triple: subject then relation then object. For example Sachin Bansal FOUNDED Flipkart.

There are two main ways to store knowledge graphs. A labelled property graph (used by Neo4j and Amazon Neptune and Memgraph) has node labels and relationship types and key value properties and is queried with Cypher or GQL. An RDF graph (used by Wikidata and many government and research datasets) stores everything as triples with global identifiers and is queried with SPARQL. Most RAG projects today use property graphs.

### 1.2 Why does it exist?

Some knowledge is about connections. Who founded the company that acquired PhonePe. Which suppliers feed a factory that had a fire. Which drugs interact with a given medicine. In plain text these facts are scattered across many paragraphs and a model has to piece them together each time. In a graph each fact is stored once and the connections can be followed directly.

### 1.3 Why should you learn it?

Every later lesson in this module builds on this one. Entity extraction finds the nodes. Relation extraction finds the edges. Graph construction merges them into a clean graph. Traversal and Cypher queries read it. Hybrid retrieval combines it with vector search. If the graph model is badly designed every one of those steps gets harder.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a family WhatsApp group where someone asks who is Meena chachi's son in law. Reading old messages to work it out is slow. A family tree on paper answers it in seconds. You find Meena and follow the line to her daughter and then to the daughter's husband. A knowledge graph is that family tree for any domain. It makes relationships explicit so you can follow them.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A venture capital analyst team keeps notes on startups in hundreds of documents. Questions like which of our portfolio companies were founded by ex employees of a given company or which startups were acquired by a company we invested in need several hops across many notes. Text search returns a pile of paragraphs. A knowledge graph of people and companies and investments and acquisitions answers these questions with a short query.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Vector search finds text that sounds similar to the question. It does not know that two documents talk about the same company or that one fact leads to another. A knowledge graph stores entities once and links facts to them so multi step relationship questions become simple lookups.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Knowledge graph | A network of entities (nodes) connected by typed relationships (edges) where both can carry properties |
| Node | One entity such as a person or company or city. In a property graph it has one or more labels such as Person |
| Edge (relationship) | A directed typed connection between two nodes such as FOUNDED from a person to a company |
| Property | A key value detail on a node or edge such as founded 2007 or year 2016 |
| Triple | One fact written as subject then relation then object |
| Schema (ontology) | The allowed node types and relationship types and which types each relationship may connect |
| Entity resolution | Recognising that different names such as Bangalore and Bengaluru refer to the same node |

### 3.2 Fundamental principles

The picture shows a company connected to its founder by a founded_by edge and the founder connected to a year by a born_in edge. It also shows the first modelling choice you face. A birth year is usually better stored as a property on the person node than as its own node because nobody needs to follow edges through a year. Make something a node when you want to connect many things to it such as a city or a company. Make it a property when it is just a detail.

![An entity Company connecting to an entity Founder through founded_by edge and Founder connecting to entity Year through born_in edge](../images/knowledge-graphs/1785795790909-627801117.png)

*This node-and-edge structure is exactly what defines a knowledge graph explicitly representing both entities and how they relate to each other.*

### 3.3 Important components

- Nodes with labels such as Person and Company and City.
- Relationships with a type and a direction such as (Person)-[:FOUNDED]->(Company).
- Properties on nodes and relationships such as a founding year or an acquisition year.
- A schema that lists allowed labels and relationship types and which labels each relationship connects.
- Unique identifiers so the same real world entity is stored only once.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write the questions the graph must answer.
> - From those questions list the entity types and relationship types you need.
> - Decide what is a node and what is a property and set the direction of each relationship.
> - Choose a unique key for each entity type and an alias list for common alternative names.
> - Load facts into a graph database with uniqueness constraints and MERGE so repeats do not create duplicates.
> - Test with the questions from step 1.

### 4.2 Internal processing

A vector database stores chunks of text as embeddings and answers what text is similar to this question. A knowledge graph stores entities and typed links and answers how is this connected to that. They solve different problems so most Graph RAG systems keep both. Graph nodes often link back to the text chunks they came from.

![A vector database covered in an earlier module storing meaning as embeddings and a knowledge graph storing explicit relationships](../images/knowledge-graphs/1785795792373-161977383.png)

*This distinction is exactly why knowledge graphs complement rather than replace the vector-based storage covered throughout earlier modules.*

### 4.3 Data flow

Good fits for knowledge graphs are domains where the links themselves matter. Organisation charts and reporting lines. Citation networks in research. Supply chains and product dependencies. Company ownership and fraud rings in banking. Drug and disease and gene relations in healthcare.

![Knowledge graph use cases including organizational charts research citation networks and product dependency maps](../images/knowledge-graphs/1785795794000-983167582.png)

*These examples show exactly the kind of genuinely relational domains where a knowledge graph provides clear value over plain text storage.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In this module the graph is built from unstructured text. Entities are extracted first and relations second. Then duplicates are merged and the result is loaded into a graph database. The next two lessons cover entity extraction and relation extraction in detail.

![Unstructured text having entities and relationships extracted producing a structured knowledge graph](../images/knowledge-graphs/1785795795810-46070558.png)

*This extraction process is exactly what the next two lessons entity extraction and relation extraction cover in much greater depth.*

### 5.2 Component interaction

- Graph RAG and knowledge graph RAG in the advanced RAG module used knowledge graphs without studying how they are modelled. This module fills that gap.
- In agentic RAG from the previous module a graph query can be one of the agent's tools chosen by retrieval planning.
- Entity extraction in the next lesson is the first step in building a knowledge graph from raw text.

### 5.3 Scalability considerations

Graph databases follow relationships quickly because each node stores direct links to its neighbours so the cost depends on how much of the graph you touch not on its total size. The expensive part is building and cleaning the graph. Extraction errors and duplicate entities grow with the data and need ongoing work.

### 5.4 Where it fits in production

Knowledge graphs fit when relationships between entities are central to the questions people ask. If questions are mostly what does this document say a vector index is simpler and cheaper.

---

## 6. Examples

### 6.1 Beginner example

Here is a tiny property graph of real Indian startup facts in networkx. It answers a two hop question by following edges backwards. Who acquired PhonePe and who founded that company.

```python
import networkx as nx

G = nx.MultiDiGraph()
G.add_node("Flipkart", label="Company", founded=2007, hq="Bengaluru")
G.add_node("PhonePe", label="Company", founded=2015)
G.add_node("Walmart", label="Company")
G.add_node("Sachin Bansal", label="Person")
G.add_node("Binny Bansal", label="Person")

G.add_edge("Sachin Bansal", "Flipkart", type="FOUNDED")
G.add_edge("Binny Bansal", "Flipkart", type="FOUNDED")
G.add_edge("Flipkart", "PhonePe", type="ACQUIRED", year=2016)
G.add_edge("Walmart", "Flipkart", type="ACQUIRED", year=2018)


def incoming(node, rel_type):
    return [src for src, _, data in G.in_edges(node, data=True) if data["type"] == rel_type]


acquirer = incoming("PhonePe", "ACQUIRED")[0]
founders = incoming(acquirer, "FOUNDED")
print("PhonePe was acquired by", acquirer)
print(acquirer, "was founded by", founders)
print("Flipkart properties:", G.nodes["Flipkart"])
for src, dst, data in G.edges(data=True):
    print(f"({src})-[:{data['type']}]->({dst})", {k: v for k, v in data.items() if k != "type"})
```

Output:

```text
PhonePe was acquired by Flipkart
Flipkart was founded by ['Sachin Bansal', 'Binny Bansal']
Flipkart properties: {'label': 'Company', 'founded': 2007, 'hq': 'Bengaluru'}
(Flipkart)-[:ACQUIRED]->(PhonePe) {'year': 2016}
(Walmart)-[:ACQUIRED]->(Flipkart) {'year': 2018}
(Sachin Bansal)-[:FOUNDED]->(Flipkart) {}
(Binny Bansal)-[:FOUNDED]->(Flipkart) {}
```

Notice the edge directions. Founders point to the company and the acquirer points to the acquired company. Choosing directions that read like sentences makes graphs easy to understand. The acquisition year sits on the edge because it describes the acquisition not either company.

### 6.2 Intermediate example

Real graphs are built from messy extracted facts. This example cleans triples before they enter the graph. It maps aliases to one canonical name and checks each relation against the schema. It drops anything that does not fit.

```python
SCHEMA = {
    "FOUNDED": ("Person", "Company"),
    "ACQUIRED": ("Company", "Company"),
    "HEADQUARTERED_IN": ("Company", "City"),
}
TYPES = {"Flipkart": "Company", "PhonePe": "Company", "Sachin Bansal": "Person", "Bengaluru": "City"}
ALIASES = {"flipkart internet pvt ltd": "Flipkart", "bangalore": "Bengaluru", "sachin": "Sachin Bansal"}


def canonical(name):
    return ALIASES.get(name.lower().strip(), name.strip())


def clean(triples):
    kept, rejected = set(), []
    for head, rel, tail in triples:
        head, tail = canonical(head), canonical(tail)
        expected = SCHEMA.get(rel)
        actual = (TYPES.get(head), TYPES.get(tail))
        if expected is None:
            rejected.append((head, rel, tail, "unknown relation"))
        elif actual != expected:
            rejected.append((head, rel, tail, f"types {actual} but {rel} needs {expected}"))
        else:
            kept.add((head, rel, tail))
    return sorted(kept), rejected


raw = [
    ("Sachin", "FOUNDED", "Flipkart Internet Pvt Ltd"),
    ("Sachin Bansal", "FOUNDED", "Flipkart"),
    ("Flipkart", "HEADQUARTERED_IN", "Bangalore"),
    ("Flipkart", "FOUNDED", "PhonePe"),
    ("Flipkart", "LIKES", "PhonePe"),
]
kept, rejected = clean(raw)
print("kept:")
for triple in kept:
    print("  ", triple)
print("rejected:")
for item in rejected:
    print("  ", item)
```

Output:

```text
kept:
   ('Flipkart', 'HEADQUARTERED_IN', 'Bengaluru')
   ('Sachin Bansal', 'FOUNDED', 'Flipkart')
rejected:
   ('Flipkart', 'FOUNDED', 'PhonePe', "types ('Company', 'Company') but FOUNDED needs ('Person', 'Company')")
   ('Flipkart', 'LIKES', 'PhonePe', 'unknown relation')
```

The first two raw triples became one fact because Sachin and Flipkart Internet Pvt Ltd were mapped to their canonical names. Flipkart FOUNDED PhonePe was rejected because only a person can found a company in this schema. LIKES was rejected because it is not an allowed relation. Without these checks the graph fills up with duplicates and nonsense edges.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Wikidata is a free knowledge graph run by the Wikimedia Foundation with over 100 million items. Each item has an id such as Q42 and facts are stored as statements with properties such as P31 for instance of. Anyone can query it with SPARQL. It shows the key ideas of this lesson at huge scale including unique ids and typed relationships and aliases in many languages.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete loader that writes the startup graph into Neo4j and then runs a two hop query. It creates uniqueness constraints and uses MERGE with UNWIND to load in batches. Relationship types come only from the SCHEMA dictionary in code because Cypher cannot take a relationship type as a parameter. It needs a running Neo4j database so run it in your own project. The query should return Flipkart with its two founders.

```python
from neo4j import GraphDatabase

URI = "neo4j://localhost:7687"
AUTH = ("neo4j", "your-password")

SCHEMA = {
    "FOUNDED": ("Person", "Company"),
    "ACQUIRED": ("Company", "Company"),
    "HEADQUARTERED_IN": ("Company", "City"),
}
NODES = [
    {"label": "Company", "name": "Flipkart", "props": {"founded": 2007}},
    {"label": "Company", "name": "PhonePe", "props": {"founded": 2015}},
    {"label": "Company", "name": "Walmart", "props": {}},
    {"label": "Person", "name": "Sachin Bansal", "props": {}},
    {"label": "Person", "name": "Binny Bansal", "props": {}},
    {"label": "City", "name": "Bengaluru", "props": {}},
]
EDGES = [
    ("Sachin Bansal", "FOUNDED", "Flipkart", {}),
    ("Binny Bansal", "FOUNDED", "Flipkart", {}),
    ("Flipkart", "ACQUIRED", "PhonePe", {"year": 2016}),
    ("Walmart", "ACQUIRED", "Flipkart", {"year": 2018}),
    ("Flipkart", "HEADQUARTERED_IN", "Bengaluru", {}),
]


def load(driver):
    for label in {"Company", "Person", "City"}:
        driver.execute_query(
            f"CREATE CONSTRAINT {label.lower()}_name IF NOT EXISTS FOR (n:{label}) REQUIRE n.name IS UNIQUE"
        )
    for label in {node["label"] for node in NODES}:
        rows = [{"name": n["name"], "props": n["props"]} for n in NODES if n["label"] == label]
        driver.execute_query(
            f"UNWIND $rows AS row MERGE (n:{label} {{name: row.name}}) SET n += row.props",
            rows=rows,
        )
    for rel, (head_label, tail_label) in SCHEMA.items():
        rows = [{"head": h, "tail": t, "props": p} for h, r, t, p in EDGES if r == rel]
        if not rows:
            continue
        driver.execute_query(
            f"UNWIND $rows AS row "
            f"MATCH (a:{head_label} {{name: row.head}}) MATCH (b:{tail_label} {{name: row.tail}}) "
            f"MERGE (a)-[r:{rel}]->(b) SET r += row.props",
            rows=rows,
        )


def founders_of_acquirer(driver, company):
    records, _, _ = driver.execute_query(
        "MATCH (p:Person)-[:FOUNDED]->(c:Company)-[:ACQUIRED]->(:Company {name: $name}) "
        "RETURN c.name AS acquirer, collect(p.name) AS founders",
        name=company,
    )
    return [record.data() for record in records]


with GraphDatabase.driver(URI, auth=AUTH) as driver:
    load(driver)
    print(founders_of_acquirer(driver, "PhonePe"))
```

### 7.2 Code explanation

- CREATE CONSTRAINT makes name unique per label so a second Flipkart node can never be created. IF NOT EXISTS makes the script safe to run again.
- UNWIND $rows loads many rows in one query which is much faster than one query per fact.
- MERGE finds or creates. SET n += row.props adds or updates properties without deleting others.
- Labels and relationship types are put into the query string only from the SCHEMA and NODES constants in code. Never build them from user input or model output without checking them against an allow list.
- founders_of_acquirer runs a two hop Cypher pattern with the company name as a parameter.

### 7.3 Best coding practices

- Design the schema from the questions you need to answer.
- Use specific labels such as Person and Company instead of one generic Entity label.
- Add uniqueness constraints before loading data.
- Resolve aliases to canonical names before MERGE.
- Keep a link from each node and edge to the source document it came from.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Neo4j with its Python driver and the APOC plugin. The most widely used property graph database.
- Amazon Neptune and Memgraph and Kuzu as alternative graph databases. Kuzu runs embedded inside a Python process.
- NetworkX for small graphs and algorithms in Python.
- rdflib for RDF graphs and SPARQL in Python.

### 8.2 Frameworks

LangChain and LlamaIndex can build knowledge graphs from text with an LLM. LangChain uses LLMGraphTransformer from langchain-experimental with the langchain-neo4j integration and LlamaIndex uses a PropertyGraphIndex. Neo4j's neo4j-graphrag package also has a pipeline that extracts and loads a graph.

### 8.3 Tools

Neo4j Browser and Neo4j Bloom and Gephi show the graph visually which is the fastest way to spot duplicates and wrong edges. Wikidata's query service is a good place to practise SPARQL.

### 8.4 When to use each

Use NetworkX to prototype and to teach. Use Neo4j or another graph database for anything shared or large. Use RDF and SPARQL when you must link to public datasets such as Wikidata or follow a standard ontology.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Relationships are stored explicitly and can be followed in a single query.
- Each entity is stored once so facts from many documents connect.
- Answers can be explained by showing the path of edges used.

### 9.2 Drawbacks

- Designing the schema and cleaning extracted facts takes real effort.
- Nuanced opinions and long explanations do not fit neatly into triples.
- Keeping the graph current as documents change is harder than re-embedding a chunk.

### 9.3 Trade-offs

A knowledge graph trades upfront modelling and cleaning work for precise relationship queries and explainable answers. If your questions rarely involve relationships the trade is not worth it.

### 9.4 Common mistakes

- Using one generic Entity label and one RELATED_TO relationship for everything.
- Making everything a node including simple details such as years.
- Skipping entity resolution so Bengaluru and Bangalore become two cities.
- Building a graph before writing the questions it must answer.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a small documented schema and uniqueness constraints and alias tables and provenance links from every fact to its source. Many teams also follow public vocabularies such as schema.org for common types like Person and Organization.

### 10.2 Optimization techniques

Create indexes on properties used for lookups such as name. Load data in batches with UNWIND. Avoid super nodes that connect to millions of others such as a single India node linked to every company because queries through them become slow.

### 10.3 Performance recommendations

Profile slow Cypher queries with PROFILE and add indexes or tighten patterns. Use a dedicated graph database rather than in memory Python structures once the graph is shared or large.

---

## 11. Real Company Usage

### 11.1 Google

Google introduced the Knowledge Graph in 2012 with the slogan things not strings. It powers the knowledge panels shown beside search results.

### 11.2 Wikidata

Wikidata launched in 2012 as a free collaborative knowledge graph. It supplies structured data to Wikipedia and is widely used in research and industry.

### 11.3 LinkedIn

LinkedIn has written publicly about its knowledge graph of members and companies and skills and titles and schools. It is used to power search and recommendations.

### 11.4 Amazon

Amazon has published research on its product graph which connects products and brands and attributes. AWS also sells Amazon Neptune as a managed graph database.

### 11.5 Microsoft

Microsoft Research's GraphRAG builds knowledge graphs from text with an LLM and is open source. Microsoft also used the Microsoft Academic Graph for research search until it was retired in 2021.

### 11.6 Airbnb

Airbnb has described its knowledge graph of places and experiences and categories that helps power search and travel recommendations.

### 11.7 Production architecture

A typical production design keeps a graph database for entities and relationships and a vector index for text chunks. Each node links to its source chunks. An extraction pipeline adds new facts with entity resolution and a schema check.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small knowledge graph of Indian startups with their founders and cities and acquisitions and answer multi hop questions about them.

### 12.2 Step-by-step implementation

1. Write five questions the graph must answer such as who founded the companies that a given company acquired.
2. Design labels and relationship types and properties from those questions.
3. Write facts as triples by hand for ten companies and clean them with the alias and schema check from 6.2.
4. Load them into Neo4j with the loader from section 7 including constraints.
5. Answer your five questions with Cypher and check every result by hand.
6. Add a deliberate duplicate name and confirm your alias table catches it.

### 12.3 Production-ready approach

A production ready version keeps the schema and alias tables under version control and adds provenance to every fact. It runs nightly checks for duplicates and schema violations and restricts write access to the loading pipeline.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is duplicate nodes for the same entity caused by spelling and casing and legal suffix differences. Another is edges stored in the wrong direction so queries that follow the expected direction find nothing.

### 13.2 Debugging techniques

When a query returns nothing check the node names and labels first then the relationship direction. Visualise the neighbourhood of the entity in Neo4j Browser to see what is really stored.

### 13.3 Monitoring

Monitor node and edge counts per type and the number of nodes with no edges and the number of near duplicate names. A sudden jump usually means an extraction change.

### 13.4 Logging

Log every write with the source document and the pipeline version so bad facts can be traced and removed.

### 13.5 Security

Graphs can reveal sensitive links such as who works with whom. Apply access control on labels or properties and never let users or models run write queries. Validate labels and relationship types against an allow list because Cypher cannot parameterise them.

### 13.6 Cost optimization

Building the graph is the main cost especially with LLM extraction. Extract once and update incrementally. Keep only the entity and relationship types your questions need.

---

## 14. Summary

### 14.1 Key takeaways

- A knowledge graph stores entities as nodes and typed directed relationships as edges with properties on both.
- Property graphs with Cypher are common in RAG while RDF with SPARQL is common for public linked data.
- Design the schema from your questions and resolve duplicates before loading.

### 14.2 Important points to remember

- Use specific labels and relationship types.
- Store details as properties and connectors as nodes.
- Add uniqueness constraints and alias tables.
- The next lesson covers entity extraction which finds the nodes in raw text.

### 14.3 Quick revision

A knowledge graph represents facts as nodes connected by typed directed relationships with properties on both. It complements vector search by making connections explicit and easy to follow. A good graph starts from a schema built around real questions and stays clean through constraints and entity resolution. The next lesson covers entity extraction which is the first step in building a knowledge graph from raw text.

