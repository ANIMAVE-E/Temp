# Cypher Queries

*AI Engineer › RAG & Vector Search › Graph RAG* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/cypher-queries

The previous lesson covered graph traversal navigating the graph to answer questions. This lesson covers Cypher queries the formal language that expresses precise graph queries far more concisely than manual traversal code.

![A question about entities and relations translated into a Cypher graph query producing a precise answer from the graph database](../images/cypher-queries/1785845341303-168921761.png)

*This is exactly what Cypher queries do: they let you ask precise relationship-aware questions directly against a graph database.*

---

## 1. Introduction

### 1.1 What is it?

Cypher is a declarative graph query language. Neo4j created it and the openCypher project opened it to other databases such as Memgraph and Amazon Neptune and FalkorDB and Apache AGE for PostgreSQL. You describe the shape you want with ASCII art patterns like (p:Person)-[:FOUNDED]->(c:Company) and the database finds every match. The ISO GQL standard published in 2024 borrows heavily from Cypher.

### 1.2 Why does it exist?

Cypher exists because writing manual traversal code for every possible graph query is verbose and error-prone while a formal query language expresses the same patterns concisely and reliably.

### 1.3 Why should you learn it?

Cypher previewed briefly through knowledge graph RAG in the advanced RAG module is the concrete industry-standard tool for precise graph querying covered in depth here.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Writing a precise SQL query to find specific database records is far more reliable and concise than manually scanning through every row in code. Cypher gives this same precise concise querying power specifically for graph data.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs to express a complex multi-condition graph query but writing this as manual traversal code covered in the previous lesson is verbose and hard to maintain. Cypher solves this by expressing the same query as a concise declarative pattern.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a formal query language like Cypher expressing complex multi-condition graph queries would require significantly more manual error-prone code than a declarative pattern-matching approach.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Cypher | A declarative graph query language created by Neo4j and opened up through openCypher |
| Pattern matching | Describing a graph shape such as nodes joined by a given relationship and letting the database find every match |
| Node pattern | Round brackets with an optional variable and label such as (p:Person) |
| Relationship pattern | Square brackets with a type and an arrow for direction such as -[:FOUNDED]-> |
| MATCH clause | The part of a query that states the pattern to find |
| Variable length path | A relationship pattern with a hop range such as -[:REPORTS_TO*1..3]-> that matches chains of edges |
| Parameter | A value passed separately from the query text and written as $name inside it |

### 3.2 Fundamental principles

A Cypher pattern like Person-FOUNDED-Company gets matched against the graph returning the matching nodes and relationships that fit this pattern.

![A Cypher pattern Person-FOUNDED-Company being matched against the graph returning matching nodes and relationships](../images/cypher-queries/1785796398017-409094053.png)

*This pattern-matching approach is exactly what makes Cypher so much more concise and expressive than writing equivalent manual traversal code.*

### 3.3 Important components

- MATCH states the graph pattern to search for. OPTIONAL MATCH keeps rows even when part of the pattern is missing like a LEFT JOIN in SQL.
- WHERE adds filter conditions to narrow the matches.
- RETURN states what to output. It can rename columns with AS and aggregate with count or collect.
- ORDER BY and LIMIT sort the rows and cap how many come back.
- MERGE and CREATE and SET write to the graph. Graph RAG question answering should never need them.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Write a MATCH clause describing the graph pattern relevant to the question.
> - Add a WHERE clause with any additional filter conditions needed.
> - Specify a RETURN clause defining exactly what data to output.
> - Execute this query against the graph database receiving the matching results.

### 4.2 Internal processing

A Cypher query has three main parts: MATCH specifying the pattern to find WHERE specifying filter conditions and RETURN specifying what to output.

![Cypher query parts including MATCH pattern to find WHERE filter conditions and RETURN what to output](../images/cypher-queries/1785796399496-420136480.png)

