# Knowledge Graph RAG

*AI Engineer › RAG & Vector Search › Advanced RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/knowledge-graph-rag

The previous lesson covered multi-hop RAG where each retrieval step depends on the answer of the step before it. This lesson covers knowledge graph RAG. Instead of searching text chunks it asks a knowledge graph exact questions. Most often a language model writes a graph query in a language such as Cypher and the database returns precise rows.

![Structured entities and relationships with retrieval grounded directly in graph relationships producing precise relationship aware answers](../images/knowledge-graph-rag/1785845225554-250382975.png)

*This is exactly what knowledge graph RAG does: it grounds retrieval directly in explicit entity relationships rather than plain similarity.*

---

## 1. Introduction

### 1.1 What is it?

Knowledge graph RAG is retrieval augmented generation where the retrieval step reads facts from a knowledge graph instead of similar text chunks. A knowledge graph stores entities as nodes (a customer or a product) and relationships as edges (BOUGHT or SOLD_AT). Both can carry properties such as a city or a year.

There are two common ways to retrieve from the graph. In text to query retrieval a language model translates the question into a formal query such as Cypher for Neo4j or SPARQL for RDF stores and the database runs it. In subgraph retrieval the system finds the entities named in the question and pulls their nearby facts as triples. This lesson focuses on text to query because that is what makes multi condition questions precise.

### 1.2 Why does it exist?

Vector search returns passages that sound similar to the question. It cannot count or filter or join reliably. A question like which Pune customers bought a Xiaomi phone in 2025 has three exact conditions. Similarity search may return a passage about Pune and another about Xiaomi and leave the model to guess. A graph query checks every condition inside the database and returns exactly the matching rows.

### 1.3 Why should you learn it?

Many business questions are really database questions written in plain English. Support teams ask which tickets mention a product that shipped in a given release. Banks ask which accounts share a phone number with a flagged account. Text to query RAG lets people ask these questions without writing Cypher themselves. The dedicated Graph RAG module later in this course goes deeper into graph construction and Cypher queries.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a shopkeeper in Pune who keeps a register of every sale. If you ask which local customers bought a Xiaomi phone this year he does not read the whole register out loud. He checks three columns and reads out two names. A knowledge graph query works the same way. It checks the city and the brand and the year and returns only the rows that match.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An electronics retailer wants a chat assistant for its store managers. Managers ask questions such as which customers bought a phone that is now on recall or which stores sold more than 50 units of a model last month. The answers sit in structured purchase records. Plain vector RAG over exported text returns loosely related rows and the model often miscounts. Knowledge graph RAG turns the question into one exact query and the model only has to phrase the answer.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Language models are poor at filtering and counting over long pasted context. Databases are excellent at it. Knowledge graph RAG lets each do what it is good at. The model handles language on both ends and the graph database handles the exact matching in the middle.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Knowledge graph | A store of entities (nodes) and typed relationships (edges) where both can carry properties |
| Knowledge graph RAG | RAG that retrieves exact facts from a knowledge graph and gives them to the model as context |
| Cypher | The graph query language of Neo4j. It is the basis of the GQL standard (ISO/IEC 39075) and is also supported in openCypher form by Amazon Neptune and Memgraph |
| SPARQL | The W3C query language for RDF graphs such as Wikidata |
| Text to Cypher | Using a language model to translate a natural language question into a Cypher query |
| Graph schema | The list of node labels and relationship types and their properties. It is given to the model so it writes valid queries |
| Subgraph retrieval | Finding the entities in a question and returning their nearby facts as triples instead of running a generated query |

### 3.2 Fundamental principles

The model never sees the whole graph. It sees the schema and the question and writes a query. The database runs that query and returns a small table of rows. A second model call turns those rows into a sentence. Because the facts come from exact rows the answer can be checked and the query itself can be shown to the user as the source.

![A natural language question being translated to a formal graph query executed precisely producing exact structured results](../images/knowledge-graph-rag/1785794903424-851917350.png)

*This translation-then-execution step is exactly what distinguishes knowledge graph RAG from the simpler traversal-based Graph RAG covered earlier in this module.*

### 3.3 Important components

- A knowledge graph stored in a graph database such as Neo4j or Amazon Neptune or Memgraph.
- A schema description that lists the labels and relationship types and properties the model may use.
- A translation step where a language model writes the query from the question and the schema.
- A guard that checks the generated query is read only and uses only names that exist in the schema.
- An answer step where the model writes the reply only from the returned rows.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Read the graph schema once and keep it as text for the prompt.
> - Send the question and the schema to the model and ask for one read only Cypher query.
> - Check the query. Reject write keywords and unknown labels and add a LIMIT.
> - Run the query with a read only database session.
> - If the query fails send the error back to the model and let it try again a fixed number of times.
> - Give the question and the query and the rows to the model and ask for an answer that uses only those rows.

### 4.2 Internal processing

Graph RAG from earlier in this module follows edges outward from an entity and collects nearby facts. That works for questions like tell me about PayKaro. Knowledge graph RAG with a query language adds filters and joins and aggregation. It can say only BOUGHT edges from 2025 or count products per store. The cost is an extra translation step that can go wrong.

![Graph-based approaches including Graph RAG covered earlier as simple traversal and knowledge graph RAG using formal query language precision](../images/knowledge-graph-rag/1785794904855-381204748.png)

*This distinction shows exactly how knowledge graph RAG builds on and extends the simpler Graph RAG approach covered earlier in this module.*

### 4.3 Data flow

Data flows in a short loop. Question and schema go to the model. A query comes back. The guard checks it. The database returns rows. The rows and the question go back to the model for the final answer. Logging the query at each turn of this loop is what makes the system debuggable.

![Simple traversal being good for basic relationship following and formal query language enabling precise complex multi-condition queries](../images/knowledge-graph-rag/1785794906349-257365463.png)

*This precision gain is exactly the practical advantage knowledge graph RAG offers over the simple traversal covered earlier in this module.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Most real systems combine both kinds of retrieval. Structured facts such as purchases and ownership and dates live in the graph and are reached by queries. Unstructured nuance such as reviews and policy text stays in a vector index. A router or the model itself decides which one a question needs and some questions use both.

![Structured facts fitting knowledge graph RAG and unstructured nuance fitting vector-based retrieval covered earlier](../images/knowledge-graph-rag/1785794907855-848109004.png)

*This complementary relationship is exactly why many production systems combine knowledge graph RAG with vector-based retrieval using each where it fits best.*

### 5.2 Component interaction

- It extends Graph RAG from earlier in this module by adding query language precision on top of simple traversal.
- It can serve multi-hop RAG from the previous lesson because one Cypher pattern can cover several hops in a single query.
- The Graph RAG module later in this course covers entity extraction and graph construction and Cypher queries in depth. This lesson only introduces the retrieval pattern.

### 5.3 Scalability considerations

The database scales well because indexed graph queries stay fast on millions of nodes. The weak point is the translation step. Every question costs at least two model calls and a retry costs more. Large schemas also make prompts long so big graphs often send only the part of the schema that matches the question.

### 5.4 Where it fits in production

Knowledge graph RAG fits teams that already have structured data with real relationships such as orders and accounts and devices and people. It is a poor fit when the knowledge is mostly free text with few clear entities. In that case vector RAG or Graph RAG built by extraction is usually cheaper.

---

## 6. Examples

### 6.1 Beginner example

Before adding a model write the query yourself. Here is the Cypher for the question which Pune customers bought a Xiaomi phone in 2025.

```cypher
MATCH (c:Customer {city: 'Pune'})-[b:BOUGHT]->(p:Product {brand: 'Xiaomi'})
WHERE b.year = 2025
RETURN c.name AS customer
ORDER BY customer
```

The same three conditions can be checked in plain Python on a tiny networkx graph. This shows exactly what the database does when it runs the query above.