*This three-part structure is the standard anatomy of a Cypher query providing a clear consistent way to express even complex graph queries.*

### 4.3 Data flow

Manual traversal code covered in the previous lesson is verbose and more error-prone. A Cypher query is concise declarative and well-tested.

![Manual traversal code being verbose and more error-prone and Cypher query being concise declarative and well-tested](../images/cypher-queries/1785796401075-157176515.png)

*This conciseness and reliability is exactly why Cypher is generally preferred over hand-written traversal code for anything beyond the simplest queries.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A natural language question gets translated to Cypher by a language model producing a precise query that then executes against the graph.

![A natural language question having a language model translate it to Cypher executing as a precise query](../images/cypher-queries/1785796402536-578659754.png)

*This natural language to Cypher translation is exactly the technique that lets a RAG system offer natural language querying over a precise structured knowledge graph.*

### 5.2 Component interaction

- Cypher provides a formal concise alternative to the manual graph traversal covered in the previous lesson.
- It extends the natural language to formal query translation previewed in the knowledge graph RAG topic covered in the advanced RAG module.
- Hybrid retrieval covered in the next lesson combines Cypher-based graph querying with vector-based search for complete domain coverage.

### 5.3 Scalability considerations

Cypher queries are fast when the starting node is found through an index. Create indexes on properties you look up by such as Person name. Use EXPLAIN to see the plan without running the query and PROFILE to see how many rows each step touched. Unbounded variable length patterns such as -[*]- are the most common cause of slow queries so always give an upper hop limit.

### 5.4 Where it fits in production

Cypher fits into every production Graph RAG system as the primary reliable way to express precise queries against the underlying knowledge graph.

---

## 6. Examples

### 6.1 Beginner example

Find everyone who works at AlgoCorp. The pattern reads almost like the sentence.

```cypher
MATCH (p:Person)-[:WORKS_AT]->(c:Company {name: 'AlgoCorp'})
RETURN p.name AS employee
```

### 6.2 Intermediate example

These four queries cover most Graph RAG needs. They use a variable length path and OPTIONAL MATCH and aggregation and a shortest path.

```cypher
// 1. Everyone who reports to Jane Smith directly or up to 3 levels down
MATCH (e:Person)-[:REPORTS_TO*1..3]->(m:Person {name: $manager})
RETURN e.name AS employee

// 2. Companies with their founders, keeping companies that have none recorded
MATCH (c:Company)
OPTIONAL MATCH (p:Person)-[:FOUNDED]->(c)
RETURN c.name AS company, collect(p.name) AS founders

// 3. Number of employees per city, biggest first
MATCH (p:Person)-[:WORKS_AT]->(:Company)-[:HEADQUARTERED_IN]->(city:Location)
RETURN city.name AS city, count(p) AS employees
ORDER BY employees DESC

// 4. Shortest connection between two entities, at most 5 hops
MATCH path = shortestPath((a {name: $from})-[*..5]-(b {name: $to}))
RETURN [n IN nodes(path) | n.name] AS route
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Text to Cypher is common in Graph RAG. An LLM receives the graph schema and the question and writes a Cypher query. LangChain's GraphCypherQAChain in the langchain-neo4j package and the Text2CypherRetriever in Neo4j's neo4j-graphrag package both follow this pattern. LangChain requires you to set allow_dangerous_requests to True before it will run generated queries. That flag is a reminder to connect with a read only database user.

---

## 7. Code Implementation

### 7.1 Complete implementation

This uses the official neo4j Python driver (version 5 or later). It needs a running Neo4j database. execute_query is the simplest API. It manages the session and retries and returns the records and a summary and the column keys.

```python
from neo4j import GraphDatabase, RoutingControl

URI = "neo4j://localhost:7687"
AUTH = ("neo4j", "your-password")

QUERY = """
MATCH (p:Person)-[:FOUNDED]->(c:Company)
WHERE p.birth_year > $year
RETURN p.name AS founder, c.name AS company
ORDER BY founder
LIMIT 25
"""


def find_founders_born_after(driver, year):
    records, summary, keys = driver.execute_query(
        QUERY,
        year=year,
        database_="neo4j",
        routing_=RoutingControl.READ,
    )
    return [(r["founder"], r["company"]) for r in records]


with GraphDatabase.driver(URI, auth=AUTH) as driver:
    driver.verify_connectivity()
    print(find_founders_born_after(driver, 1980))
```

When the query comes from an LLM it should pass a guard before it runs. This guard runs as is with no database. It rejects write clauses and procedure calls and labels or relationship types outside the schema and missing LIMIT clauses.

```python
import re

WRITE_CLAUSES = r"\b(CREATE|MERGE|DELETE|DETACH|SET|REMOVE|DROP|LOAD\s+CSV|FOREACH)\b"
ALLOWED_LABELS = {"Person", "Company", "Location"}
ALLOWED_RELS = {"FOUNDED", "WORKS_AT", "REPORTS_TO", "HEADQUARTERED_IN"}


def check_generated_cypher(query, max_limit=50):
    problems = []
    if re.search(WRITE_CLAUSES, query, re.IGNORECASE):
        problems.append("contains a write clause")
    if re.search(r"\bCALL\b", query, re.IGNORECASE):
        problems.append("calls a procedure")
    labels = set(re.findall(r"\(\w*:(\w+)", query))
    rels = set(re.findall(r"\[\w*:(\w+)", query))
    if labels - ALLOWED_LABELS:
        problems.append(f"unknown labels {sorted(labels - ALLOWED_LABELS)}")
    if rels - ALLOWED_RELS:
        problems.append(f"unknown relationships {sorted(rels - ALLOWED_RELS)}")
    limit = re.search(r"\bLIMIT\s+(\d+)", query, re.IGNORECASE)
    if not limit or int(limit.group(1)) > max_limit:
        problems.append(f"needs LIMIT of at most {max_limit}")
    return problems or ["ok"]


generated = [
    "MATCH (p:Person)-[:FOUNDED]->(c:Company) RETURN p.name, c.name LIMIT 10",
    "MATCH (p:Person)-[:CEO_OF]->(c:Company) RETURN p.name",
    "MATCH (n) DETACH DELETE n",
]
for q in generated:
    print(check_generated_cypher(q))