```python
import networkx as nx

G = nx.MultiDiGraph()
for name, city in [("Priya", "Pune"), ("Rahul", "Indore"), ("Meena", "Pune"), ("Arjun", "Pune")]:
    G.add_node(name, label="Customer", city=city)
for name, brand in [("Redmi 13", "Xiaomi"), ("Galaxy M35", "Samsung"), ("Note 14", "Xiaomi")]:
    G.add_node(name, label="Product", brand=brand)

purchases = [
    ("Priya", "Redmi 13", 2025),
    ("Rahul", "Redmi 13", 2025),
    ("Meena", "Galaxy M35", 2025),
    ("Arjun", "Note 14", 2024),
    ("Meena", "Note 14", 2025),
]
for customer, product, year in purchases:
    G.add_edge(customer, product, type="BOUGHT", year=year)

answer = sorted(
    customer
    for customer, product, edge in G.edges(data=True)
    if edge["type"] == "BOUGHT"
    and edge["year"] == 2025
    and G.nodes[customer]["city"] == "Pune"
    and G.nodes[product]["brand"] == "Xiaomi"
)
print("Pune customers who bought a Xiaomi phone in 2025:", answer)
```

Output:

```text
Pune customers who bought a Xiaomi phone in 2025: ['Meena', 'Priya']
```

Rahul bought a Xiaomi phone but lives in Indore. Arjun bought one in 2024. Meena also bought a Samsung phone but she still matches through her Note 14. A similarity search would struggle to apply all of these rules at once.

### 6.2 Intermediate example

Never run model written queries blindly. This guard rejects write keywords and labels or relationship types that are not in the schema. It also adds a LIMIT so one bad query cannot return the whole graph.

```python
import re

SCHEMA = {
    "labels": {"Customer", "Product", "Store"},
    "relationships": {"BOUGHT", "SOLD_AT"},
}
WRITE_WORDS = re.compile(r"\b(CREATE|MERGE|DELETE|DETACH|SET|REMOVE|DROP|LOAD|CALL|FOREACH)\b", re.I)


def check_cypher(query, max_rows=50):
    if WRITE_WORDS.search(query):
        return False, "write or procedure keyword found"
    labels = set(re.findall(r"\(\s*\w*\s*:\s*(\w+)", query))
    rels = set(re.findall(r"\[\s*\w*\s*:\s*(\w+)", query))
    unknown = (labels - SCHEMA["labels"]) | (rels - SCHEMA["relationships"])
    if unknown:
        return False, f"not in schema: {sorted(unknown)}"
    if not re.search(r"\bLIMIT\s+\d+\s*$", query.strip(), re.I):
        query = f"{query.strip()} LIMIT {max_rows}"
    return True, query


candidates = [
    "MATCH (c:Customer {city: 'Pune'})-[b:BOUGHT]->(p:Product {brand: 'Xiaomi'}) WHERE b.year = 2025 RETURN c.name",
    "MATCH (c:Customer)-[:PURCHASED]->(p:Product) RETURN c.name",
    "MATCH (c:Customer) DETACH DELETE c",
]
for q in candidates:
    ok, result = check_cypher(q)
    print("OK  " if ok else "STOP", result)
```

Output:

```text
OK   MATCH (c:Customer {city: 'Pune'})-[b:BOUGHT]->(p:Product {brand: 'Xiaomi'}) WHERE b.year = 2025 RETURN c.name LIMIT 50
STOP not in schema: ['PURCHASED']
STOP write or procedure keyword found
```

The second query shows the most common translation error. The model invented PURCHASED when the schema says BOUGHT. Sending that error message back usually fixes it on the next try. A regex guard is a first line of defence only. The real protection is a read only database user.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> LinkedIn published a 2024 SIGIR paper on customer service question answering. Past support tickets were turned into a knowledge graph. At query time the system found related tickets and used a language model to translate the question into a graph database query to pull the exact sub sections needed. LinkedIn reported that the deployment cut the median time to resolve an issue by about 28.6 percent.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete knowledge graph RAG pipeline on Neo4j and the OpenAI Responses API. It writes Cypher from the schema and checks it with the guard from 6.2. It runs the query through a read only route and retries with the error message when a query fails. Then it answers only from the rows. It needs a running Neo4j database with the purchase data and an API key so run it in your own project.

```python
import re

from neo4j import GraphDatabase, RoutingControl
from openai import OpenAI

client = OpenAI()
MODEL = "gpt-5-mini"
driver = GraphDatabase.driver("neo4j://localhost:7687", auth=("neo4j", "password"))

SCHEMA_TEXT = """Node labels and properties:
(:Customer {name, city})
(:Product {name, brand, price})
(:Store {name, city})
Relationships:
(:Customer)-[:BOUGHT {year}]->(:Product)
(:Product)-[:SOLD_AT]->(:Store)"""


ALLOWED = {
    "labels": {"Customer", "Product", "Store"},
    "relationships": {"BOUGHT", "SOLD_AT"},
}
WRITE_WORDS = re.compile(r"\b(CREATE|MERGE|DELETE|DETACH|SET|REMOVE|DROP|LOAD|CALL|FOREACH)\b", re.I)


def check_cypher(query, max_rows=50):
    if WRITE_WORDS.search(query):
        return False, "write or procedure keyword found"
    labels = set(re.findall(r"\(\s*\w*\s*:\s*(\w+)", query))
    rels = set(re.findall(r"\[\s*\w*\s*:\s*(\w+)", query))
    unknown = (labels - ALLOWED["labels"]) | (rels - ALLOWED["relationships"])
    if unknown:
        return False, f"not in schema: {sorted(unknown)}"
    if not re.search(r"\bLIMIT\s+\d+\s*$", query.strip(), re.I):
        query = f"{query.strip()} LIMIT {max_rows}"
    return True, query


def to_cypher(question, error=None):
    instructions = (
        "You write read only Cypher for Neo4j. Use only the labels, relationships "
        "and properties in this schema. Return the query only with no explanation.\n" + SCHEMA_TEXT
    )
    if error:
        instructions += f"\nYour previous query failed with: {error}. Fix it."
    response = client.responses.create(model=MODEL, instructions=instructions, input=question)
    return response.output_text.strip().strip("`").removeprefix("cypher").strip()


def run_read_only(query):
    records, _, _ = driver.execute_query(query, routing_=RoutingControl.READ, database_="neo4j")
    return [record.data() for record in records]


def knowledge_graph_rag(question, retries=2):
    error = None
    for _ in range(retries + 1):
        query = to_cypher(question, error)
        ok, checked = check_cypher(query)
        if not ok:
            error = checked
            continue
        try:
            rows = run_read_only(checked)
            break
        except Exception as exc:
            error = str(exc)
    else:
        return "Sorry. I could not build a valid query for this question.", None

    answer = client.responses.create(
        model=MODEL,
        instructions="Answer only from the database rows. If the rows are empty say no matching records were found.",
        input=f"Question: {question}\nCypher: {checked}\nRows: {rows}",
    )
    return answer.output_text, checked