```

Running the guard prints:

```text
['ok']
["unknown relationships ['CEO_OF']", 'needs LIMIT of at most 50']
['contains a write clause', 'needs LIMIT of at most 50']
```

### 7.2 Code explanation

- The $year parameter is sent separately from the query text so user input can never change the query structure.
- AS gives the returned columns clean names so the code reads record['founder'] instead of record['p.name'].
- routing_=RoutingControl.READ sends the query to a read replica in a cluster and marks it as read only.
- The with block closes the driver and its connection pool when done. The old example never closed it.
- The guard is a first filter only. The real safety net is a database user that has read access and nothing else.

### 7.3 Best coding practices

- Use parameterized queries as shown with $year avoiding injection risks similar to SQL injection.
- Test Cypher queries against representative graph data before deploying them in production.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Neo4j uses Cypher as its native language. Memgraph and FalkorDB and Amazon Neptune and Apache AGE support openCypher.
- The neo4j Python driver runs Cypher from application code.
- LangChain's langchain-neo4j package provides Neo4jGraph and GraphCypherQAChain for text to Cypher.
- Neo4j's neo4j-graphrag package provides Text2CypherRetriever and retrievers that mix vector search with Cypher.

### 8.2 Frameworks

Most Graph RAG frameworks build directly on Cypher or a similar formal query language for precise graph querying.

### 8.3 Tools

EXPLAIN checks that a generated query is valid and shows its plan without running it. This is a cheap validation step for LLM output. Neo4j Browser and Neo4j Bloom let you run queries and see the matched subgraph visually.

### 8.4 When to use each

Use Cypher for precise complex multi-condition graph queries. Use simpler manual traversal covered in the previous lesson only for the most basic navigation needs.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Expresses complex graph queries far more concisely and reliably than manual traversal code.
- Leverages a graph database's built-in query optimization for efficient execution.

### 9.2 Drawbacks

- Requires learning a new specific query syntax.
- Translating natural language to Cypher accurately can be challenging for very complex questions.

### 9.3 Trade-offs

Cypher trades a learning curve for significantly more concise reliable and efficient graph querying compared to manual traversal code.

### 9.4 Common mistakes

- Not using parameterized queries risking injection vulnerabilities similar to SQL injection.
- Not validating a translated query before execution risking malformed or unsafe queries.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice always uses parameterized Cypher queries and validates any auto-generated queries before execution.

### 10.2 Optimization techniques

Index frequently queried node properties and relationship types keeping Cypher queries fast even on large graphs.

### 10.3 Performance recommendations

Test Cypher queries against representative graph sizes before deploying them since query patterns can behave differently at scale.

---

## 11. Real Company Usage

### 11.1 Neo4j

Neo4j created Cypher and later started the openCypher project in 2015 so other vendors could implement it.

### 11.2 Amazon

Amazon Neptune supports openCypher alongside Gremlin and SPARQL so Neptune users can run the same kind of patterns shown in this lesson.

### 11.3 ISO GQL

GQL was published as ISO/IEC 39075 in 2024. It is the first ISO standard query language for property graphs and its pattern syntax draws heavily on Cypher.

### 11.4 Production architecture

A typical Graph RAG system sends the question and the schema to an LLM to write Cypher. A guard and EXPLAIN check the query. A read only database user runs it. The rows are formatted as facts for the final answer.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Write and test a set of Cypher queries against the knowledge graph built in earlier hands-on projects in this module.

### 12.2 Step-by-step implementation

1. Write a simple Cypher query finding all entities connected by a specific relationship.
2. Write a more complex query combining multiple MATCH and WHERE conditions.
3. Implement a natural language to Cypher translation function using a language model.
4. Test the translated queries against the graph and verify correctness.

### 12.3 Production-ready approach

A production-ready approach validates and parameterizes every Cypher query especially those auto-generated from natural language before execution.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is not parameterizing Cypher queries opening the door to injection vulnerabilities similar to classic SQL injection.

### 13.2 Debugging techniques

If a Cypher query returns unexpected results test each clause MATCH WHERE and RETURN incrementally to isolate the issue.

### 13.3 Monitoring

Monitor Cypher query latency and error rates in production watching for performance degradation as the graph grows.

### 13.4 Logging

Log every executed Cypher query especially auto-generated ones making it easier to debug and audit query behavior.

### 13.5 Security

Always pass values as parameters. Run generated queries as a database user that can only read. Reject write clauses and procedure calls before execution and set a query timeout so a runaway pattern cannot hog the database.

### 13.6 Cost optimization

Well-indexed well-written Cypher queries execute efficiently keeping graph query costs low even at meaningful scale.

---

## 14. Summary

### 14.1 Key takeaways

- Cypher is a formal graph query language expressing precise patterns concisely.
- It offers significant advantages over manual traversal code for complex queries.
- Natural language questions can be translated into Cypher automatically using a language model.

### 14.2 Important points to remember

- Always use parameterized queries to prevent injection vulnerabilities.
- Validate any auto-generated Cypher before execution.
- The next lesson covers hybrid retrieval combining graph and vector search together.

### 14.3 Quick revision

Cypher is a formal graph query language that expresses precise complex patterns far more concisely than manual traversal code often generated automatically from natural language questions. The next lesson covers hybrid retrieval exploring how combining graph and vector search together provides the most complete coverage for a domain with both structured and unstructured content.