answer, query = knowledge_graph_rag("Which customers in Pune bought a Xiaomi phone in 2025?")
print(query)
print(answer)
```

### 7.2 Code explanation

- SCHEMA_TEXT is the schema the model sees. ALLOWED holds the same names for the guard. In a real system you build both from the database (Neo4j can list labels and relationship types) so they never drift apart.
- to_cypher asks the model for a query and strips any code fence the model adds. When a retry happens it includes the previous error so the model can correct itself.
- check_cypher blocks write keywords and unknown names and adds LIMIT 50 if the query has no limit.
- run_read_only uses execute_query with routing_ set to READ. Pair this with a database user that only has read rights.
- The for else loop retries up to two extra times. If every try fails the function returns a polite message instead of a made up answer.
- The final call passes the question and the query and the rows. The instructions tell the model to say no matching records were found when the rows are empty so it does not invent data.

### 7.3 Best coding practices

- Connect with a read only database user. Regex checks can be bypassed but database permissions cannot.
- Keep a set of tested question and query pairs and add a few of them to the prompt as examples. This improves translation more than long instructions.
- Pass user supplied values such as a city as query parameters when you build queries in code instead of pasting them into the string.
- Return the generated query with the answer so users and reviewers can see where the facts came from.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Neo4j and its Python driver. Cypher is Neo4j's query language and the driver's execute_query runs it.
- langchain-neo4j. Provides Neo4jGraph and GraphCypherQAChain for text to Cypher question answering. These moved out of langchain_community into this package and the chain requires allow_dangerous_requests=True as a reminder to use read only access.
- neo4j-graphrag for Python. Neo4j's own package with a Text2CypherRetriever and other graph retrievers.
- LlamaIndex. Its property graph index supports text to Cypher retrieval through a dedicated retriever.
- rdflib and SPARQLWrapper for SPARQL when the graph is stored as RDF.

### 8.2 Frameworks

Graph databases that speak Cypher or openCypher include Neo4j and Amazon Neptune and Memgraph. Amazon Neptune also supports SPARQL and Gremlin. GQL became an ISO standard in 2024 and borrows heavily from Cypher so Cypher skills transfer well.

### 8.3 Tools

Neo4j can explain a query without running it (the EXPLAIN prefix) which is a cheap way to catch syntax errors. Neo4j Browser and Bloom help you inspect the schema and test queries by hand. Text to Cypher benchmarks such as Neo4j's text2cypher datasets are useful for measuring how well a model writes queries.

### 8.4 When to use each

Use knowledge graph RAG when questions need exact filters and joins and counts over structured relationships. Use Graph RAG traversal from earlier in this module when you want the neighbourhood of an entity for a descriptive answer. Use vector RAG for questions answered by a passage of free text.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Answers multi condition and aggregation questions exactly because the database applies every condition.
- Facts come with a visible query so the answer is easy to audit.
- Reuses mature graph database technology with indexes and access control.

### 9.2 Drawbacks

- Needs a well designed graph and schema before anything works.
- The model can write a query that runs but answers a slightly different question. This is harder to catch than a syntax error.
- Each question costs at least two model calls and retries add more.
- Running model written queries is a security risk without read only access.

### 9.3 Trade-offs

Knowledge graph RAG trades extra translation complexity and some latency for exact answers on structured questions. For descriptive or open ended questions that precision buys little and plain retrieval is simpler.

### 9.4 Common mistakes

- Running generated queries with a write enabled database user.
- Sending a vague schema without property names so the model guesses names that do not exist.
- Letting the answer model fill gaps when the query returned no rows.
- Using text to Cypher for questions whose answers sit only in free text.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is a read only connection plus a query guard plus a fixed retry budget. Teams also keep a test set of real user questions with the expected query or expected rows and run it whenever the prompt or model changes.

### 10.2 Optimization techniques

Send only the relevant part of a large schema by first matching the question against label and property names. Add few shot examples of correct queries for your domain. Cache the query for repeated questions so the translation step is skipped.

### 10.3 Performance recommendations

Create indexes on the properties used in filters such as city and brand. Always enforce a LIMIT. Set a query timeout in the database so one expensive pattern cannot slow down everyone else.

---

## 11. Real Company Usage

### 11.1 Google Knowledge Graph

Google introduced its Knowledge Graph in 2012 to power the information panels shown next to search results. It is a well known example of a large entity and relationship store used to answer factual questions.

### 11.2 LinkedIn

LinkedIn's 2024 SIGIR paper on customer service question answering combined a ticket knowledge graph with language model generated graph queries. It reported about a 28.6 percent drop in median issue resolution time after deployment.

### 11.3 Wikidata

Wikidata is a public knowledge graph run by the Wikimedia Foundation with a public SPARQL endpoint. Many research systems for knowledge graph question answering are tested by translating questions into SPARQL over Wikidata.

### 11.4 Neo4j

Neo4j publishes the neo4j-graphrag package and the langchain-neo4j integration with built in text to Cypher retrievers. It also released text2cypher datasets and fine tuned models for this exact translation task.

### 11.5 Amazon

Amazon has published research on its product knowledge graph that links products and brands and attributes. Its Neptune database supports openCypher and SPARQL and AWS offers GraphRAG support in Bedrock Knowledge Bases using Neptune Analytics.

### 11.6 Microsoft

Microsoft Research released the open source GraphRAG library in 2024. It builds a graph from text with a language model rather than querying an existing graph so it pairs naturally with the text to query approach in this lesson.

### 11.7 Production architecture

A typical production design keeps structured business data in a graph database with a read only user for the assistant. A router sends structured questions to text to Cypher and free text questions to vector search. Every answer is logged with its generated query and the returned rows.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small electronics store assistant. Load customers and products and stores into Neo4j. Ask questions in plain English and answer them through generated Cypher with a guard and retries.

### 12.2 Step-by-step implementation

1. Run Neo4j locally with Docker or use a free cloud instance and create Customer and Product and Store nodes with BOUGHT and SOLD_AT relationships.
2. Create a read only database user for the assistant.
3. Write the schema text and the guard from this lesson and test the guard on good and bad queries.
4. Implement the pipeline from section 7 and test ten questions with one or two or three conditions.
5. For each question compare the generated query with one you wrote by hand and note every mismatch.
6. Add three of the hardest question and query pairs to the prompt as examples and measure again.

### 12.3 Production-ready approach

A production ready version reads the schema from the database at start up and keeps a regression set of questions and expected results. It logs every query with its latency and row count and alerts when the failure rate rises. It falls back to vector search or a clear I do not know when no valid query can be built.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a query that runs but means something else. For example the model filters on the store city when the question asked about the customer city. Rows come back and the answer sounds confident but it is wrong. Another common bug is invented relationship names such as PURCHASED instead of BOUGHT.

### 13.2 Debugging techniques

When an answer looks wrong read the generated query first. Run it by hand in Neo4j Browser and look at the rows. If the rows are wrong fix the prompt or schema text. If the rows are right but the answer is wrong fix the answer prompt.

### 13.3 Monitoring

Track the share of questions that need a retry and the share that fail completely. Track empty result rates too. A sudden rise in empty results often means the data or the schema changed under the prompt.

### 13.4 Logging

Log the question and every generated query and the guard decision and the database error if any and the row count. These logs become the test set for the next prompt change.

### 13.5 Security

Use a read only database user and a query timeout and a LIMIT on every query. Treat the question as untrusted input because a user can try to talk the model into writing a destructive or very expensive query.

### 13.6 Cost optimization

Use a small fast model for translation when it passes your test set and keep a stronger model only for the retries. Cache answers for repeated questions. Sending only the relevant part of the schema also cuts prompt tokens.

---

## 14. Summary

### 14.1 Key takeaways

- Knowledge graph RAG retrieves exact facts from a knowledge graph instead of similar text.
- The common pattern is text to Cypher where the model writes a query from the question and the schema.
- A guard plus a read only user plus retries with the error message make generated queries safe and reliable.

### 14.2 Important points to remember

- Give the model the exact schema with property names.
- Never let the answer model invent facts when the rows are empty.
- Combine with vector retrieval for questions that live in free text.
- The next lesson covers multi-modal RAG which retrieves and reasons across text and images.

### 14.3 Quick revision

Knowledge graph RAG turns a plain English question into an exact graph query such as Cypher and answers from the returned rows. It handles multi condition and counting questions that vector search gets wrong. Guard the generated query and run it read only. The next lesson covers multi-modal RAG which retrieves across both text and images and closes this advanced RAG module.

